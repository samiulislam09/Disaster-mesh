import type { Envelope, Identity, Location } from '../protocol';

export type SignatureMode = 'full' | 'fast';
export type Layout = 'random' | 'line' | 'ring' | 'grid' | 'none';

export interface SimConfig {
  /** Seed string; the same seed + config + actions give byte-identical exports. */
  seed: string;
  nodeCount: number;
  areaWidth: number;
  areaHeight: number;
  layout: Layout;
  /** Communication range in canvas units (a model parameter, not a radio measurement). */
  range: number;
  /** Establish links automatically between nodes within range. */
  autoLinks: boolean;
  /** One-way frame delay per link in simulated ms. */
  linkDelayMs: number;
  /** Extra uniformly random delay in [0, jitter] ms per frame. */
  linkJitterMs: number;
  /** Probability that a frame is lost on a link (each frame independently). */
  lossProbability: number;
  /** Minimum spacing between two frames leaving one node on one link, in ms. */
  frameIntervalMs: number;
  /** Relay store limit per node, in messages (spec default 2000). */
  storageLimitMessages: number;
  storageLimitBytes: number;
  inventoryLimit: number;
  mobility: boolean;
  /** Random-waypoint speed in canvas units per simulated second. */
  mobilitySpeed: number;
  mobilityTickMs: number;
  /**
   * full: every signature is created and verified with Ed25519.
   * fast: verification results are memoised (signatures made inside this
   * simulator are recorded as valid when created; anything else is still
   * verified), and the link-scoped SYNC_REQUEST / SYNC_RESPONSE envelopes carry
   * an all-zero placeholder signature that is not checked.
   */
  signatureMode: SignatureMode;
  /** Batching delay before a fresh SYNC_REQUEST (spec §6.2 "short batching delay"). */
  batchDelayMs: number;
  /** Time after which an unanswered offer or unconfirmed transfer is forgotten and retried. */
  syncRetryMs: number;
  handshakeTimeoutMs: number;
  reconnectDelayMs: number;
  defaultMaxHops: number;
  dmLifetimeMs: number;
  sosLifetimeMs: number;
  broadcastLifetimeMs: number;
  ackLifetimeMs: number;
  /** Virtual wall-clock time at simulation start, ms since the Unix epoch. */
  epochMs: number;
  /** Routing log capacity; the oldest entries are dropped beyond it. */
  maxLogEntries: number;
  /** verbose additionally logs every sync offer/response and handshake frame. */
  logLevel: 'routing' | 'verbose';
}

export const DEFAULT_CONFIG: SimConfig = {
  seed: 'disastermesh',
  nodeCount: 12,
  areaWidth: 1000,
  areaHeight: 700,
  layout: 'random',
  range: 260,
  autoLinks: true,
  linkDelayMs: 250,
  linkJitterMs: 0,
  lossProbability: 0,
  frameIntervalMs: 5,
  storageLimitMessages: 2000,
  storageLimitBytes: 8 * 1024 * 1024,
  inventoryLimit: 20000,
  mobility: false,
  mobilitySpeed: 20,
  mobilityTickMs: 500,
  signatureMode: 'full',
  batchDelayMs: 200,
  syncRetryMs: 3000,
  handshakeTimeoutMs: 20000,
  reconnectDelayMs: 1000,
  defaultMaxHops: 16,
  dmLifetimeMs: 24 * 3_600_000,
  sosLifetimeMs: 12 * 3_600_000,
  broadcastLifetimeMs: 6 * 3_600_000,
  ackLifetimeMs: 24 * 3_600_000,
  epochMs: 1_767_225_600_000,
  maxLogEntries: 100_000,
  logLevel: 'routing',
};

export type DeliveryState = 'CREATED' | 'QUEUED' | 'FORWARDED' | 'DELIVERED' | 'READ' | 'EXPIRED' | 'FAILED';

export interface StoredMessage {
  env: Envelope;
  idHex: string;
  type: number;
  priority: number;
  /** Receiver wall clock at receipt (creation time for authored messages). */
  receivedAt: number;
  /** ageSeconds carried by the frame that delivered it (0 for authored). */
  receivedAge: number;
  /** hopCount of the frame that delivered it; -1 for messages authored here. */
  hop: number;
  authored: boolean;
  size: number;
  lifetimeMs: number;
  order: number;
}

