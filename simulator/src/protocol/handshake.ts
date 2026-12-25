/** Link handshake helpers (spec §6.1). */
import { ascii, compareBytes, concatBytes } from './bytes';
import { LABEL } from './constants';
import { ed25519Sign, ed25519Verify, sha256, type SignFn, type VerifyFn } from './crypto';

export function authTranscript(
  myEdPub: Uint8Array,
  peerEdPub: Uint8Array,
  myNonce: Uint8Array,
  peerNonce: Uint8Array,
): Uint8Array {
  return concatBytes(ascii(LABEL.AUTH), myEdPub, peerEdPub, myNonce, peerNonce);
}

export function signAuth(
  myEdSeed: Uint8Array,
  myEdPub: Uint8Array,
  peerEdPub: Uint8Array,
  myNonce: Uint8Array,
  peerNonce: Uint8Array,
  sign: SignFn = ed25519Sign,
): Uint8Array {
  return sign(myEdSeed, authTranscript(myEdPub, peerEdPub, myNonce, peerNonce));
}

/** Verifies the AUTH signature received from the peer (the peer is "my" in its own transcript). */
export function verifyAuth(
  signature: Uint8Array,
  peerEdPub: Uint8Array,
  myEdPub: Uint8Array,
  peerNonce: Uint8Array,
  myNonce: Uint8Array,
  verify: VerifyFn = ed25519Verify,
): boolean {
  return verify(signature, authTranscript(peerEdPub, myEdPub, peerNonce, myNonce), peerEdPub);
}

export function sessionTagOf(nonceA: Uint8Array, nonceB: Uint8Array): Uint8Array {
  const [lo, hi] = compareBytes(nonceA, nonceB) <= 0 ? [nonceA, nonceB] : [nonceB, nonceA];
  return sha256(ascii(LABEL.SESSION), lo, hi).slice(0, 8);
}

/** Returns the session version, or null if either side's minVersion excludes it. */
export function negotiateVersion(
  a: { version: number; minVersion: number },
  b: { version: number; minVersion: number },
): number | null {
  const v = Math.min(a.version, b.version);
  return v < a.minVersion || v < b.minVersion ? null : v;
}
