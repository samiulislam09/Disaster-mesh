/**
 * Deterministic discrete-event simulation of DMP v1 nodes. No React, no DOM,
 * no wall-clock reads: everything is driven by the virtual clock and the
 * seeded PRNG, and real envelopes with real signatures flow between nodes.
 */
import {
  BROADCAST_RECIPIENT,
  CLOCK_MISMATCH_WARN_MS,
  Capability,
  DecodeError,
  ERROR_CODE_NAMES,
  ErrorCode,
  Limits,
  MAX_ACK_IDS,
  MAX_MALFORMED_FRAMES,
  MAX_SKEW_MS,
  MessageType,
  PROTOCOL_VERSION,
  Priority,
  SYNC_PAGE_SIZE,
  SosStatus,
  TYPE_RULES,
  ascii,
  concatBytes,
  createIdentity,
  decodeCard,
  decodeFrame,
  decodePayload,
  deviceIdOf,
  ed25519Sign,
  ed25519Verify,
  encodeAck,
  encodeDirectMessagePlaintext,
  encodeFrame,
  encodeHeader,
  encodePublicBroadcast,
  encodeSafetyStatus,
  encodeSosAlert,
  encodeSosCancel,
  encodeSosUpdate,
  encodeSyncRequest,
  encodeSyncResponse,
  assembleEnvelope,
  equalBytes,
  negotiateVersion,
  seal,
  sessionTagOf,
  sha256,
  signAuth,
  signEnvelope,
  toHex,
  typeName,
  validateEnvelopeFrame,
  verifyAuth,
  type DecodedPayload,
  type Envelope,
  type EnvelopeFields,
  type Identity,
  type SosCancelPayload,
  type SosUpdatePayload,
} from '../protocol';
import { EventQueue } from './eventQueue';
import { Prng } from './prng';
import {
  DEFAULT_CONFIG,
  type DeliveryState,
  type EmergencyState,
  type InboxItem,
  type LogEntry,
  type LogKind,
  type MessageRecord,
  type Metrics,
  type NodeCounters,
  type OutboxItem,
  type PartitionLine,
  type SimConfig,
  type StoredMessage,
  type Transmission,
} from './types';

const TEN_MIN = 600_000;
const HOUR = 3_600_000;
const ZERO_SIGNATURE = new Uint8Array(64);
// A sender paces its ENVELOPE frames at 90 % of the receiver's bucket (spec §9),
// because a frame dropped as RATE_LIMITED is still confirmed by the transport.
const TX_BURST = Limits.LINK_BUCKET_BURST * 0.9;
const TX_PER_MS = (Limits.LINK_BUCKET_PER_SECOND * 0.9) / 1000;

type RateClass = 'other' | 'sosAlert' | 'sosControl' | 'ack' | 'announce';
const RATE_RULES: Record<RateClass, { limit: number; windowMs: number }> = {
  other: { limit: Limits.AUTHOR_MESSAGES_PER_10_MIN, windowMs: TEN_MIN },
  sosAlert: { limit: Limits.AUTHOR_SOS_ALERTS_PER_10_MIN, windowMs: TEN_MIN },
  sosControl: { limit: Limits.AUTHOR_SOS_CONTROL_PER_10_MIN, windowMs: TEN_MIN },
  ack: { limit: Limits.AUTHOR_ACKS_PER_10_MIN, windowMs: TEN_MIN },
  announce: { limit: Limits.AUTHOR_ANNOUNCEMENTS_PER_HOUR, windowMs: HOUR },
};

function rateClassOf(type: number): RateClass | null {
  switch (type) {
    case MessageType.SOS_ALERT:
      return 'sosAlert';
    case MessageType.SOS_UPDATE:
    case MessageType.SOS_CANCEL:
      return 'sosControl';
    case MessageType.DELIVERY_ACK:
    case MessageType.READ_ACK:
      return 'ack';
    case MessageType.PEER_ANNOUNCEMENT:
      return 'announce';
    case MessageType.SYNC_REQUEST:
    case MessageType.SYNC_RESPONSE:
      return null; // link-scoped control traffic: only the per-link bucket applies
    default:
      return 'other';
  }
}

interface QueuedFrame {
  bytes: Uint8Array;
  control: boolean;
  priority: number;
  /** Lower = older = first among equal priority. */
  ageKey: number;
  seq: number;
  type: number;
  msg: string | null;
  bytesClass: 'handshake' | 'sync' | 'envelope';
  /** For a SYNC_REQUEST frame: the offer it carries. */
  request?: SyncRequestState;
}

interface SyncRequestState {
  ids: string[];
  deadline: number;
}

interface FlightState {
  stage: 'offered' | 'queued' | 'sending';
  deadline: number;
  request: SyncRequestState | null;
}

interface Session {
  self: number;
  peer: number;
  conn: Connection;
  myNonce: Uint8Array;
  peerNonce: Uint8Array | null;
  peerEdPub: Uint8Array | null;
  authenticated: boolean;
  tagHex: string;
  offered: Set<string>;
  inFlight: Map<string, FlightState>;
  requests: SyncRequestState[];
  syncPending: boolean;
  outQueue: QueuedFrame[];
  transmitting: boolean;
  lastArrival: number;
  timeoutAt: number;
  bucketTokens: number;
  bucketAt: number;
  /** Sender-side pacing so an honest node never exceeds the peer's per-link bucket. */
  txTokens: number;
  txAt: number;
  malformed: number;
}

interface Connection {
  id: number;
  link: Link;
  closed: boolean;
  sides: [Session, Session];
}

interface Link {
  key: number;
  a: number;
  b: number;
  conn: Connection | null;
  /** Set when a side refused the peer (blocked); no automatic redial. */
  refused: boolean;
}

export interface SimNode {
  index: number;
  label: string;
  identity: Identity;
  x: number;
  y: number;
  failed: boolean;
  clockOffsetMs: number;
  storageLimit: number;
  store: Map<string, StoredMessage>;
  storeBytes: number;
  /** messageId → wall-clock time until which the tombstone is kept. */
  inventory: Map<string, number>;
  peerKnown: Map<number, Set<string>>;
  /** DIRECT_MESSAGE id → identities that sent a DELIVERY_ACK naming it. */
  ackedBy: Map<string, Set<string>>;
  blocked: Set<string>;
  rate: Map<string, Record<RateClass, number[]>>;
  sessions: Map<number, Session>;
  emergencies: Map<string, EmergencyState>;
  inbox: InboxItem[];
  outbox: Map<string, OutboxItem>;
  safety: Map<string, { status: number; createdAt: number; note: string; senderName: string }>;
  announcements: Map<string, string>;
  /** How many times each messageId was accepted and processed here (must stay ≤ 1). */
  processed: Map<string, number>;
  pendingAcks: Array<{ id: string; to: Uint8Array; toHex: string; kind: 'delivery' | 'read' }>;
  ackFlushPending: boolean;
  counters: NodeCounters;
  waypointX: number;
  waypointY: number;
  waypointSpeed: number;
}

export type LiveSetting =
  | 'range'
  | 'autoLinks'
  | 'linkDelayMs'
  | 'linkJitterMs'
  | 'lossProbability'
  | 'storageLimitMessages'
  | 'mobility'
  | 'mobilitySpeed';

export interface SendOptions {
  maxHops?: number;
  ttlMs?: number;
  label?: string;
}

export interface SosOptions extends SendOptions {
  category?: number;
  peopleCount?: number;
  description?: string;
}

export class Simulation {
  readonly config: SimConfig;
  readonly nodes: SimNode[] = [];
  readonly links = new Map<number, Link>();
  readonly manualLinks = new Map<number, 'up' | 'down'>();
  readonly partitions: PartitionLine[] = [];
  readonly messages = new Map<string, MessageRecord>();
  readonly messageOrder: string[] = [];
  readonly transmissions = new Set<Transmission>();
  log: LogEntry[] = [];
  logDropped = 0;
  /** Simulated ms since start. */
  now = 0;
  /** Incremented on every state change the UI may care about. */
  version = 0;

  private readonly queue = new EventQueue();
  private readonly rngKeys: Prng;
  private readonly rngNonce: Prng;
  private readonly rngLink: Prng;
  private readonly rngMove: Prng;
  private readonly rngLayout: Prng;
  private readonly verified = new Set<string>();
  private logSeq = 0;
  private frameSeq = 0;
  private storeSeq = 0;
  private connSeq = 0;
  private partitionSeq = 0;
  private mobilityGeneration = 0;
  private latencySum = 0;
  private latencyMax = 0;
  private readonly m: Metrics = {
    messagesCreated: 0,
    createdByType: {},
    directMessagesCreated: 0,
    directMessagesDelivered: 0,
    directMessagesExpired: 0,
    directMessagesFailed: 0,
    deliveryRatio: null,
    averageLatencyMs: null,
    maxLatencyMs: null,
    hopCountDistribution: new Array<number>(17).fill(0),
    broadcastHopDistribution: new Array<number>(17).fill(0),
    broadcastReceptions: 0,
    duplicatesRejected: 0,
    rejectedByReason: {},
    expiredDrops: 0,
    forwardingOperations: 0,
    evictions: 0,
    notStored: 0,
    ackPurges: 0,
    framesSent: 0,
    framesLost: 0,
    bytesSent: 0,
    bytesHandshake: 0,
    bytesSync: 0,
    bytesEnvelopes: 0,
    handshakesCompleted: 0,
    handshakesFailed: 0,
    retries: 0,
    signaturesCreated: 0,
    signaturesVerified: 0,
    verificationCacheHits: 0,
    placeholderSignatures: 0,
  };

  constructor(config: Partial<SimConfig> = {}) {
    this.config = { ...DEFAULT_CONFIG, ...config };
    const root = new Prng(this.config.seed);
    this.rngKeys = root.fork('keys');
    this.rngNonce = root.fork('nonce');
    this.rngLink = root.fork('link');
    this.rngMove = root.fork('move');
    this.rngLayout = root.fork('layout');
    const n = this.config.nodeCount;
    for (let i = 0; i < n; i++) {
      const [x, y] = this.layoutPosition(i, n);
      this.createNode(x, y);
    }
    this.recomputeLinks();
    if (this.config.mobility) this.startMobility();
  }

  // ---------------------------------------------------------------- crypto

  private readonly sign = (seed: Uint8Array, message: Uint8Array): Uint8Array => {
    this.m.signaturesCreated++;
    return ed25519Sign(seed, message);
  };