export interface EmergencyResponse {
  fromIdHex: string;
  status: number;
  createdAt: number;
  note: string;
}

export interface EmergencyState {
  id: string;
  authorIdHex: string;
  status: number;
  category: number;
  peopleCount: number;
  description: string;
  note: string;
  senderName: string;
  location: Location | null;
  createdAt: number;
  /** createdAt of the newest author update applied so far. */
  appliedUpdateAt: number;
  responses: EmergencyResponse[];
}

export interface InboxItem {
  id: string;
  fromIdHex: string;
  text: string;
  /** Simulated time of receipt. */
  at: number;
  hop: number;
  read: boolean;
}

export interface OutboxItem {
  id: string;
  toIdHex: string;
  toNode: number;
  state: DeliveryState;
  text: string;
}

export interface NodeCounters {
  created: number;
  received: number;
  delivered: number;
  forwarded: number;
  duplicates: number;
  rejected: number;
  evicted: number;
  expired: number;
  ackPurged: number;
  framesSent: number;
  bytesSent: number;
}

export interface LogEntry {
  seq: number;
  /** Simulated ms since start. */
  t: number;
  kind: LogKind;
  node: number;
  peer?: number;
  msg?: string;
  type?: string;
  detail?: string;
}

export type LogKind =
  | 'link_up'
  | 'link_down'
  | 'handshake_ok'
  | 'handshake_fail'
  | 'create'
  | 'offer'
  | 'want'
  | 'send'
  | 'lost'
  | 'confirm'
  | 'accept'
  | 'reject'
  | 'deliver'
  | 'state'
  | 'store'
  | 'purge'
  | 'evict'
  | 'expire'
  | 'sos'
  | 'node_fail'
  | 'node_recover'
  | 'retry'
  | 'info';

export interface MessageRecord {
  id: string;
  label: string;
  type: number;
  typeName: string;
  from: number;
  /** Recipient node index, or null for broadcasts. */
  to: number | null;
  createdAt: number;
  expiresAt: number;
  priority: number;
  maxHops: number;
  size: number;
  /** Author-side delivery state (DIRECT_MESSAGE only; spec §10). */
  state: DeliveryState | null;
  deliveredAt: number | null;
  deliveryHops: number | null;
  ackedAt: number | null;
  readAt: number | null;
  /** Nodes that accepted and processed the message: node → [time, hopCount]. */
  received: Map<number, [number, number]>;
  /** Nodes that completed at least one confirmed transfer of it. */
  forwarders: Set<number>;
  transfers: number;
  duplicates: number;
  framesLost: number;
  /** Generated by the protocol itself (acks), not by a user action. */
  system: boolean;
  /** For SOS_UPDATE / SOS_CANCEL and acks: the referenced message id(s). */
  refs: string[];
  text: string;
}

export interface Transmission {
  from: number;
  to: number;
  t0: number;
  t1: number;
  lost: boolean;
  control: boolean;
  priority: number;
  msg: string | null;
  type: number;
}

export interface PartitionLine {
  id: number;
  x1: number;
  y1: number;
  x2: number;
  y2: number;
}

export interface Metrics {
  messagesCreated: number;
  createdByType: Record<string, number>;
  directMessagesCreated: number;
  directMessagesDelivered: number;
  directMessagesExpired: number;
  directMessagesFailed: number;
  deliveryRatio: number | null;
  averageLatencyMs: number | null;
  maxLatencyMs: number | null;
  /** Index = hopCount at delivery (number of relays), value = delivered DIRECT_MESSAGEs. */
  hopCountDistribution: number[];
  /** Index = hopCount at receipt, value = broadcast receptions (SOS etc.). */
  broadcastHopDistribution: number[];
  broadcastReceptions: number;
  duplicatesRejected: number;
  rejectedByReason: Record<string, number>;
  expiredDrops: number;
  forwardingOperations: number;
  evictions: number;
  notStored: number;
  ackPurges: number;
  framesSent: number;
  framesLost: number;
  bytesSent: number;
  bytesHandshake: number;
  bytesSync: number;
  bytesEnvelopes: number;
  handshakesCompleted: number;
  handshakesFailed: number;
  retries: number;
  signaturesCreated: number;
  signaturesVerified: number;
  verificationCacheHits: number;
  placeholderSignatures: number;
}

export interface SimNodeView {
  index: number;
  label: string;
  identity: Identity;
  x: number;
  y: number;
  failed: boolean;
}
