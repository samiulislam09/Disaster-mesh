/** Envelope encoding, signing and structural parsing (spec §3). */
import { ByteWriter, ascii, concatBytes, toHex } from './bytes';
import {
  ENVELOPE_FIXED_LENGTH,
  ENVELOPE_HEADER_LENGTH,
  LABEL,
  MAX_PAYLOAD_LENGTH,
  SIGNATURE_LENGTH,
} from './constants';
import { ed25519Sign, ed25519Verify, sha256, type SignFn, type VerifyFn } from './crypto';
import { deviceIdOf } from './identity';

export interface EnvelopeFields {
  version: number;
  messageType: number;
  priority: number;
  maxHops: number;
  createdAt: number;
  expiresAt: number;
  senderKey: Uint8Array;
  recipientId: Uint8Array;
  nonce: Uint8Array;
  payload: Uint8Array;
}

export interface Envelope extends EnvelopeFields {
  signature: Uint8Array;
  /** bytes[0 .. 78+N) */
  body: Uint8Array;
  /** body ‖ signature */
  encoded: Uint8Array;
  messageId: Uint8Array;
  idHex: string;
}

export const BROADCAST_RECIPIENT = new Uint8Array(16);

/** First 76 bytes of the envelope; the AEAD associated data of sealed payloads. */
export function encodeHeader(f: Omit<EnvelopeFields, 'payload'>): Uint8Array {
  if (f.senderKey.length !== 32) throw new RangeError('senderKey must be 32 bytes');
  if (f.recipientId.length !== 16) throw new RangeError('recipientId must be 16 bytes');
  if (f.nonce.length !== 8) throw new RangeError('nonce must be 8 bytes');
  return new ByteWriter()
    .u8(f.version)
    .u8(f.messageType)
    .u8(f.priority)
    .u8(f.maxHops)
    .u64(f.createdAt)
    .u64(f.expiresAt)
    .bytes(f.senderKey)
    .bytes(f.recipientId)
    .bytes(f.nonce)
    .finish();
}

export function encodeBody(f: EnvelopeFields): Uint8Array {
  if (f.payload.length > 0xffff) throw new RangeError('payload too long for u16 length');
  return concatBytes(encodeHeader(f), Uint8Array.of(f.payload.length >> 8, f.payload.length & 0xff), f.payload);
}

export function messageIdOf(body: Uint8Array): Uint8Array {
  return sha256(ascii(LABEL.MESSAGE), body).slice(0, 16);
}

export function envelopeSignedBytes(body: Uint8Array): Uint8Array {
  return concatBytes(ascii(LABEL.ENVELOPE), body);
}

/** Assembles an envelope around an existing signature (used by tests and vectors). */
export function assembleEnvelope(fields: EnvelopeFields, signature: Uint8Array): Envelope {
  const body = encodeBody(fields);
  const messageId = messageIdOf(body);
  return {
    ...fields,
    signature,
    body,
    encoded: concatBytes(body, signature),
    messageId,
    idHex: toHex(messageId),
  };
}

export function signEnvelope(fields: EnvelopeFields, edSeed: Uint8Array, sign: SignFn = ed25519Sign): Envelope {
  return assembleEnvelope(fields, sign(edSeed, envelopeSignedBytes(encodeBody(fields))));
}

export function verifyEnvelopeSignature(env: Envelope, verify: VerifyFn = ed25519Verify): boolean {
  return verify(env.signature, envelopeSignedBytes(env.body), env.senderKey);
}

export function senderIdOf(env: Pick<EnvelopeFields, 'senderKey'>): Uint8Array {
  return deviceIdOf(env.senderKey);
}

export type ParseResult = { ok: true; envelope: Envelope } | { ok: false; reason: 'MALFORMED' | 'OVERSIZED' };

function readU64(bytes: Uint8Array, offset: number): number | null {
  let hi = 0;
  let lo = 0;
  for (let i = 0; i < 4; i++) hi = hi * 256 + bytes[offset + i]!;
  for (let i = 4; i < 8; i++) lo = lo * 256 + bytes[offset + i]!;
  if (hi > 0x1fffff) return null;
  return hi * 0x1_0000_0000 + lo;
}

/**
 * Structural parse only (validation check 1). Order of the sub-checks:
 * too short for header + signature → MALFORMED; declared payloadLength > 4096
 * → OVERSIZED; total length ≠ 78 + N + 64 (truncated or trailing bytes) →
 * MALFORMED. Timestamps above 2^53-1 are not representable here → MALFORMED.
 */
export function parseEnvelope(bytes: Uint8Array): ParseResult {
  if (bytes.length < ENVELOPE_FIXED_LENGTH + SIGNATURE_LENGTH) return { ok: false, reason: 'MALFORMED' };
  const payloadLength = (bytes[76]! << 8) | bytes[77]!;
  if (payloadLength > MAX_PAYLOAD_LENGTH) return { ok: false, reason: 'OVERSIZED' };
  const bodyLength = ENVELOPE_FIXED_LENGTH + payloadLength;
  if (bytes.length !== bodyLength + SIGNATURE_LENGTH) return { ok: false, reason: 'MALFORMED' };
  const createdAt = readU64(bytes, 4);
  const expiresAt = readU64(bytes, 12);
  if (createdAt === null || expiresAt === null) return { ok: false, reason: 'MALFORMED' };
  const body = bytes.subarray(0, bodyLength);
  const messageId = messageIdOf(body);
  return {
    ok: true,
    envelope: {
      version: bytes[0]!,
      messageType: bytes[1]!,
      priority: bytes[2]!,
      maxHops: bytes[3]!,
      createdAt,
      expiresAt,
      senderKey: bytes.subarray(20, 52),
      recipientId: bytes.subarray(52, 68),
      nonce: bytes.subarray(68, 76),
      payload: bytes.subarray(ENVELOPE_FIXED_LENGTH, bodyLength),
      signature: bytes.subarray(bodyLength),
      body,
      encoded: bytes,
      messageId,
      idHex: toHex(messageId),
    },
  };
}

export function headerOf(env: Envelope): Uint8Array {
  return env.body.subarray(0, ENVELOPE_HEADER_LENGTH);
}
