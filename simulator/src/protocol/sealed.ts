/** Sealed payloads (spec §5): X25519 + HKDF-SHA256 + XChaCha20-Poly1305. */
import { ascii, concatBytes } from './bytes';
import { LABEL, SEALED_OVERHEAD } from './constants';
import { aeadDecrypt, aeadEncrypt, hkdfSha256, x25519PublicKey, x25519Shared } from './crypto';

export interface SealInput {
  /** Fresh X25519 private key, one per message. */
  ephPriv: Uint8Array;
  /** 24 random bytes. */
  nonce: Uint8Array;
  recipientXPub: Uint8Array;
  /** First 76 bytes of the envelope. */
  header: Uint8Array;
  plaintext: Uint8Array;
}

function deriveKey(shared: Uint8Array, ephPub: Uint8Array, recipientXPub: Uint8Array): Uint8Array {
  return hkdfSha256(shared, concatBytes(ephPub, recipientXPub), ascii(LABEL.SEAL), 32);
}

/** Returns `ephPub ‖ nonce ‖ ct ‖ tag`. Throws if the recipient key yields an all-zero shared secret. */
export function seal(input: SealInput): Uint8Array {
  if (input.nonce.length !== 24) throw new RangeError('seal nonce must be 24 bytes');
  const ephPub = x25519PublicKey(input.ephPriv);
  const shared = x25519Shared(input.ephPriv, input.recipientXPub);
  if (!shared) throw new Error('recipient key rejected (all-zero shared secret)');
  const key = deriveKey(shared, ephPub, input.recipientXPub);
  return concatBytes(ephPub, input.nonce, aeadEncrypt(key, input.nonce, input.plaintext, input.header));
}

/** Returns the plaintext, or null if the payload is malformed or does not authenticate. */
export function open(
  payload: Uint8Array,
  recipientXPriv: Uint8Array,
  recipientXPub: Uint8Array,
  header: Uint8Array,
): Uint8Array | null {
  if (payload.length < SEALED_OVERHEAD) return null;
  const ephPub = payload.subarray(0, 32);
  const nonce = payload.subarray(32, 56);
  const shared = x25519Shared(recipientXPriv, ephPub);
  if (!shared) return null;
  return aeadDecrypt(deriveKey(shared, ephPub, recipientXPub), nonce, payload.subarray(56), header);
}
