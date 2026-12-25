/** Link frames (spec §6). */
import { ByteReader, ByteWriter, DecodeError, concatBytes } from './bytes';
import { ENVELOPE_FIXED_LENGTH, FrameType, MAX_FRAME_LENGTH, SIGNATURE_LENGTH } from './constants';

export interface HelloFrame {
  type: 'HELLO';
  version: number;
  minVersion: number;
  capabilities: number;
  timeMs: number;
  nonce: Uint8Array;
  card: Uint8Array;
}
export interface AuthFrame {
  type: 'AUTH';
  signature: Uint8Array;
}
export interface EnvelopeFrame {
  type: 'ENVELOPE';
  hopCount: number;
  ageSeconds: number;
  envelope: Uint8Array;
}
export interface ErrorFrame {
  type: 'ERROR';
  code: number;
}
export interface ByeFrame {
  type: 'BYE';
}
export type Frame = HelloFrame | AuthFrame | EnvelopeFrame | ErrorFrame | ByeFrame;

export function encodeFrame(frame: Frame): Uint8Array {
  switch (frame.type) {
    case 'HELLO':
      if (frame.nonce.length !== 32) throw new RangeError('HELLO nonce must be 32 bytes');
      return new ByteWriter()
        .u8(FrameType.HELLO)
        .u8(frame.version)
        .u8(frame.minVersion)
        .u32(frame.capabilities)
        .u64(frame.timeMs)
        .bytes(frame.nonce)
        .u16(frame.card.length)
        .bytes(frame.card)
        .finish();
    case 'AUTH':
      if (frame.signature.length !== 64) throw new RangeError('AUTH signature must be 64 bytes');
      return concatBytes(Uint8Array.of(FrameType.AUTH), frame.signature);
    case 'ENVELOPE':
      return new ByteWriter()
        .u8(FrameType.ENVELOPE)
        .u8(frame.hopCount)
        .u32(frame.ageSeconds)
        .bytes(frame.envelope)
        .finish();
    case 'ERROR':
      return Uint8Array.of(FrameType.ERROR, frame.code);
    case 'BYE':
      return Uint8Array.of(FrameType.BYE);
  }
}

/** Length of the ENVELOPE frame prefix: type(1) + hopCount(1) + ageSeconds(4). */
export const ENVELOPE_FRAME_PREFIX = 6;

/**
 * Decodes a frame. Throws {@link DecodeError} for anything spec §6 calls
 * malformed: empty or oversized frames, unknown frame types, wrong body
 * lengths. The envelope inside an ENVELOPE frame is not parsed here; that is
 * validation check 1 (see validate.ts).
 */
export function decodeFrame(bytes: Uint8Array): Frame {
  if (bytes.length === 0) throw new DecodeError('empty frame');
  if (bytes.length > MAX_FRAME_LENGTH) throw new DecodeError('frame larger than 4400 bytes');
  const r = new ByteReader(bytes);
  const type = r.u8();
  switch (type) {
    case FrameType.HELLO: {
      const version = r.u8();
      const minVersion = r.u8();
      const capabilities = r.u32();
      const timeMs = r.u64();
      const nonce = r.bytes(32);
      const card = r.bytes(r.u16());
      r.expectEnd();
      return { type: 'HELLO', version, minVersion, capabilities, timeMs, nonce, card };
    }
    case FrameType.AUTH: {
      const signature = r.bytes(64);
      r.expectEnd();
      return { type: 'AUTH', signature };
    }
    case FrameType.ENVELOPE: {
      const hopCount = r.u8();
      const ageSeconds = r.u32();
      const envelope = r.rest();
      if (envelope.length < ENVELOPE_FIXED_LENGTH + SIGNATURE_LENGTH) throw new DecodeError('envelope truncated');
      return { type: 'ENVELOPE', hopCount, ageSeconds, envelope };
    }
    case FrameType.ERROR: {
      const code = r.u8();
      r.expectEnd();
      return { type: 'ERROR', code };
    }
    case FrameType.BYE:
      r.expectEnd();
      return { type: 'BYE' };
    default:
      throw new DecodeError('unknown frame type');
  }
}