  private signFor(identity: Identity, message: Uint8Array): Uint8Array {
    const sig = this.sign(identity.edSeed, message);
    if (this.config.signatureMode === 'fast') this.verified.add(cacheKey(sig, message, identity.edPub));
    return sig;
  }

  private readonly verify = (signature: Uint8Array, message: Uint8Array, publicKey: Uint8Array): boolean => {
    if (this.config.signatureMode === 'fast') {
      const key = cacheKey(signature, message, publicKey);
      if (this.verified.has(key)) {
        this.m.verificationCacheHits++;
        return true;
      }
      this.m.signaturesVerified++;
      const ok = ed25519Verify(signature, message, publicKey);
      if (ok) this.verified.add(key);
      return ok;
    }
    this.m.signaturesVerified++;
    return ed25519Verify(signature, message, publicKey);
  };

  // ----------------------------------------------------------------- nodes

  private layoutPosition(i: number, n: number): [number, number] {
    const { areaWidth: w, areaHeight: h, layout } = this.config;
    switch (layout) {
      case 'line': {
        const gap = n > 1 ? Math.min(this.config.range * 0.9, (w * 0.9) / (n - 1)) : 0;
        return [w / 2 - (gap * (n - 1)) / 2 + gap * i, h / 2];
      }
      case 'ring': {
        const r = Math.min(w, h) * 0.42;
        const a = (2 * Math.PI * i) / n - Math.PI / 2;
        return [w / 2 + r * Math.cos(a), h / 2 + r * Math.sin(a)];
      }
      case 'grid': {
        const cols = Math.ceil(Math.sqrt((n * w) / h));
        const rows = Math.ceil(n / cols);
        const cw = w / cols;
        const ch = h / rows;
        const jx = this.rngLayout.range(-0.2, 0.2) * cw;
        const jy = this.rngLayout.range(-0.2, 0.2) * ch;
        return [(i % cols) * cw + cw / 2 + jx, Math.floor(i / cols) * ch + ch / 2 + jy];
      }
      case 'none':
        return [w / 2, h / 2];
      default:
        return [this.rngLayout.range(0.04, 0.96) * w, this.rngLayout.range(0.04, 0.96) * h];
    }
  }

  private createNode(x: number, y: number, label?: string): SimNode {
    const index = this.nodes.length;
    const name = label ?? nodeLabel(index);
    const identity = createIdentity(this.rngKeys.bytes(32), this.rngKeys.bytes(32), name, this.sign);
    if (this.config.signatureMode === 'fast') {
      // The card signature was just produced by this simulator: record it as verified.
      const signed = identity.card.subarray(0, identity.card.length - 64);
      this.verified.add(
        cacheKey(
          identity.card.subarray(identity.card.length - 64),
          concatBytes(ascii('DMP-CARD-v1'), signed),
          identity.edPub,
        ),
      );
    }
    const node: SimNode = {
      index,
      label: name,
      identity,
      x,
      y,
      failed: false,
      clockOffsetMs: 0,
      storageLimit: this.config.storageLimitMessages,
      store: new Map(),
      storeBytes: 0,
      inventory: new Map(),
      peerKnown: new Map(),
      ackedBy: new Map(),
      blocked: new Set(),
      rate: new Map(),
      sessions: new Map(),
      emergencies: new Map(),
      inbox: [],
      outbox: new Map(),
      safety: new Map(),
      announcements: new Map(),
      processed: new Map(),
      pendingAcks: [],
      ackFlushPending: false,
      counters: {
        created: 0,
        received: 0,
        delivered: 0,
        forwarded: 0,
        duplicates: 0,
        rejected: 0,
        evicted: 0,
        expired: 0,
        ackPurged: 0,
        framesSent: 0,
        bytesSent: 0,
      },
      waypointX: x,
      waypointY: y,
      waypointSpeed: 0,
    };
    this.nodes.push(node);
    return node;
  }

  /** Adds a node at a position (interactive use). Returns its index. */
  addNode(x: number, y: number, label?: string): number {
    if (this.nodes.length >= 500) throw new RangeError('at most 500 nodes');
    const node = this.createNode(x, y, label);
    this.recomputeLinks();
    this.version++;
    return node.index;
  }

  nodeByLabel(label: string): SimNode {
    const node = this.nodes.find((n) => n.label === label);
    if (!node) throw new Error(`unknown node ${label}`);
    return node;
  }

  nodeByDeviceId(idHex: string): SimNode | undefined {
    return this.nodes.find((n) => n.identity.deviceIdHex === idHex);
  }

  /** The node's own wall clock in ms since the Unix epoch. */
  wall(node: SimNode): number {
    return this.config.epochMs + this.now + node.clockOffsetMs;
  }

  private simTimeOfWall(node: SimNode, wall: number): number {
    return wall - this.config.epochMs - node.clockOffsetMs;
  }

  moveNode(index: number, x: number, y: number): void {
    const node = this.nodes[index]!;
    node.x = x;
    node.y = y;
    node.waypointX = x;
    node.waypointY = y;
    this.recomputeLinks();
    this.version++;
  }

  failNode(index: number): void {
    const node = this.nodes[index]!;
    if (node.failed) return;
    node.failed = true;
    this.addLog('node_fail', index, { detail: 'device failed; relay store kept on disk' });
    this.recomputeLinks();
  }

  recoverNode(index: number): void {
    const node = this.nodes[index]!;
    if (!node.failed) return;
    node.failed = false;
    this.addLog('node_recover', index);
    this.recomputeLinks();
  }

  setClockOffset(index: number, offsetMs: number): void {
    this.nodes[index]!.clockOffsetMs = Math.round(offsetMs);
    this.version++;
  }

  setStorageLimit(index: number, limit: number): void {
    this.nodes[index]!.storageLimit = Math.max(1, Math.floor(limit));
    this.version++;
  }

  /** Applies a storage limit to every node (and to nodes created later). */
  setStorageLimitAll(limit: number): void {
    this.config.storageLimitMessages = Math.max(1, Math.floor(limit));
    for (const n of this.nodes) n.storageLimit = this.config.storageLimitMessages;
    this.version++;
  }

  /** Changes run-time parameters of a live simulation (range, delay, loss, storage, movement). */
  updateConfig(change: Partial<Pick<SimConfig, LiveSetting>>): void {
    const { mobility, storageLimitMessages, ...rest } = change;
    Object.assign(this.config, rest);
    if (storageLimitMessages !== undefined) this.setStorageLimitAll(storageLimitMessages);
    if (mobility !== undefined && mobility !== this.config.mobility) this.setMobility(mobility);
    this.recomputeLinks();
    this.version++;
  }

  blockAuthor(index: number, deviceIdHex: string): void {
    const node = this.nodes[index]!;
    node.blocked.add(deviceIdHex);
    for (const s of [...node.sessions.values()]) {
      if (this.nodes[s.peer]!.identity.deviceIdHex === deviceIdHex) {
        s.conn.link.refused = true;
        this.closeConnection(s.conn, 'peer blocked', false);
      }
    }
    this.version++;
  }

  // ----------------------------------------------------------------- links

  private linkKey(a: number, b: number): number {
    return a < b ? a * 1024 + b : b * 1024 + a;
  }

  hasLink(a: number, b: number): boolean {
    return this.links.has(this.linkKey(a, b));
  }

  isAuthenticated(a: number, b: number): boolean {
    const s = this.nodes[a]!.sessions.get(b);
    const r = this.nodes[b]!.sessions.get(a);
    return !!s && !!r && s.authenticated && r.authenticated;
  }

  /** Forces a link up or down regardless of range, or clears the override with null. */
  setManualLink(a: number, b: number, state: 'up' | 'down' | null): void {
    if (a === b) return;
    const key = this.linkKey(a, b);
    if (state === null) this.manualLinks.delete(key);
    else this.manualLinks.set(key, state);
    this.recomputeLinks();
  }

  addPartition(x1: number, y1: number, x2: number, y2: number): number {
    const id = ++this.partitionSeq;
    this.partitions.push({ id, x1, y1, x2, y2 });
    this.addLog('info', -1, { detail: `partition ${id} added: links crossing the line are blocked` });
    this.recomputeLinks();
    return id;
  }

  removePartition(id: number): void {
    const i = this.partitions.findIndex((p) => p.id === id);
    if (i < 0) return;
    this.partitions.splice(i, 1);
    this.addLog('info', -1, { detail: `partition ${id} healed` });
    this.recomputeLinks();
  }

  clearPartitions(): void {
    if (this.partitions.length === 0) return;
    this.partitions.length = 0;
    this.addLog('info', -1, { detail: 'all partitions healed' });
    this.recomputeLinks();
  }

  private crossesPartition(a: SimNode, b: SimNode): boolean {
    for (const p of this.partitions) {
      const dx = p.x2 - p.x1;
      const dy = p.y2 - p.y1;
      const sa = dx * (a.y - p.y1) - dy * (a.x - p.x1);
      const sb = dx * (b.y - p.y1) - dy * (b.x - p.x1);
      if ((sa > 0 && sb < 0) || (sa < 0 && sb > 0)) return true;
    }
    return false;
  }

  /** Re-derives which links exist from positions, range, overrides, partitions and failures. */
  recomputeLinks(): void {
    const nodes = this.nodes;
    const desired = new Set<number>();
    const range2 = this.config.range * this.config.range;
    const consider = (a: SimNode, b: SimNode, inRange: boolean): void => {
      if (a.failed || b.failed) return;
      const key = this.linkKey(a.index, b.index);
      const manual = this.manualLinks.get(key);
      if (manual === 'down') return;
      if (manual !== 'up' && !inRange) return;
      if (this.crossesPartition(a, b)) return;
      desired.add(key);
    };
    if (this.config.autoLinks) {
      for (let i = 0; i < nodes.length; i++) {
        const a = nodes[i]!;
        if (a.failed) continue;
        for (let j = i + 1; j < nodes.length; j++) {
          const b = nodes[j]!;
          const dx = a.x - b.x;
          const dy = a.y - b.y;
          const inRange = dx * dx + dy * dy <= range2;
          if (inRange) consider(a, b, true);
        }
      }
    }
    for (const [key, state] of this.manualLinks) {
      if (state === 'up') consider(nodes[key >> 10]!, nodes[key & 1023]!, false);
    }
    let changed = false;
    for (const key of [...this.links.keys()].sort((x, y) => x - y)) {
      if (!desired.has(key)) {
        this.linkDown(this.links.get(key)!);
        changed = true;
      }
    }
    for (const key of [...desired].sort((x, y) => x - y)) {
      if (!this.links.has(key)) {
        this.linkUp(key);
        changed = true;
      }
    }
    if (changed) this.version++;
  }

