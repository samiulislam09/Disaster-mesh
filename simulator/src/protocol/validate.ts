/** Validation pipeline for a received ENVELOPE frame (spec §8). */
import { DecodeError, isAllZero, toHex } from './bytes';
import {
  MAX_FRAME_LENGTH,
  MAX_SKEW_MS,
  MESSAGE_TYPE_NAMES,
  MessageType,
  PROTOCOL_VERSION,
  TYPE_RULES,
  FrameType,
} from './constants';
import { ed25519Verify, type VerifyFn } from './crypto';
import { headerOf, parseEnvelope, senderIdOf, verifyEnvelopeSignature, type Envelope } from './envelope';
import { ENVELOPE_FRAME_PREFIX } from './frames';
import {
  decodeDirectMessagePlaintext,
  decodeLocationSharePlaintext,
  decodePayload,
  type DecodedPayload,
} from './payloads';
import { open } from './sealed';

export type RejectReason =
  | 'MALFORMED'
  | 'OVERSIZED'
  | 'UNSUPPORTED_VERSION'
  | 'UNSUPPORTED_TYPE'
  | 'INVALID_FIELD'
  | 'INVALID_RECIPIENT'
  | 'HOP_LIMIT'
  | 'EXPIRED'
  | 'FROM_FUTURE'
  | 'DUPLICATE'
  | 'BLOCKED'
  | 'RATE_LIMITED'
  | 'INVALID_SIGNATURE';

export interface ValidationContext {
  /** Receiver's clock, ms since Unix epoch. */
  now: number;
  /** Check 8: is this messageId (hex) already in the inventory, tombstones included? */
  hasSeen?: (idHex: string) => boolean;
  /** Check 9: is this author (deviceId hex) blocked locally? */
  isBlocked?: (senderIdHex: string) => boolean;
  /** Check 10: return false to reject as RATE_LIMITED. Must not consume budget. */
  withinRateLimits?: (envelope: Envelope, senderIdHex: string) => boolean;
  /** Check 11. */
  verify?: VerifyFn;
  /**
   * When set and the envelope is a sealed message addressed to this identity,
   * check 12 also opens the payload; a payload that does not authenticate or
   * decode is MALFORMED.
   */
  recipient?: { deviceIdHex: string; xSeed: Uint8Array; xPub: Uint8Array };
}

export type ValidationResult =
  | {
      ok: true;
      hopCount: number;
      ageSeconds: number;
      envelope: Envelope;
      senderIdHex: string;
      recipientIdHex: string;
      broadcast: boolean;
      payload: DecodedPayload;
    }
  | { ok: false; reason: RejectReason; check: number; envelope?: Envelope; hopCount?: number };

function fail(reason: RejectReason, check: number, envelope?: Envelope, hopCount?: number): ValidationResult {
  return { ok: false, reason, check, envelope, hopCount };
}

/** Checks 2–7: everything that depends only on the envelope, the frame metadata and the clock. */
export function checkEnvelopeFields(
  env: Envelope,
  hopCount: number,
  ageSeconds: number,
  now: number,
): { reason: RejectReason; check: number } | null {
  if (env.version !== PROTOCOL_VERSION) return { reason: 'UNSUPPORTED_VERSION', check: 2 };
  const rule = TYPE_RULES[env.messageType];
  if (!rule) return { reason: 'UNSUPPORTED_TYPE', check: 3 };
  const lifetime = env.expiresAt - env.createdAt;
  if (env.priority > rule.maxPriority || lifetime <= 0 || lifetime > rule.maxLifetimeMs || env.maxHops > rule.maxHops) {
    return { reason: 'INVALID_FIELD', check: 4 };
  }
  const broadcast = isAllZero(env.recipientId);
  if ((rule.recipient === 'required' && broadcast) || (rule.recipient === 'none' && !broadcast)) {
    return { reason: 'INVALID_RECIPIENT', check: 5 };
  }
  if (hopCount > env.maxHops) return { reason: 'HOP_LIMIT', check: 6 };
  if (ageSeconds * 1000 >= lifetime || now > env.expiresAt + MAX_SKEW_MS) return { reason: 'EXPIRED', check: 7 };
  if (env.createdAt > now + MAX_SKEW_MS) return { reason: 'FROM_FUTURE', check: 7 };
  return null;
}

/**
 * Runs the twelve checks of spec §8 in order on a complete ENVELOPE frame
 * (`0x03 ‖ hopCount ‖ ageSeconds ‖ envelope`). The first failing check
 * decides the outcome. The function has no side effects: recording the id in
 * the inventory and consuming rate-limit budget is the caller's job and must
 * happen only for `ok` results.
 */
export function validateEnvelopeFrame(frame: Uint8Array, ctx: ValidationContext): ValidationResult {
  // Check 1 — frame and envelope lengths.
  if (frame.length < ENVELOPE_FRAME_PREFIX || frame[0] !== FrameType.ENVELOPE) return fail('MALFORMED', 1);
  const hopCount = frame[1]!;
  const ageSeconds = ((frame[2]! << 24) | (frame[3]! << 16) | (frame[4]! << 8) | frame[5]!) >>> 0;
  const parsed = parseEnvelope(frame.subarray(ENVELOPE_FRAME_PREFIX));
  if (!parsed.ok) return fail(parsed.reason, 1);
  if (frame.length > MAX_FRAME_LENGTH) return fail('MALFORMED', 1);
  const env = parsed.envelope;

  // Checks 2–7.
  const fieldFailure = checkEnvelopeFields(env, hopCount, ageSeconds, ctx.now);
  if (fieldFailure) return fail(fieldFailure.reason, fieldFailure.check, env, hopCount);

  // Check 8 — duplicates.
  if (ctx.hasSeen?.(env.idHex)) return fail('DUPLICATE', 8, env, hopCount);

  // Check 9 — blocked author.
  const senderIdHex = toHex(senderIdOf(env));
  if (ctx.isBlocked?.(senderIdHex)) return fail('BLOCKED', 9, env, hopCount);

  // Check 10 — rate limits.
  if (ctx.withinRateLimits && !ctx.withinRateLimits(env, senderIdHex)) return fail('RATE_LIMITED', 10, env, hopCount);

  // Check 11 — signature.
  if (!verifyEnvelopeSignature(env, ctx.verify ?? ed25519Verify)) return fail('INVALID_SIGNATURE', 11, env, hopCount);

  // Check 12 — payload.
  const broadcast = isAllZero(env.recipientId);
  const recipientIdHex = toHex(env.recipientId);
  let payload: DecodedPayload;
  try {
    payload = decodePayload(env.messageType, env.payload, {
      broadcast,
      senderKey: env.senderKey,
      verify: ctx.verify,
    });
    if (payload.kind === 'sealed' && ctx.recipient && ctx.recipient.deviceIdHex === recipientIdHex) {
      const plaintext = open(env.payload, ctx.recipient.xSeed, ctx.recipient.xPub, headerOf(env));
      if (!plaintext) throw new DecodeError('sealed payload does not authenticate');
      payload =
        env.messageType === MessageType.DIRECT_MESSAGE
          ? decodeDirectMessagePlaintext(plaintext)
          : decodeLocationSharePlaintext(plaintext);
    }
  } catch (e) {
    if (e instanceof DecodeError) return fail('MALFORMED', 12, env, hopCount);
    throw e;
  }

  return { ok: true, hopCount, ageSeconds, envelope: env, senderIdHex, recipientIdHex, broadcast, payload };
}

export function typeName(messageType: number): string {
  return MESSAGE_TYPE_NAMES[messageType] ?? `TYPE_${messageType}`;
}
