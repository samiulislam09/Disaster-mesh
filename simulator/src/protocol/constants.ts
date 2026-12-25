/** DMP v1 constants (protocol/specification.md). */

export const PROTOCOL_VERSION = 1;

export const MessageType = {
  DIRECT_MESSAGE: 1,
  PUBLIC_BROADCAST: 2,
  SOS_ALERT: 3,
  SOS_UPDATE: 4,
  SOS_CANCEL: 5,
  LOCATION_SHARE: 6,
  DELIVERY_ACK: 7,
  READ_ACK: 8,
  PEER_ANNOUNCEMENT: 9,
  SYNC_REQUEST: 10,
  SYNC_RESPONSE: 11,
  SAFETY_STATUS: 12,
} as const;
export type MessageTypeCode = (typeof MessageType)[keyof typeof MessageType];
export type MessageTypeName = keyof typeof MessageType;

export const MESSAGE_TYPE_NAMES: Record<number, MessageTypeName> = Object.fromEntries(
  Object.entries(MessageType).map(([name, code]) => [code, name as MessageTypeName]),
);

export const Priority = { LOW: 0, NORMAL: 1, HIGH: 2, EMERGENCY: 3 } as const;
export const PRIORITY_NAMES = ['LOW', 'NORMAL', 'HIGH', 'EMERGENCY'] as const;

export type RecipientRule = 'required' | 'none' | 'optional';

export interface TypeRule {
  recipient: RecipientRule;
  maxPriority: number;
  maxLifetimeMs: number;
  maxHops: number;
  /** Link-scoped types are never stored in the relay store and never forwarded. */
  linkScoped: boolean;
}

const HOUR = 3_600_000;
const MIN = 60_000;

export const TYPE_RULES: Record<number, TypeRule> = {
  1: { recipient: 'required', maxPriority: 1, maxLifetimeMs: 72 * HOUR, maxHops: 16, linkScoped: false },
  2: { recipient: 'none', maxPriority: 1, maxLifetimeMs: 12 * HOUR, maxHops: 16, linkScoped: false },
  3: { recipient: 'none', maxPriority: 3, maxLifetimeMs: 24 * HOUR, maxHops: 16, linkScoped: false },
  4: { recipient: 'none', maxPriority: 3, maxLifetimeMs: 24 * HOUR, maxHops: 16, linkScoped: false },
  5: { recipient: 'none', maxPriority: 3, maxLifetimeMs: 24 * HOUR, maxHops: 16, linkScoped: false },
  6: { recipient: 'optional', maxPriority: 1, maxLifetimeMs: 24 * HOUR, maxHops: 16, linkScoped: false },
  7: { recipient: 'required', maxPriority: 2, maxLifetimeMs: 72 * HOUR, maxHops: 16, linkScoped: false },
  8: { recipient: 'required', maxPriority: 2, maxLifetimeMs: 72 * HOUR, maxHops: 16, linkScoped: false },
  9: { recipient: 'none', maxPriority: 0, maxLifetimeMs: 6 * HOUR, maxHops: 4, linkScoped: false },
  10: { recipient: 'required', maxPriority: 2, maxLifetimeMs: 2 * MIN, maxHops: 0, linkScoped: true },
  11: { recipient: 'required', maxPriority: 2, maxLifetimeMs: 2 * MIN, maxHops: 0, linkScoped: true },
  12: { recipient: 'none', maxPriority: 2, maxLifetimeMs: 72 * HOUR, maxHops: 16, linkScoped: false },
};

export const ENVELOPE_HEADER_LENGTH = 76;
export const ENVELOPE_FIXED_LENGTH = 78;
export const SIGNATURE_LENGTH = 64;
export const MAX_PAYLOAD_LENGTH = 4096;
export const MAX_ENVELOPE_LENGTH = ENVELOPE_FIXED_LENGTH + MAX_PAYLOAD_LENGTH + SIGNATURE_LENGTH; // 4238
export const MAX_FRAME_LENGTH = 4400;
export const MAX_HOPS = 16;
export const MAX_SKEW_MS = 12 * HOUR;
export const CLOCK_MISMATCH_WARN_MS = 10 * MIN;
export const HANDSHAKE_TIMEOUT_MS = 20_000;
export const MAX_MALFORMED_FRAMES = 5;
export const SYNC_PAGE_SIZE = 256;
export const MAX_ACK_IDS = 16;
export const SEALED_OVERHEAD = 32 + 24 + 16;

export const FrameType = { HELLO: 1, AUTH: 2, ENVELOPE: 3, ERROR: 4, BYE: 5 } as const;
export const ErrorCode = {
  UNSUPPORTED_VERSION: 1,
  AUTH_FAILED: 2,
  MALFORMED: 3,
  RATE_LIMITED: 4,
  BLOCKED: 5,
} as const;
export const ERROR_CODE_NAMES: Record<number, string> = {
  1: 'UNSUPPORTED_VERSION',
  2: 'AUTH_FAILED',
  3: 'MALFORMED',
  4: 'RATE_LIMITED',
  5: 'BLOCKED',
};

export const Capability = { RELAY: 1, LOCATION_SOURCE: 2 } as const;

export const SosCategory = {
  MEDICAL: 1,
  FLOOD_RESCUE: 2,
  TRAPPED_PERSON: 3,
  FIRE: 4,
  FOOD_SHORTAGE: 5,
  DRINKING_WATER_SHORTAGE: 6,
  SHELTER_NEEDED: 7,
  MISSING_PERSON: 8,
  OTHER: 9,
} as const;

export const SosStatus = {
  ACTIVE: 1,
  ASSISTANCE_OFFERED: 2,
  ASSISTANCE_REPORTED: 3,
  RESOLVED_BY_SENDER: 4,
  CANCELLED: 5,
  EXPIRED: 6,
} as const;
export const SOS_STATUS_NAMES: Record<number, string> = {
  1: 'ACTIVE',
  2: 'ASSISTANCE_OFFERED',
  3: 'ASSISTANCE_REPORTED',
  4: 'RESOLVED_BY_SENDER',
  5: 'CANCELLED',
  6: 'EXPIRED',
};

/** Flow-control defaults of spec §9. */
export const Limits = {
  LINK_BUCKET_BURST: 600,
  LINK_BUCKET_PER_SECOND: 50,
  AUTHOR_MESSAGES_PER_10_MIN: 60,
  AUTHOR_SOS_ALERTS_PER_10_MIN: 3,
  AUTHOR_SOS_CONTROL_PER_10_MIN: 12,
  AUTHOR_ACKS_PER_10_MIN: 240,
  AUTHOR_ANNOUNCEMENTS_PER_HOUR: 4,
  RELAY_STORE_MESSAGES: 2000,
  RELAY_STORE_BYTES: 8 * 1024 * 1024,
  INVENTORY_IDS: 20000,
} as const;

export const LABEL = {
  ID: 'DMP-ID-v1',
  FINGERPRINT: 'DMP-FP-v1',
  CARD: 'DMP-CARD-v1',
  ENVELOPE: 'DMP-ENV-v1',
  MESSAGE: 'DMP-MSG-v1',
  SEAL: 'DMP-SEAL-v1',
  AUTH: 'DMP-AUTH-v1',
  SESSION: 'DMP-SESSION-v1',
} as const;

export const QR_PREFIX = 'dmesh:1:';