  private linkUp(key: number): void {
    const link: Link = { key, a: key >> 10, b: key & 1023, conn: null, refused: false };
    this.links.set(key, link);
    this.addLog('link_up', link.a, { peer: link.b });
    this.openConnection(link);
  }

  private linkDown(link: Link): void {
    this.links.delete(link.key);
    if (link.conn) this.closeConnection(link.conn, 'link down', false);
    this.addLog('link_down', link.a, { peer: link.b });
  }

  // ------------------------------------------------------------ handshake

  private openConnection(link: Link): void {
    const make = (self: number, peer: number, conn: Connection): Session => ({
      self,
      peer,
      conn,
      myNonce: this.rngNonce.bytes(32),
      peerNonce: null,
      peerEdPub: null,
      authenticated: false,
      tagHex: '',
      offered: new Set(),
      inFlight: new Map(),
      requests: [],
      syncPending: false,
      outQueue: [],
      transmitting: false,
      lastArrival: 0,
      timeoutAt: Infinity,
      bucketTokens: Limits.LINK_BUCKET_BURST,
      bucketAt: this.now,
      txTokens: TX_BURST,
      txAt: this.now,
      malformed: 0,
    });
    const conn = { id: ++this.connSeq, link, closed: false } as Connection;
    conn.sides = [make(link.a, link.b, conn), make(link.b, link.a, conn)];
    link.conn = conn;
    for (const s of conn.sides) {
      const node = this.nodes[s.self]!;
      node.sessions.set(s.peer, s);
      this.enqueueFrame(s, {
        bytes: encodeFrame({
          type: 'HELLO',
          version: PROTOCOL_VERSION,
          minVersion: PROTOCOL_VERSION,
          capabilities: Capability.RELAY,
          timeMs: this.wall(node),
          nonce: s.myNonce,
          card: node.identity.card,
        }),
        control: true,
        priority: 3,
        type: 0,
        msg: null,
        bytesClass: 'handshake',
      });
    }
    this.schedule(this.now + this.config.handshakeTimeoutMs, () => {
      if (conn.closed || (conn.sides[0].authenticated && conn.sides[1].authenticated)) return;
      this.m.handshakesFailed++;
      this.addLog('handshake_fail', link.a, { peer: link.b, detail: 'AUTH not received within the handshake timeout' });
      this.closeConnection(conn, 'handshake timeout', true);
    });
  }

  private closeConnection(conn: Connection, reason: string, redial: boolean): void {
    if (conn.closed) return;
    conn.closed = true;
    for (const s of conn.sides) {
      const node = this.nodes[s.self]!;
      if (node.sessions.get(s.peer) === s) node.sessions.delete(s.peer);
      s.outQueue.length = 0;
    }
    const link = conn.link;
    if (link.conn === conn) link.conn = null;
    if (this.config.logLevel === 'verbose') {
      this.addLog('info', link.a, { peer: link.b, detail: `connection closed: ${reason}` });
    }
    if (redial && !link.refused) {
      this.schedule(this.now + this.config.reconnectDelayMs, () => {
        if (this.links.get(link.key) === link && !link.conn && !link.refused) this.openConnection(link);
      });
    }
    this.version++;
  }

  private sendError(session: Session, code: number): void {
    this.enqueueFrame(session, {
      bytes: encodeFrame({ type: 'ERROR', code }),
      control: true,
      priority: 3,
      type: 0,
      msg: null,
      bytesClass: 'handshake',
    });
  }

  private onFrame(session: Session, bytes: Uint8Array): void {
    const node = this.nodes[session.self]!;
    let frame;
    try {
      frame = decodeFrame(bytes);
    } catch (e) {
      if (!(e instanceof DecodeError)) throw e;
      this.countMalformed(session, 'undecodable frame');
      return;
    }
    switch (frame.type) {
      case 'HELLO': {
        if (session.peerNonce) return this.countMalformed(session, 'second HELLO');
        const version = negotiateVersion(
          { version: PROTOCOL_VERSION, minVersion: PROTOCOL_VERSION },
          { version: frame.version, minVersion: frame.minVersion },
        );
        if (version === null) {
          this.sendError(session, ErrorCode.UNSUPPORTED_VERSION);
          return this.failHandshake(session, 'no common protocol version', true);
        }
        let card;
        try {
          card = decodeCard(frame.card, this.verify);
        } catch (e) {
          if (!(e instanceof DecodeError)) throw e;
          this.sendError(session, ErrorCode.AUTH_FAILED);
          return this.failHandshake(session, 'invalid identity card', true);
        }
        if (equalBytes(card.edPub, node.identity.edPub) || equalBytes(frame.nonce, session.myNonce)) {
          return this.failHandshake(session, 'reflection detected', true);
        }
        const peerIdHex = toHex(deviceIdOf(card.edPub));
        if (node.blocked.has(peerIdHex)) {
          this.sendError(session, ErrorCode.BLOCKED);
          session.conn.link.refused = true;
          return this.failHandshake(session, 'peer identity is blocked', false);
        }
        if (Math.abs(frame.timeMs - this.wall(node)) > CLOCK_MISMATCH_WARN_MS) {
          this.addLog('info', node.index, {
            peer: session.peer,
            detail: `clock mismatch: peer clock differs by ${Math.round((frame.timeMs - this.wall(node)) / 60000)} min`,
          });
        }
        session.peerNonce = frame.nonce.slice();
        session.peerEdPub = card.edPub.slice();
        session.tagHex = toHex(sessionTagOf(session.myNonce, session.peerNonce));
        const signature = signAuth(
          node.identity.edSeed,
          node.identity.edPub,
          session.peerEdPub,
          session.myNonce,
          session.peerNonce,
          (_seed, msg) => this.signFor(node.identity, msg),
        );
        this.enqueueFrame(session, {
          bytes: encodeFrame({ type: 'AUTH', signature }),
          control: true,
          priority: 3,
          type: 0,
          msg: null,
          bytesClass: 'handshake',
        });
        return;
      }
      case 'AUTH': {
        if (!session.peerNonce || !session.peerEdPub || session.authenticated) {
          return this.countMalformed(session, 'unexpected AUTH');
        }
        if (
          !verifyAuth(
            frame.signature,
            session.peerEdPub,
            node.identity.edPub,
            session.peerNonce,
            session.myNonce,
            this.verify,
          )
        ) {
          this.sendError(session, ErrorCode.AUTH_FAILED);
          return this.failHandshake(session, 'AUTH signature invalid', true);
        }
        session.authenticated = true;
        const other = session.conn.sides[0] === session ? session.conn.sides[1] : session.conn.sides[0];
        if (other.authenticated) {
          this.m.handshakesCompleted++;
          this.addLog('handshake_ok', session.conn.link.a, {
            peer: session.conn.link.b,
            detail: `session ${session.tagHex}`,
          });
        }
        this.version++;
        this.scheduleSync(session, 0);
        return;
      }
      case 'ENVELOPE':
        if (!session.authenticated) return this.countMalformed(session, 'ENVELOPE before authentication');
        this.onEnvelopeFrame(session, bytes);
        return;
      case 'ERROR':
        if (this.config.logLevel === 'verbose' || frame.code !== ErrorCode.RATE_LIMITED) {
          this.addLog('info', node.index, {
            peer: session.peer,
            detail: `peer sent ERROR(${ERROR_CODE_NAMES[frame.code] ?? frame.code})`,
          });
        }
        if (frame.code === ErrorCode.BLOCKED) session.conn.link.refused = true;
        if (frame.code !== ErrorCode.RATE_LIMITED && frame.code !== ErrorCode.MALFORMED) {
          this.closeConnection(session.conn, 'peer reported an error', false);
        }
        return;
      case 'BYE':
        this.closeConnection(session.conn, 'peer said BYE', false);
        return;
    }
  }

  private failHandshake(session: Session, detail: string, redial: boolean): void {
    this.m.handshakesFailed++;
    this.addLog('handshake_fail', session.self, { peer: session.peer, detail });
    // The ERROR frame (if any) is given one link delay to leave before the transport closes.
    const conn = session.conn;
    this.schedule(this.now + this.config.linkDelayMs + this.config.linkJitterMs + 1, () =>
      this.closeConnection(conn, detail, redial),
    );
  }

  private countMalformed(session: Session, detail: string): void {
    session.malformed++;
    this.bumpReject('MALFORMED');
    this.nodes[session.self]!.counters.rejected++;
    this.addLog('reject', session.self, { peer: session.peer, detail: `MALFORMED (${detail})` });
    if (session.malformed >= MAX_MALFORMED_FRAMES) {
      this.closeConnection(session.conn, 'too many malformed frames', true);
    }
  }

  // ------------------------------------------------------------- transport

  private enqueueFrame(session: Session, frame: Omit<QueuedFrame, 'seq' | 'ageKey'> & { ageKey?: number }): void {
    if (session.conn.closed) return;
    session.outQueue.push({ ...frame, ageKey: frame.ageKey ?? 0, seq: this.frameSeq++ });
    if (!session.transmitting) this.transmitNext(session);
  }

  /** Test hook: injects raw bytes as if `from` had sent them to `to` over their link. */
  injectFrame(from: number, to: number, bytes: Uint8Array): void {
    const s = this.nodes[from]!.sessions.get(to);
    if (!s) throw new Error('no connection between these nodes');
    this.enqueueFrame(s, { bytes, control: true, priority: 3, type: 0, msg: null, bytesClass: 'envelope' });
  }

