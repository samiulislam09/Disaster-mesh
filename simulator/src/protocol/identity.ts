/** Identity, device id, fingerprint and identity card (spec §2). */
import { ByteReader, ByteWriter, DecodeError, ascii, fromBase64Url, toBase64Url, toHex, utf8 } from './bytes';
import { LABEL, QR_PREFIX } from './constants';
import {
  ed25519PublicKey,
  ed25519Sign,
  ed25519Verify,
  sha256,
  x25519PublicKey,
  type SignFn,
  type VerifyFn,
} from './crypto';

export const CARD_VERSION = 1;

export interface Card {
  version: number;
  edPub: Uint8Array;
  xPub: Uint8Array;
  name: string;
  signature: Uint8Array;
}

export interface Identity {
  name: string;
  /** 32-byte RFC 8032 private seed. */
  edSeed: Uint8Array;
  /** 32 bytes used directly as the X25519 scalar input (clamped by the library). */
  xSeed: Uint8Array;
  edPub: Uint8Array;
  xPub: Uint8Array;
  deviceId: Uint8Array;
  deviceIdHex: string;
  fingerprint: Uint8Array;
  card: Uint8Array;
}

export function deviceIdOf(edPub: Uint8Array): Uint8Array {
  return sha256(ascii(LABEL.ID), edPub).slice(0, 16);
}

export function fingerprintOf(edPub: Uint8Array, xPub: Uint8Array): Uint8Array {
  return sha256(ascii(LABEL.FINGERPRINT), edPub, xPub);
}

/** 16 groups of 4 hex characters, as shown to users. */
export function formatFingerprint(fingerprint: Uint8Array): string {
  return toHex(fingerprint).match(/.{4}/g)!.join(' ');
}

function cardSignedBytes(edPub: Uint8Array, xPub: Uint8Array, name: string): Uint8Array {
  return new ByteWriter().bytes(ascii(LABEL.CARD)).u8(CARD_VERSION).bytes(edPub).bytes(xPub).str(name).finish();
}

export function encodeCard(
  edSeed: Uint8Array,
  edPub: Uint8Array,
  xPub: Uint8Array,
  name: string,
  sign: SignFn = ed25519Sign,
): Uint8Array {
  const nameLength = utf8(name).length;
  if (nameLength < 1 || nameLength > 64) throw new RangeError('card name must be 1..64 bytes');
  const signature = sign(edSeed, cardSignedBytes(edPub, xPub, name));
  return new ByteWriter().u8(CARD_VERSION).bytes(edPub).bytes(xPub).str(name).bytes(signature).finish();
}

/** Parses and verifies a card. Throws {@link DecodeError} when malformed or the signature fails. */
export function decodeCard(bytes: Uint8Array, verify: VerifyFn = ed25519Verify): Card {
  const r = new ByteReader(bytes);
  const version = r.u8();
  if (version !== CARD_VERSION) throw new DecodeError('unsupported card version');
  const edPub = r.bytes(32);
  const xPub = r.bytes(32);
  const name = r.strRange(1, 64, 'card name');
  const signature = r.bytes(64);
  r.expectEnd();
  if (!verify(signature, cardSignedBytes(edPub, xPub, name), edPub)) {
    throw new DecodeError('card signature invalid');
  }
  return { version, edPub, xPub, name, signature };
}

export function cardToQr(card: Uint8Array): string {
  return QR_PREFIX + toBase64Url(card);
}

export function qrToCard(text: string): Uint8Array {
  if (!text.startsWith(QR_PREFIX)) throw new DecodeError('not a dmesh:1: card');
  return fromBase64Url(text.substring(QR_PREFIX.length));
}

export function createIdentity(
  edSeed: Uint8Array,
  xSeed: Uint8Array,
  name: string,
  sign: SignFn = ed25519Sign,
): Identity {
  const edPub = ed25519PublicKey(edSeed);
  const xPub = x25519PublicKey(xSeed);
  const deviceId = deviceIdOf(edPub);
  return {
    name,
    edSeed,
    xSeed,
    edPub,
    xPub,
    deviceId,
    deviceIdHex: toHex(deviceId),
    fingerprint: fingerprintOf(edPub, xPub),
    card: encodeCard(edSeed, edPub, xPub, name, sign),
  };
}