  private transmitNext(session: Session): void {
    const q = session.outQueue;
    if (session.conn.closed || q.length === 0) {
      session.transmitting = false;
      return;
    }
    // Control frames first, then EMERGENCY → LOW, then oldest first (spec §9).
    let best = 0;
    for (let i = 1; i < q.length; i++) {
      const a = q[i]!;
      const b = q[best]!;
      if (
        (a.control && !b.control) ||
        (a.control === b.control &&
          (a.priority > b.priority ||
            (a.priority === b.priority && (a.ageKey < b.ageKey || (a.ageKey === b.ageKey && a.seq < b.seq)))))
      ) {
        best = i;
      }
    }
    session.transmitting = true;
    if (q[best]!.bytesClass !== 'handshake') {
      session.txTokens = Math.min(TX_BURST, session.txTokens + (this.now - session.txAt) * TX_PER_MS);
      session.txAt = this.now;
      if (session.txTokens < 1) {
        this.schedule(this.now + Math.ceil((1 - session.txTokens) / TX_PER_MS), () => this.transmitNext(session));
        return;
      }
      session.txTokens -= 1;
    }
    const frame = q.splice(best, 1)[0]!;
    const cfg = this.config;
    const node = this.nodes[session.self]!;
    const size = frame.bytes.length;
    this.m.framesSent++;
    this.m.bytesSent += size;
    if (frame.bytesClass === 'handshake') this.m.bytesHandshake += size;
    else if (frame.bytesClass === 'sync') this.m.bytesSync += size;
    else this.m.bytesEnvelopes += size;
    node.counters.framesSent++;
    node.counters.bytesSent += size;

    const lost = cfg.lossProbability > 0 && this.rngLink.float() < cfg.lossProbability;
    const jitter = cfg.linkJitterMs > 0 ? this.rngLink.int(cfg.linkJitterMs + 1) : 0;
    // The transport is ordered per connection: a frame never overtakes an earlier one.
    const arrival = Math.max(this.now + cfg.linkDelayMs + jitter, session.lastArrival);
    session.lastArrival = arrival;
    const tx: Transmission = {
      from: session.self,
      to: session.peer,
      t0: this.now,
      t1: arrival,
      lost,
      control: frame.control,
      priority: frame.priority,
      msg: frame.msg,
      type: frame.type,
    };
    this.transmissions.add(tx);
    const conn = session.conn;
    const flight = frame.msg && !frame.control ? session.inFlight.get(frame.msg) : undefined;
    if (flight) {
      flight.stage = 'sending';
      flight.deadline = arrival + this.retryMs();
      this.armTimeout(session, flight.deadline);
    }
    if (frame.msg && !frame.control) {
      this.addLog('send', session.self, { peer: session.peer, msg: frame.msg, type: typeName(frame.type) });
    }
    if (lost) {
      this.m.framesLost++;
      const rec = frame.msg ? this.messages.get(frame.msg) : undefined;
      if (rec && !frame.control) rec.framesLost++;
      this.schedule(this.now + Math.floor((arrival - this.now) / 2), () => this.transmissions.delete(tx));
      // The transport reports the failed payload to the sender (no confirmation).
      this.schedule(arrival, () => {
        if (!conn.closed) this.onTransferFailed(session, frame);
      });
    } else {
      this.schedule(arrival, () => {
        this.transmissions.delete(tx);
        if (conn.closed) return;
        const peerSession = conn.sides[0] === session ? conn.sides[1] : conn.sides[0];
        this.onFrame(peerSession, frame.bytes);
        if (frame.msg && !frame.control) {
          // The transport confirms the payload to the sender one link delay later.
          const id = frame.msg;
          this.schedule(this.now + cfg.linkDelayMs, () => {
            if (!conn.closed) this.onTransferConfirmed(session, id);
          });
        }
      });
    }
    // Handshake frames are sent stop-and-wait so a re-sent HELLO can never be overtaken by AUTH.
    const nextAt = frame.bytesClass === 'handshake' ? arrival : this.now + cfg.frameIntervalMs;
    this.schedule(nextAt, () => this.transmitNext(session));
  }

  /** A frame was lost on the link: handshake and response frames are re-sent, offers and transfers re-offered. */
  private onTransferFailed(session: Session, frame: QueuedFrame): void {
    this.m.retries++;
    const resend = (): void => {
      session.outQueue.push(frame);
      if (!session.transmitting) this.transmitNext(session);
    };
    if (frame.bytesClass === 'handshake') {
      if (this.config.logLevel === 'verbose') {
        this.addLog('lost', session.self, { peer: session.peer, detail: 'handshake frame lost; sent again' });
      }
      return resend();
    }
    if (frame.type === MessageType.SYNC_RESPONSE) {
      if (this.config.logLevel === 'verbose') {
        this.addLog('lost', session.self, { peer: session.peer, detail: 'SYNC_RESPONSE lost; sent again' });
      }
      return resend();
    }
    if (frame.request) {
      const request = frame.request;
      session.requests = session.requests.filter((r) => r !== request);
      for (const id of request.ids) {
        const f = session.inFlight.get(id);
        if (f && f.request === request && f.stage === 'offered') session.inFlight.delete(id);
      }
      if (this.config.logLevel === 'verbose') {
        this.addLog('lost', session.self, {
          peer: session.peer,
          detail: 'SYNC_REQUEST lost; ids will be offered again',
        });
      }
    } else if (frame.msg) {
      const f = session.inFlight.get(frame.msg);
      if (f && f.stage === 'sending') session.inFlight.delete(frame.msg);
      this.addLog('lost', session.self, {
        peer: session.peer,
        msg: frame.msg,
        type: typeName(frame.type),
        detail: 'transfer failed; will be offered again',
      });
    }
    this.scheduleSync(session, 0);
  }

  // ------------------------------------------------------------------ sync

  private known(node: SimNode, peer: number): Set<string> {
    let set = node.peerKnown.get(peer);
    if (!set) {
      set = new Set();
      node.peerKnown.set(peer, set);
    }
    return set;
  }

  private scheduleSync(session: Session, delay = this.config.batchDelayMs): void {
    if (session.syncPending || session.conn.closed || !session.authenticated) return;
    session.syncPending = true;
    this.schedule(this.now + delay, () => {
      session.syncPending = false;
      if (!session.conn.closed && session.authenticated) this.runSync(session);
    });
  }

  private scheduleSyncAll(node: SimNode): void {
    for (const s of node.sessions.values()) this.scheduleSync(s);
  }

  private isExpired(node: SimNode, s: StoredMessage): boolean {
    const wall = this.wall(node);
    return s.receivedAge * 1000 + (wall - s.receivedAt) >= s.lifetimeMs || wall > s.env.expiresAt + MAX_SKEW_MS;
  }

  private forwardable(s: StoredMessage): boolean {
    return s.authored || s.hop < s.env.maxHops;
  }

  private runSync(session: Session): void {
    const node = this.nodes[session.self]!;
    if (node.failed) return;
    // One unanswered SYNC_REQUEST at a time: SYNC_RESPONSE carries no reference
    // to the request it answers, so overlapping offers would be ambiguous.
    if (session.requests.length > 0) return;
    const known = this.known(node, session.peer);
    const candidates: StoredMessage[] = [];
    for (const s of node.store.values()) {
      if (known.has(s.idHex) || session.inFlight.has(s.idHex)) continue;
      if (!this.forwardable(s) || this.isExpired(node, s)) continue;
      candidates.push(s);
    }
    if (candidates.length === 0) return;
    candidates.sort(
      (a, b) =>
        b.priority - a.priority ||
        a.receivedAt - a.receivedAge * 1000 - (b.receivedAt - b.receivedAge * 1000) ||
        a.order - b.order,
    );
    const page = candidates.slice(0, SYNC_PAGE_SIZE);
    const more = candidates.length > page.length;
    const ids = page.map((s) => s.idHex);
    const request: SyncRequestState = { ids, deadline: this.now + this.retryMs() };
    session.requests.push(request);
    for (const id of ids) {
      session.offered.add(id);
      session.inFlight.set(id, { stage: 'offered', deadline: request.deadline, request });
    }
    const env = this.linkEnvelope(
      node,
      session,
      MessageType.SYNC_REQUEST,
      encodeSyncRequest({ sessionTag: session.tagHex, more, ids }),
    );
    if (this.config.logLevel === 'verbose') {
      this.addLog('offer', node.index, {
        peer: session.peer,
        detail: `${ids.length} id(s)${more ? ', more follow' : ''}`,
      });
    }
    this.enqueueFrame(session, {
      bytes: encodeFrame({ type: 'ENVELOPE', hopCount: 0, ageSeconds: 0, envelope: env.encoded }),
      control: true,
      priority: 3,
      type: MessageType.SYNC_REQUEST,
      msg: null,
      bytesClass: 'sync',
      request,
    });
    this.armTimeout(session, request.deadline);
  }

  /** Builds a link-scoped SYNC envelope. In fast mode it carries a placeholder signature. */
  private linkEnvelope(node: SimNode, session: Session, type: number, payload: Uint8Array): Envelope {
    const createdAt = this.wall(node);
    const fields: EnvelopeFields = {
      version: PROTOCOL_VERSION,
      messageType: type,
      priority: Priority.HIGH,
      maxHops: 0,
      createdAt,
      expiresAt: createdAt + TYPE_RULES[type]!.maxLifetimeMs,
      senderKey: node.identity.edPub,
      recipientId: this.nodes[session.peer]!.identity.deviceId,
      nonce: this.rngNonce.bytes(8),
      payload,
    };
    if (this.config.signatureMode === 'fast') {
      this.m.placeholderSignatures++;
      return assembleEnvelope(fields, ZERO_SIGNATURE);
    }
    return signEnvelope(fields, node.identity.edSeed, this.sign);
  }

  /** Unanswered offers and unconfirmed transfers are forgotten after this long. */
  private retryMs(): number {
    return this.config.syncRetryMs + 4 * (this.config.linkDelayMs + this.config.linkJitterMs);
  }

  private armTimeout(session: Session, at: number): void {
    if (session.timeoutAt <= at && session.timeoutAt > this.now) return;
    session.timeoutAt = at;
    this.schedule(at, () => this.checkTimeouts(session, at));
  }

  private checkTimeouts(session: Session, at: number): void {
    if (session.conn.closed) return;
    if (session.timeoutAt === at) session.timeoutAt = Infinity;
    let dropped = 0;
    let next = Infinity;
    const before = session.requests.length;
    session.requests = session.requests.filter((r) => r.deadline > this.now);
    if (session.requests.length < before) dropped++;
    for (const [id, f] of session.inFlight) {
      if (f.stage === 'queued') continue;
      if (f.deadline <= this.now) {
        session.inFlight.delete(id);
        if (f.stage === 'sending') dropped++;
      } else if (f.deadline < next) {
        next = f.deadline;
      }
    }
    if (dropped > 0) {
      this.m.retries += dropped;
      this.addLog('retry', session.self, {
        peer: session.peer,
        detail: 'offer or transfer timed out; will be offered again',
      });
      this.scheduleSync(session, 0);
    }
    if (next !== Infinity) this.armTimeout(session, next);
  }

  private onSyncRequest(session: Session, payload: DecodedPayload): void {
    if (payload.kind !== 'syncRequest') return;
    const node = this.nodes[session.self]!;
    if (payload.sessionTag !== session.tagHex) {
      this.addLog('reject', node.index, {
        peer: session.peer,
        detail: 'SYNC_REQUEST with a foreign session tag ignored',
      });
      return;
    }
    const known = this.known(node, session.peer);
    const wanted: string[] = [];
    for (const id of payload.ids) {
      known.add(id);
      if (!node.inventory.has(id)) wanted.push(id);
    }
    if (this.config.logLevel === 'verbose') {
      this.addLog('want', node.index, {
        peer: session.peer,
        detail: `${wanted.length} of ${payload.ids.length} offered`,
      });
    }
    const env = this.linkEnvelope(
      node,
      session,
      MessageType.SYNC_RESPONSE,
      encodeSyncResponse({ sessionTag: session.tagHex, ids: wanted }),
    );
    this.enqueueFrame(session, {
      bytes: encodeFrame({ type: 'ENVELOPE', hopCount: 0, ageSeconds: 0, envelope: env.encoded }),
      control: true,
      priority: 3,
      type: MessageType.SYNC_RESPONSE,
      msg: null,
      bytesClass: 'sync',
    });
  }

  private onSyncResponse(session: Session, payload: DecodedPayload): void {
    if (payload.kind !== 'syncResponse') return;
    const node = this.nodes[session.self]!;
    if (payload.sessionTag !== session.tagHex) return;
    // At most one request is outstanding, so the response answers that one.
    const request = session.requests[0];
    if (!request) return;
    session.requests = session.requests.filter((r) => r !== request);
    const wanted = new Set(payload.ids);
    const known = this.known(node, session.peer);
    const toSend: StoredMessage[] = [];
    for (const id of request.ids) {
      const f = session.inFlight.get(id);
      if (!f || f.request !== request || f.stage !== 'offered') continue;
      if (!wanted.has(id)) {
        // The peer has seen it already (holds it or keeps its tombstone).
        session.inFlight.delete(id);
        known.add(id);
        continue;
      }
      const s = node.store.get(id);
      if (!s || !this.forwardable(s) || this.isExpired(node, s)) {
        session.inFlight.delete(id);
        continue;
      }
      f.stage = 'queued';
      f.deadline = Infinity;
      toSend.push(s);
    }
    for (const s of toSend) {
      const wall = this.wall(node);
      const age = Math.max(0, s.receivedAge + Math.floor((wall - s.receivedAt) / 1000));
      this.enqueueFrame(session, {
        bytes: encodeFrame({
          type: 'ENVELOPE',
          hopCount: s.authored ? 0 : s.hop + 1,
          ageSeconds: age,
          envelope: s.env.encoded,
        }),
        control: false,
        priority: s.priority,
        ageKey: s.receivedAt - s.receivedAge * 1000,
        type: s.type,
        msg: s.idHex,
        bytesClass: 'envelope',
      });
    }
    // Whatever became available meanwhile (or the next page) is offered now.
    this.scheduleSync(session, 0);
  }

  private onTransferConfirmed(session: Session, id: string): void {
    const node = this.nodes[session.self]!;
    const f = session.inFlight.get(id);
    if (f && f.stage === 'sending') session.inFlight.delete(id);
    this.known(node, session.peer).add(id);
    node.counters.forwarded++;
    this.m.forwardingOperations++;
    const rec = this.messages.get(id);
    if (rec) {
      rec.transfers++;
      rec.forwarders.add(node.index);
    }
    if (this.config.logLevel === 'verbose') {
      this.addLog('confirm', node.index, { peer: session.peer, msg: id });
    }
    const out = node.outbox.get(id);
    if (out && out.state === 'QUEUED') this.setState(node, out, 'FORWARDED');
    if (session.inFlight.size === 0) this.scheduleSync(session, 0);
    this.version++;
  }

  // ------------------------------------------------------------- receiving

  private onEnvelopeFrame(session: Session, frame: Uint8Array): void {
    const node = this.nodes[session.self]!;
    // Per-link token bucket (spec §9).
    const elapsed = this.now - session.bucketAt;
    session.bucketAt = this.now;
    session.bucketTokens = Math.min(
      Limits.LINK_BUCKET_BURST,
      session.bucketTokens + (elapsed * Limits.LINK_BUCKET_PER_SECOND) / 1000,
    );
    if (session.bucketTokens < 1) {
      this.reject(node, session, 'RATE_LIMITED', undefined, 'link bucket empty');
      this.sendError(session, ErrorCode.RATE_LIMITED);
      return;
    }
    session.bucketTokens -= 1;

    const messageType = frame.length > 7 ? frame[7]! : 0;
    const linkScoped = TYPE_RULES[messageType]?.linkScoped === true;
    const wall = this.wall(node);
    const result = validateEnvelopeFrame(frame, {
      now: wall,
      hasSeen: (id) => node.inventory.has(id),
      isBlocked: (id) => node.blocked.has(id),
      withinRateLimits: (env, senderIdHex) => this.rateAllows(node, senderIdHex, env.messageType, wall),
      verify: linkScoped && this.config.signatureMode === 'fast' ? acceptPlaceholder : this.verify,
      recipient: node.identity,
    });
    if (!result.ok) {
      this.reject(node, session, result.reason, result.envelope);
      return;
    }
    const env = result.envelope;
    if (linkScoped) {
      // Link-scoped envelopes must come from the authenticated peer and be addressed to this node.
      if (
        !session.peerEdPub ||
        !equalBytes(env.senderKey, session.peerEdPub) ||
        result.recipientIdHex !== node.identity.deviceIdHex
      ) {
        this.reject(node, session, 'INVALID_RECIPIENT', env, 'link-scoped envelope not from/to this link');
        return;
      }
      if (env.messageType === MessageType.SYNC_REQUEST) this.onSyncRequest(session, result.payload);
      else this.onSyncResponse(session, result.payload);
      return;
    }

    // Accepted: record id, consume rate budget, process, store, offer onwards.
    this.rateConsume(node, result.senderIdHex, env.messageType, wall);
    this.inventoryAdd(node, env);
    this.known(node, session.peer).add(env.idHex);
    node.processed.set(env.idHex, (node.processed.get(env.idHex) ?? 0) + 1);
    node.counters.received++;
    const rec = this.messages.get(env.idHex);
    if (rec) rec.received.set(node.index, [this.now, result.hopCount]);
    this.addLog('accept', node.index, {
      peer: session.peer,
      msg: env.idHex,
      type: typeName(env.messageType),
      detail: `hop ${result.hopCount}, age ${result.ageSeconds}s`,
    });
    if (result.broadcast) {
      this.m.broadcastReceptions++;
      this.m.broadcastHopDistribution[Math.min(16, result.hopCount)]!++;
    }
    const stored: StoredMessage = {
      env,
      idHex: env.idHex,
      type: env.messageType,
      priority: env.priority,
      receivedAt: wall,
      receivedAge: result.ageSeconds,
      hop: result.hopCount,
      authored: false,
      size: env.encoded.length,
      lifetimeMs: env.expiresAt - env.createdAt,
      order: this.storeSeq++,
    };
    const keep = this.processContent(node, stored, result.payload, result.senderIdHex, result.recipientIdHex);
    // A message whose hop budget is spent cannot be forwarded, so its body is
    // not kept (spec §9); the id stays in the inventory.
    if (keep && this.forwardable(stored) && this.storeInsert(node, stored)) this.scheduleSyncAll(node);
    this.version++;
  }

  private reject(node: SimNode, session: Session, reason: string, env?: Envelope, detail?: string): void {
    this.bumpReject(reason);
    node.counters.rejected++;
    if (reason === 'DUPLICATE') {
      node.counters.duplicates++;
      this.m.duplicatesRejected++;
      if (env) {
        const rec = this.messages.get(env.idHex);
        if (rec) rec.duplicates++;
        // The peer evidently holds it.
        this.known(node, session.peer).add(env.idHex);
      }
    }
    if (reason === 'EXPIRED') this.m.expiredDrops++;
    if (reason === 'MALFORMED') {
      session.malformed++;
      if (session.malformed >= MAX_MALFORMED_FRAMES) {
        this.closeConnection(session.conn, 'too many malformed frames', true);
      }
    }
    this.addLog('reject', node.index, {
      peer: session.peer,
      msg: env?.idHex,
      type: env ? typeName(env.messageType) : undefined,
      detail: detail ? `${reason} (${detail})` : reason,
    });
  }

  private bumpReject(reason: string): void {
    this.m.rejectedByReason[reason] = (this.m.rejectedByReason[reason] ?? 0) + 1;
  }

  // ------------------------------------------------------------ rate limits

  private rateWindow(node: SimNode, senderIdHex: string, cls: RateClass, wall: number): number[] {
    let entry = node.rate.get(senderIdHex);
    if (!entry) {
      entry = { other: [], sosAlert: [], sosControl: [], ack: [], announce: [] };
      node.rate.set(senderIdHex, entry);
    }
    const list = entry[cls];
    const cutoff = wall - RATE_RULES[cls].windowMs;
    let drop = 0;
    while (drop < list.length && list[drop]! <= cutoff) drop++;
    if (drop > 0) list.splice(0, drop);
    return list;
  }

  private rateAllows(node: SimNode, senderIdHex: string, type: number, wall: number): boolean {
    const cls = rateClassOf(type);
    if (!cls) return true;
    return this.rateWindow(node, senderIdHex, cls, wall).length < RATE_RULES[cls].limit;
  }

  private rateConsume(node: SimNode, senderIdHex: string, type: number, wall: number): void {
    const cls = rateClassOf(type);
    if (cls) this.rateWindow(node, senderIdHex, cls, wall).push(wall);
  }

  // ---------------------------------------------------- inventory and store

  private inventoryAdd(node: SimNode, env: Envelope): void {
    node.inventory.set(env.idHex, env.expiresAt + MAX_SKEW_MS);
    if (node.inventory.size > this.config.inventoryLimit) {
      const wall = this.wall(node);
      for (const [id, until] of node.inventory) {
        if (until < wall && !node.store.has(id)) node.inventory.delete(id);
      }
      // Still over the limit: forget the oldest tombstones (insertion order).
      for (const id of node.inventory.keys()) {
        if (node.inventory.size <= this.config.inventoryLimit) break;
        if (!node.store.has(id)) node.inventory.delete(id);
      }
    }
  }

  private storeRemove(node: SimNode, id: string): StoredMessage | undefined {
    const s = node.store.get(id);
    if (!s) return undefined;
    node.store.delete(id);
    node.storeBytes -= s.size;
    return s;
  }

  /** Priority used for eviction ordering: an SOS that is no longer active loses its protection. */
  private evictionPriority(node: SimNode, s: StoredMessage): number {
    if (s.type === MessageType.SOS_ALERT) {
      const e = node.emergencies.get(s.idHex);
      if (e && e.status >= SosStatus.RESOLVED_BY_SENDER) return Priority.LOW;
    }
    return s.priority;
  }

  /** Inserts into the relay store, evicting per spec §9. Returns false if the message is not stored. */
  private storeInsert(node: SimNode, incoming: StoredMessage): boolean {
    const full = (): boolean =>
      node.store.size >= node.storageLimit || node.storeBytes + incoming.size > this.config.storageLimitBytes;
    if (full()) {
      // 1. expired messages
      for (const s of [...node.store.values()]) {
        if (this.isExpired(node, s)) this.expireStored(node, s);
      }
    }
    if (full()) {
      // 2. DIRECT_MESSAGEs already acknowledged
      for (const s of [...node.store.values()]) {
        if (s.type === MessageType.DIRECT_MESSAGE && node.ackedBy.get(s.idHex)?.has(toHex(s.env.recipientId))) {
          this.storeRemove(node, s.idHex);
          node.counters.ackPurged++;
          this.m.ackPurges++;
        }
      }
    }
    while (full()) {
      // 3. lowest priority first, oldest first; never own undelivered messages
      let victim: StoredMessage | null = null;
      let victimPriority = 0;
      for (const s of node.store.values()) {
        if (s.authored) continue;
        const p = this.evictionPriority(node, s);
        if (
          !victim ||
          p < victimPriority ||
          (p === victimPriority &&
            (s.receivedAt - s.receivedAge * 1000 < victim.receivedAt - victim.receivedAge * 1000 ||
              (s.receivedAt - s.receivedAge * 1000 === victim.receivedAt - victim.receivedAge * 1000 &&
                s.order < victim.order)))
        ) {
          victim = s;
          victimPriority = p;
        }
      }
      if (!victim || incoming.priority < victimPriority) {
        this.m.notStored++;
        this.addLog('evict', node.index, {
          msg: incoming.idHex,
          type: typeName(incoming.type),
          detail: 'relay store full: incoming message not stored (id recorded)',
        });
        return false;
      }
      this.storeRemove(node, victim.idHex);
      node.counters.evicted++;
      this.m.evictions++;
      this.addLog('evict', node.index, {
        msg: victim.idHex,
        type: typeName(victim.type),
        detail: 'relay store full: evicted (lowest priority, oldest)',
      });
    }
    node.store.set(incoming.idHex, incoming);
    node.storeBytes += incoming.size;
    if (!incoming.authored) {
      this.addLog('store', node.index, {
        msg: incoming.idHex,
        type: typeName(incoming.type),
        detail: `held for forwarding (${node.store.size}/${node.storageLimit})`,
      });
    }
    this.scheduleExpiry(node, incoming);
    return true;
  }

  private scheduleExpiry(node: SimNode, s: StoredMessage): void {
    const keepUntilWall = Math.min(
      s.receivedAt + s.lifetimeMs - s.receivedAge * 1000,
      s.env.expiresAt + MAX_SKEW_MS + 1,
    );
    const at = Math.max(this.now, this.simTimeOfWall(node, keepUntilWall));
    this.schedule(at, () => {
      if (node.store.get(s.idHex) !== s) return;
      if (this.isExpired(node, s)) this.expireStored(node, s);
      else this.schedule(this.now + 1000, () => this.scheduleExpiry(node, s));
    });
  }

  private expireStored(node: SimNode, s: StoredMessage): void {
    this.storeRemove(node, s.idHex);
    node.counters.expired++;
    this.m.expiredDrops++;
    this.addLog('expire', node.index, { msg: s.idHex, type: typeName(s.type), detail: 'lifetime ended; body dropped' });
    const out = node.outbox.get(s.idHex);
    if (out && (out.state === 'QUEUED' || out.state === 'FORWARDED' || out.state === 'CREATED')) {
      this.setState(node, out, 'EXPIRED');
      this.m.directMessagesExpired++;
    }
    if (s.type === MessageType.SOS_ALERT) {
      const e = node.emergencies.get(s.idHex);
      if (e && e.status < SosStatus.RESOLVED_BY_SENDER) this.setEmergencyStatus(node, e, SosStatus.EXPIRED);
    }
    this.version++;
  }

  // -------------------------------------------------------------- content

  /** Applies the local effect of an accepted message. Returns true if it should be kept for relaying. */
  private processContent(
    node: SimNode,
    s: StoredMessage,
    payload: DecodedPayload,
    senderIdHex: string,
    recipientIdHex: string,
  ): boolean {
    const mine = recipientIdHex === node.identity.deviceIdHex;
    switch (payload.kind) {
      case 'directMessage': {
        node.inbox.push({
          id: s.idHex,
          fromIdHex: senderIdHex,
          text: payload.text,
          at: this.now,
          hop: s.hop,
          read: false,
        });
        node.counters.delivered++;
        const rec = this.messages.get(s.idHex);
        if (rec && rec.deliveredAt === null) {
          rec.deliveredAt = this.now;
          rec.deliveryHops = s.hop;
          const latency = this.now - rec.createdAt;
          this.m.directMessagesDelivered++;
          this.latencySum += latency;
          this.latencyMax = Math.max(this.latencyMax, latency);
          this.m.hopCountDistribution[Math.min(16, s.hop)]!++;
        }
        this.addLog('deliver', node.index, {
          msg: s.idHex,
          type: 'DIRECT_MESSAGE',
          detail: `decrypted by recipient after ${s.hop} relay hop(s)`,
        });
        this.queueAck(node, s.idHex, s.env.senderKey, senderIdHex, 'delivery');
        return false;
      }
      case 'sealed': {
        if (s.type === MessageType.DIRECT_MESSAGE && node.ackedBy.get(s.idHex)?.has(recipientIdHex)) {
          return false; // already acknowledged by its recipient: nothing left to carry
        }
        return true;
      }
      case 'locationSharePrivate':
        return false;
      case 'deliveryAck':
      case 'readAck': {
        for (const id of payload.ids) this.applyAck(node, id, senderIdHex, payload.kind === 'readAck');
        return !mine;
      }
      case 'sosAlert': {
        const e: EmergencyState = {
          id: s.idHex,
          authorIdHex: senderIdHex,
          status: SosStatus.ACTIVE,
          category: payload.category,
          peopleCount: payload.peopleCount,
          description: payload.description,
          note: '',
          senderName: payload.senderName,
          location: payload.location,
          createdAt: s.env.createdAt,
          appliedUpdateAt: 0,
          responses: [],
        };
        node.emergencies.set(s.idHex, e);
        this.addLog('sos', node.index, { msg: s.idHex, type: 'SOS_ALERT', detail: 'emergency recorded: ACTIVE' });
        // Apply updates/cancels that arrived before the alert (out-of-order paths).
        const held: StoredMessage[] = [];
        for (const h of node.store.values()) {
          if (h.type === MessageType.SOS_UPDATE || h.type === MessageType.SOS_CANCEL) held.push(h);
        }
        held.sort((a, b) => a.env.createdAt - b.env.createdAt || a.order - b.order);
        for (const h of held) {
          const p = safeDecodeSosControl(h);
          if (p && p.emergencyId === s.idHex) this.applySosControl(node, h, p, toHex(deviceIdOf(h.env.senderKey)));
        }
        return true;
      }
      case 'sosUpdate':
      case 'sosCancel':
        this.applySosControl(node, s, payload, senderIdHex);
        return true;
      case 'safetyStatus': {
        const prev = node.safety.get(senderIdHex);
        if (!prev || s.env.createdAt > prev.createdAt) {
          node.safety.set(senderIdHex, {
            status: payload.status,
            createdAt: s.env.createdAt,
            note: payload.note,
            senderName: payload.senderName,
          });
        }
        return true;
      }
      case 'peerAnnouncement':
        node.announcements.set(senderIdHex, payload.name);
        return true;
      default:
        return true;
    }
  }

  private applySosControl(
    node: SimNode,
    s: StoredMessage,
    payload: SosUpdatePayload | SosCancelPayload,
    senderIdHex: string,
  ): void {
    const e = node.emergencies.get(payload.emergencyId);
    if (!e) return; // unknown emergency: relay item only, applied if the alert arrives later
    const fromAuthor = senderIdHex === e.authorIdHex;
    const terminal = e.status === SosStatus.RESOLVED_BY_SENDER || e.status === SosStatus.CANCELLED;
    if (payload.kind === 'sosCancel') {
      if (!fromAuthor) {
        this.addLog('sos', node.index, {
          msg: s.idHex,
          type: 'SOS_CANCEL',
          detail: 'ignored: not signed by the author of the SOS',
        });
        return;
      }
      if (terminal) return;
      this.setEmergencyStatus(node, e, SosStatus.CANCELLED);
      return;
    }
    if (!fromAuthor) {
      if (payload.status === SosStatus.ASSISTANCE_OFFERED || payload.status === SosStatus.ASSISTANCE_REPORTED) {
        e.responses.push({
          fromIdHex: senderIdHex,
          status: payload.status,
          createdAt: s.env.createdAt,
          note: payload.note,
        });
        this.addLog('sos', node.index, {
          msg: s.idHex,
          type: 'SOS_UPDATE',
          detail: 'response recorded (does not change the emergency status)',
        });
      } else {
        this.addLog('sos', node.index, {
          msg: s.idHex,
          type: 'SOS_UPDATE',
          detail: 'ignored: status 1/4 from a non-author',
        });
      }
      return;
    }
    if (terminal || s.env.createdAt <= e.appliedUpdateAt) return;
    e.appliedUpdateAt = s.env.createdAt;
    e.peopleCount = payload.peopleCount;
    e.note = payload.note;
    if (payload.location) e.location = payload.location;
    this.setEmergencyStatus(node, e, payload.status);
  }

  private setEmergencyStatus(node: SimNode, e: EmergencyState, status: number): void {
    e.status = status;
    this.addLog('sos', node.index, {
      msg: e.id,
      type: 'SOS_ALERT',
      detail: `emergency status → ${sosStatusName(status)}`,
    });
    this.version++;
  }

  private applyAck(node: SimNode, id: string, ackSenderIdHex: string, read: boolean): void {
    let set = node.ackedBy.get(id);
    if (!set) {
      set = new Set();
      node.ackedBy.set(id, set);
    }
    set.add(ackSenderIdHex);
    const held = node.store.get(id);
    // Meaningful only if the ack is signed by the recipient of the named message.
    if (held && held.type === MessageType.DIRECT_MESSAGE && toHex(held.env.recipientId) === ackSenderIdHex) {
      const out = node.outbox.get(id);
      if (!out) {
        this.storeRemove(node, id);
        node.counters.ackPurged++;
        this.m.ackPurges++;
        this.addLog('purge', node.index, {
          msg: id,
          type: 'DIRECT_MESSAGE',
          detail: 'DELIVERY_ACK seen: stored body dropped, id kept',
        });
      }
    }
    const out = node.outbox.get(id);
    if (out && out.toIdHex === ackSenderIdHex) {
      const rec = this.messages.get(id);
      if (read) {
        if (out.state !== 'READ' && out.state !== 'EXPIRED' && out.state !== 'FAILED') {
          this.setState(node, out, 'READ');
          if (rec) rec.readAt = this.now;
        }
      } else if (out.state === 'QUEUED' || out.state === 'FORWARDED' || out.state === 'CREATED') {
        this.setState(node, out, 'DELIVERED');
        if (rec) rec.ackedAt = this.now;
      }
      this.storeRemove(node, id);
    }
  }

  private setState(node: SimNode, out: OutboxItem, state: DeliveryState): void {
    out.state = state;
    const rec = this.messages.get(out.id);
    if (rec) rec.state = state;
    this.addLog('state', node.index, { msg: out.id, type: 'DIRECT_MESSAGE', detail: `delivery state → ${state}` });
    this.version++;
  }

  private queueAck(node: SimNode, id: string, toKey: Uint8Array, toHexId: string, kind: 'delivery' | 'read'): void {
    node.pendingAcks.push({ id, to: deviceIdOf(toKey), toHex: toHexId, kind });
    this.scheduleAckFlush(node, this.config.batchDelayMs);
  }

  private scheduleAckFlush(node: SimNode, delay: number): void {
    if (node.ackFlushPending) return;
    node.ackFlushPending = true;
    this.schedule(this.now + delay, () => {
      node.ackFlushPending = false;
      this.flushAcks(node);
    });
  }

  /** Sends pending acks, batching up to 16 ids per recipient and kind into one envelope. */
  private flushAcks(node: SimNode): void {
    if (node.failed) {
      if (node.pendingAcks.length > 0) this.scheduleAckFlush(node, 1000);
      return;
    }
    const groups = new Map<string, typeof node.pendingAcks>();
    for (const a of node.pendingAcks) {
      const key = `${a.kind}/${a.toHex}`;
      const g = groups.get(key);
      if (g) g.push(a);
      else groups.set(key, [a]);
    }
    node.pendingAcks = [];
    for (const group of groups.values()) {
      for (let i = 0; i < group.length; i += MAX_ACK_IDS) {
        const chunk = group.slice(i, i + MAX_ACK_IDS);
        const first = chunk[0]!;
        const type = first.kind === 'delivery' ? MessageType.DELIVERY_ACK : MessageType.READ_ACK;
        if (!this.rateAllows(node, node.identity.deviceIdHex, type, this.wall(node))) {
          node.pendingAcks.push(...chunk);
          continue;
        }
        const ids = chunk.map((c) => c.id);
        this.author(node, {
          type,
          priority: Priority.HIGH,
          recipientId: first.to,
          toNode: this.nodeByDeviceId(first.toHex)?.index ?? null,
          maxHops: this.config.defaultMaxHops,
          lifetimeMs: this.config.ackLifetimeMs,
          payload: () => encodeAck(ids),
          system: true,
          refs: ids,
          text: '',
          label: '',
        });
      }
    }
    if (node.pendingAcks.length > 0) this.scheduleAckFlush(node, 10_000);
  }

  // -------------------------------------------------------------- authoring

  private author(
    node: SimNode,
    spec: {
      type: number;
      priority: number;
      recipientId: Uint8Array;
      toNode: number | null;
      maxHops: number;
      lifetimeMs: number;
      payload: (header: Uint8Array) => Uint8Array;
      system: boolean;
      refs: string[];
      text: string;
      label: string;
    },
  ): MessageRecord | null {
    const rule = TYPE_RULES[spec.type]!;
    const wall = this.wall(node);
    const lifetime = Math.max(1, Math.min(spec.lifetimeMs, rule.maxLifetimeMs));
    const header = {
      version: PROTOCOL_VERSION,
      messageType: spec.type,
      priority: Math.min(spec.priority, rule.maxPriority),
      maxHops: Math.max(0, Math.min(spec.maxHops, rule.maxHops)),
      createdAt: wall,
      expiresAt: wall + lifetime,
      senderKey: node.identity.edPub,
      recipientId: spec.recipientId,
      nonce: this.rngNonce.bytes(8),
    };
    const fields: EnvelopeFields = { ...header, payload: spec.payload(encodeHeader(header)) };
    const env = signEnvelope(fields, node.identity.edSeed, (_seed, msg) => this.signFor(node.identity, msg));
    const rec: MessageRecord = {
      id: env.idHex,
      label: spec.label,
      type: spec.type,
      typeName: typeName(spec.type),
      from: node.index,
      to: spec.toNode,
      createdAt: this.now,
      expiresAt: this.now + lifetime,
      priority: header.priority,
      maxHops: header.maxHops,
      size: env.encoded.length,
      state: spec.type === MessageType.DIRECT_MESSAGE ? 'CREATED' : null,
      deliveredAt: null,
      deliveryHops: null,
      ackedAt: null,
      readAt: null,
      received: new Map(),
      forwarders: new Set(),
      transfers: 0,
      duplicates: 0,
      framesLost: 0,
      system: spec.system,
      refs: spec.refs,
      text: spec.text,
    };
    this.messages.set(rec.id, rec);
    this.messageOrder.push(rec.id);
    this.m.messagesCreated++;
    this.m.createdByType[rec.typeName] = (this.m.createdByType[rec.typeName] ?? 0) + 1;
    node.counters.created++;
    const out: OutboxItem | null =
      spec.type === MessageType.DIRECT_MESSAGE
        ? { id: rec.id, toIdHex: toHex(spec.recipientId), toNode: spec.toNode ?? -1, state: 'CREATED', text: spec.text }
        : null;
    if (out) {
      node.outbox.set(rec.id, out);
      this.m.directMessagesCreated++;
    }
    this.addLog('create', node.index, {
      msg: rec.id,
      type: rec.typeName,
      peer: spec.toNode ?? undefined,
      detail: `priority ${header.priority}, maxHops ${header.maxHops}, ${rec.size} bytes`,
    });
    const failed = (why: string): null => {
      if (out) {
        this.setState(node, out, 'FAILED');
        this.m.directMessagesFailed++;
      }
      this.addLog('info', node.index, { msg: rec.id, type: rec.typeName, detail: `not sent: ${why}` });
      return null;
    };
    // An honest node limits itself to what its neighbours would accept.
    if (!this.rateAllows(node, node.identity.deviceIdHex, spec.type, wall)) {
      return failed('own per-author rate limit reached');
    }
    this.rateConsume(node, node.identity.deviceIdHex, spec.type, wall);
    this.inventoryAdd(node, env);
    const stored: StoredMessage = {
      env,
      idHex: env.idHex,
      type: spec.type,
      priority: header.priority,
      receivedAt: wall,
      receivedAge: 0,
      hop: -1,
      authored: true,
      size: env.encoded.length,
      lifetimeMs: lifetime,
      order: this.storeSeq++,
    };
    if (!this.storeInsert(node, stored)) return failed('relay store full of protected messages');
    if (out) this.setState(node, out, 'QUEUED');
    this.scheduleSyncAll(node);
    this.version++;
    return rec;
  }

  private canAct(index: number): SimNode | null {
    const node = this.nodes[index];
    if (!node || node.failed) return null;
    return node;
  }

  /** Sends an encrypted DIRECT_MESSAGE. Returns the message id, or null if it could not be created. */
  sendDirectMessage(from: number, to: number, text: string, opts: SendOptions = {}): string | null {
    const node = this.canAct(from);
    const target = this.nodes[to];
    if (!node || !target || from === to) return null;
    // Simplification: every node knows every other node's identity card
    // (as if exchanged by QR beforehand), so the recipient key is always known.
    const rec = this.author(node, {
      type: MessageType.DIRECT_MESSAGE,
      priority: Priority.NORMAL,
      recipientId: target.identity.deviceId,
      toNode: to,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.dmLifetimeMs,
      payload: (header) =>
        seal({
          ephPriv: this.rngKeys.bytes(32),
          nonce: this.rngNonce.bytes(24),
          recipientXPub: target.identity.xPub,
          header,
          plaintext: encodeDirectMessagePlaintext(text),
        }),
      system: false,
      refs: [],
      text,
      label: opts.label ?? '',
    });
    return rec ? rec.id : (this.messageOrder[this.messageOrder.length - 1] ?? null);
  }

  /** Broadcasts an SOS_ALERT. Returns the emergency id (= message id) or null. */
  sendSos(from: number, opts: SosOptions = {}): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const category = opts.category ?? 9;
    const description = opts.description ?? 'Need help';
    const peopleCount = opts.peopleCount ?? 1;
    const rec = this.author(node, {
      type: MessageType.SOS_ALERT,
      priority: Priority.EMERGENCY,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.sosLifetimeMs,
      payload: () => encodeSosAlert({ category, peopleCount, location: null, senderName: node.label, description }),
      system: false,
      refs: [],
      text: description,
      label: opts.label ?? '',
    });
    if (!rec) return null;
    node.emergencies.set(rec.id, {
      id: rec.id,
      authorIdHex: node.identity.deviceIdHex,
      status: SosStatus.ACTIVE,
      category,
      peopleCount,
      description,
      note: '',
      senderName: node.label,
      location: null,
      createdAt: this.wall(node),
      appliedUpdateAt: 0,
      responses: [],
    });
    this.addLog('sos', node.index, { msg: rec.id, type: 'SOS_ALERT', detail: 'emergency created: ACTIVE' });
    return rec.id;
  }

  /** Sends an SOS_UPDATE for an emergency (author: statuses 1–4; others: 2 or 3). */
  updateSos(from: number, sosId: string, status: number, note = '', opts: SendOptions = {}): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const e = node.emergencies.get(sosId);
    const rec = this.author(node, {
      type: MessageType.SOS_UPDATE,
      priority: e && e.authorIdHex === node.identity.deviceIdHex ? Priority.EMERGENCY : Priority.HIGH,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.sosLifetimeMs,
      payload: () =>
        encodeSosUpdate({ emergencyId: sosId, status, peopleCount: e?.peopleCount ?? 0, location: null, note }),
      system: false,
      refs: [sosId],
      text: note,
      label: opts.label ?? '',
    });
    if (!rec) return null;
    const stored = node.store.get(rec.id);
    if (stored) {
      this.applySosControl(
        node,
        stored,
        { kind: 'sosUpdate', emergencyId: sosId, status, peopleCount: e?.peopleCount ?? 0, location: null, note },
        node.identity.deviceIdHex,
      );
    }
    return rec.id;
  }

  /**
   * Sends an SOS_CANCEL signed by `from`. When `from` is not the author of the
   * SOS this is exactly the "unauthorised cancel" case: a correctly signed
   * envelope that every node relays but none applies.
   */
  cancelSos(from: number, sosId: string, reason = 'cancelled', opts: SendOptions = {}): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const rec = this.author(node, {
      type: MessageType.SOS_CANCEL,
      priority: Priority.EMERGENCY,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.sosLifetimeMs,
      payload: () => encodeSosCancel({ emergencyId: sosId, reason }),
      system: false,
      refs: [sosId],
      text: reason,
      label: opts.label ?? '',
    });
    if (!rec) return null;
    const stored = node.store.get(rec.id);
    if (stored) {
      this.applySosControl(node, stored, { kind: 'sosCancel', emergencyId: sosId, reason }, node.identity.deviceIdHex);
    }
    return rec.id;
  }

  sendPublicBroadcast(from: number, text: string, opts: SendOptions = {}): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const rec = this.author(node, {
      type: MessageType.PUBLIC_BROADCAST,
      priority: Priority.NORMAL,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.broadcastLifetimeMs,
      payload: () => encodePublicBroadcast({ senderName: node.label, text }),
      system: false,
      refs: [],
      text,
      label: opts.label ?? '',
    });
    return rec ? rec.id : null;
  }

  sendSafetyStatus(from: number, status: number, note = '', opts: SendOptions = {}): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const rec = this.author(node, {
      type: MessageType.SAFETY_STATUS,
      priority: Priority.HIGH,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: opts.maxHops ?? this.config.defaultMaxHops,
      lifetimeMs: opts.ttlMs ?? this.config.dmLifetimeMs,
      payload: () => encodeSafetyStatus({ status, location: null, senderName: node.label, note }),
      system: false,
      refs: [],
      text: note,
      label: opts.label ?? '',
    });
    return rec ? rec.id : null;
  }

  sendPeerAnnouncement(from: number): string | null {
    const node = this.canAct(from);
    if (!node) return null;
    const rec = this.author(node, {
      type: MessageType.PEER_ANNOUNCEMENT,
      priority: Priority.LOW,
      recipientId: BROADCAST_RECIPIENT,
      toNode: null,
      maxHops: 4,
      lifetimeMs: 6 * HOUR,
      payload: () => node.identity.card,
      system: false,
      refs: [],
      text: '',
      label: '',
    });
    return rec ? rec.id : null;
  }

  /** The recipient marks a received DIRECT_MESSAGE as read, which sends a READ_ACK. */
  markRead(index: number, messageId: string): boolean {
    const node = this.canAct(index);
    const item = node?.inbox.find((i) => i.id === messageId);
    if (!node || !item || item.read) return false;
    item.read = true;
    const sender = this.nodeByDeviceId(item.fromIdHex);
    if (!sender) return false;
    this.queueAck(node, messageId, sender.identity.edPub, item.fromIdHex, 'read');
    this.version++;
    return true;
  }

  // -------------------------------------------------------------- mobility

  setMobility(on: boolean): void {
    this.config.mobility = on;
    this.mobilityGeneration++;
    if (on) this.startMobility();
    this.version++;
  }

  private startMobility(): void {
    const generation = ++this.mobilityGeneration;
    for (const n of this.nodes) this.pickWaypoint(n);
    const tick = (): void => {
      if (generation !== this.mobilityGeneration || !this.config.mobility) return;
      const step = this.config.mobilityTickMs / 1000;
      for (const n of this.nodes) {
        if (n.failed) continue;
        const dx = n.waypointX - n.x;
        const dy = n.waypointY - n.y;
        const dist = Math.hypot(dx, dy);
        const move = n.waypointSpeed * step;
        if (dist <= move) {
          n.x = n.waypointX;
          n.y = n.waypointY;
          this.pickWaypoint(n);
        } else {
          n.x += (dx / dist) * move;
          n.y += (dy / dist) * move;
        }
      }
      this.recomputeLinks();
      this.version++;
      this.schedule(this.now + this.config.mobilityTickMs, tick);
    };
    this.schedule(this.now + this.config.mobilityTickMs, tick);
  }

  private pickWaypoint(n: SimNode): void {
    n.waypointX = this.rngMove.range(0.04, 0.96) * this.config.areaWidth;
    n.waypointY = this.rngMove.range(0.04, 0.96) * this.config.areaHeight;
    n.waypointSpeed = this.config.mobilitySpeed * this.rngMove.range(0.5, 1.5);
  }

  // ----------------------------------------------------------------- clock

  private schedule(t: number, run: () => void): void {
    this.queue.push(Math.max(Math.ceil(t), this.now), run);
  }

  /** Schedules a scripted action at an absolute simulated time. */
  at(t: number, action: (sim: Simulation) => void): void {
    this.schedule(t, () => action(this));
  }

  get pendingEvents(): number {
    return this.queue.size;
  }

  nextEventTime(): number | null {
    return this.queue.peekTime();
  }

  /**
   * Runs all events up to and including time `t`. `shouldYield` (checked every
   * 32 events) lets an interactive caller stop early to keep the page
   * responsive; it only affects pacing, never the order of events. Returns
   * true when time `t` was reached.
   */
  runUntil(t: number, shouldYield?: () => boolean): boolean {
    // The clock is integer milliseconds: timestamps go into u64 fields.
    t = Math.floor(t);
    let n = 0;
    for (;;) {
      const next = this.queue.peekTime();
      if (next === null || next > t) break;
      const ev = this.queue.pop()!;
      this.now = ev.t;
      ev.run();
      if (shouldYield && (++n & 31) === 0 && shouldYield()) return false;
    }
    if (t > this.now) this.now = t;
    return true;
  }

  advance(ms: number): void {
    this.runUntil(this.now + ms);
  }

  /** Processes exactly one event (jumping the clock to it). Returns false if none is pending. */
  step(): boolean {
    const ev = this.queue.pop();
    if (!ev) return false;
    this.now = ev.t;
    ev.run();
    this.version++;
    return true;
  }

  // ------------------------------------------------------------------- log

  private addLog(kind: LogKind, node: number, extra: Partial<LogEntry> = {}): void {
    const entry: LogEntry = { seq: this.logSeq++, t: this.now, kind, node };
    if (extra.peer !== undefined) entry.peer = extra.peer;
    if (extra.msg !== undefined) entry.msg = extra.msg;
    if (extra.type !== undefined) entry.type = extra.type;
    if (extra.detail !== undefined) entry.detail = extra.detail;
    this.log.push(entry);
    const cap = this.config.maxLogEntries;
    if (this.log.length > cap + Math.max(1000, cap >> 3)) {
      const drop = this.log.length - cap;
      this.logDropped += drop;
      this.log = this.log.slice(drop);
    }
  }

  // --------------------------------------------------------------- queries

  metrics(): Metrics {
    const m = this.m;
    return {
      ...m,
      createdByType: { ...m.createdByType },
      rejectedByReason: { ...m.rejectedByReason },
      hopCountDistribution: [...m.hopCountDistribution],
      broadcastHopDistribution: [...m.broadcastHopDistribution],
      deliveryRatio: m.directMessagesCreated > 0 ? m.directMessagesDelivered / m.directMessagesCreated : null,
      averageLatencyMs: m.directMessagesDelivered > 0 ? this.latencySum / m.directMessagesDelivered : null,
      maxLatencyMs: m.directMessagesDelivered > 0 ? this.latencyMax : null,
    };
  }

  holds(index: number, messageId: string): boolean {
    return this.nodes[index]!.store.has(messageId);
  }

  processedCount(index: number, messageId: string): number {
    return this.nodes[index]!.processed.get(messageId) ?? 0;
  }

  sosStatus(index: number, sosId: string): string | null {
    const e = this.nodes[index]!.emergencies.get(sosId);
    return e ? sosStatusName(e.status) : null;
  }

  neighbours(index: number): number[] {
    const out: number[] = [];
    for (const link of this.links.values()) {
      if (link.a === index) out.push(link.b);
      else if (link.b === index) out.push(link.a);
    }
    return out.sort((x, y) => x - y);
  }

  linkList(): Array<{ a: number; b: number; authenticated: boolean }> {
    return [...this.links.values()]
      .sort((x, y) => x.key - y.key)
      .map((l) => ({ a: l.a, b: l.b, authenticated: this.isAuthenticated(l.a, l.b) }));
  }
}

function acceptPlaceholder(signature: Uint8Array): boolean {
  return equalBytes(signature, ZERO_SIGNATURE);
}

function cacheKey(signature: Uint8Array, message: Uint8Array, publicKey: Uint8Array): string {
  return toHex(sha256(publicKey, signature, message).subarray(0, 16));
}

function safeDecodeSosControl(s: StoredMessage): SosUpdatePayload | SosCancelPayload | null {
  try {
    const p = decodePayload(s.type, s.env.payload, { broadcast: true, senderKey: s.env.senderKey });
    return p.kind === 'sosUpdate' || p.kind === 'sosCancel' ? p : null;
  } catch (e) {
    if (e instanceof DecodeError) return null;
    throw e;
  }
}

export function sosStatusName(status: number): string {
  return (
    ['', 'ACTIVE', 'ASSISTANCE_OFFERED', 'ASSISTANCE_REPORTED', 'RESOLVED_BY_SENDER', 'CANCELLED', 'EXPIRED'][status] ??
    `STATUS_${status}`
  );
}

export function nodeLabel(index: number): string {
  // A..Z, then N26, N27, …
  return index < 26 ? String.fromCharCode(65 + index) : `N${index}`;
}
