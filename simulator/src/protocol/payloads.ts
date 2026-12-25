/**
 * Payload codecs for all twelve DMP v1 message types (spec §4.1).
 * Ids and session tags are lowercase hex strings in the decoded form so the
 * structures are directly JSON-serialisable (they are used as-is in the
 * shared test vectors).
 */
import { ByteReader, ByteWriter, DecodeError, fromHex, toHex, utf8 } from './bytes';
import { MAX_ACK_IDS, MessageType, SEALED_OVERHEAD, SYNC_PAGE_SIZE } from './constants';
import { ed25519Verify, type VerifyFn } from './crypto';
import { decodeCard } from './identity';

// A type alias (not an interface) so it is assignable to plain JSON types.
export type Location = {
  latE7: number;
  lonE7: number;
  /** Decimetres; 4294967295 when unknown. */
  accuracyDm: number;
  capturedAt: number;
  /** 1 device GNSS, 2 entered manually. */
  source: number;
};

export interface SealedPayload {
  kind: 'sealed';
  ephPub: string;
  nonce: string;
  ciphertext: string;
}
export interface DirectMessagePayload {
  kind: 'directMessage';
  text: string;
}
export interface PublicBroadcastPayload {
  kind: 'publicBroadcast';
  senderName: string;
  text: string;
}
export interface SosAlertPayload {
  kind: 'sosAlert';
  category: number;
  peopleCount: number;
  location: Location | null;
  senderName: string;
  description: string;
}
export interface SosUpdatePayload {
  kind: 'sosUpdate';
  emergencyId: string;
  status: number;
  peopleCount: number;
  location: Location | null;
  note: string;
}
export interface SosCancelPayload {
  kind: 'sosCancel';
  emergencyId: string;
  reason: string;
}
export interface LocationSharePublicPayload {
  kind: 'locationShare';
  senderName: string;
  location: Location;
  note: string;
}
export interface LocationSharePrivatePayload {
  kind: 'locationSharePrivate';
  location: Location;
  note: string;
}
export interface AckPayload {
  kind: 'deliveryAck' | 'readAck';
  ids: string[];
}
export interface PeerAnnouncementPayload {
  kind: 'peerAnnouncement';
  card: string;
  edPub: string;
  xPub: string;
  name: string;
}
export interface SyncRequestPayload {
  kind: 'syncRequest';
  sessionTag: string;
  more: boolean;
  ids: string[];
}
export interface SyncResponsePayload {
  kind: 'syncResponse';
  sessionTag: string;
  ids: string[];
}
export interface SafetyStatusPayload {
  kind: 'safetyStatus';
  status: number;
  location: Location | null;
  senderName: string;
  note: string;
}

export type DecodedPayload =
  | SealedPayload
  | DirectMessagePayload
  | PublicBroadcastPayload
  | SosAlertPayload
  | SosUpdatePayload
  | SosCancelPayload
  | LocationSharePublicPayload
  | LocationSharePrivatePayload
  | AckPayload
  | PeerAnnouncementPayload
  | SyncRequestPayload
  | SyncResponsePayload
  | SafetyStatusPayload;

// ---- helpers ---------------------------------------------------------------

function checkStr(text: string, min: number, max: number, what: string): string {
  const n = utf8(text).length;
  if (n < min || n > max) throw new RangeError(`${what} must be ${min}..${max} bytes`);
  return text;
}

function writeLocation(w: ByteWriter, loc: Location): void {
  validateLocation(loc, (m) => new RangeError(m));
  w.i32(loc.latE7).i32(loc.lonE7).u32(loc.accuracyDm).u64(loc.capturedAt).u8(loc.source);
}

function validateLocation(loc: Location, err: (m: string) => Error): void {
  if (Math.abs(loc.latE7) > 900_000_000) throw err('latitude out of range');
  if (Math.abs(loc.lonE7) > 1_800_000_000) throw err('longitude out of range');
  if (loc.source !== 1 && loc.source !== 2) throw err('unknown location source');
}

function readLocation(r: ByteReader): Location {
  const loc: Location = {
    latE7: r.i32(),
    lonE7: r.i32(),
    accuracyDm: r.u32(),
    capturedAt: r.u64(),
    source: r.u8(),
  };
  validateLocation(loc, (m) => new DecodeError(m));
  return loc;
}

function readFlagsLocation(r: ByteReader): Location | null {
  const flags = r.u8();
  if ((flags & 0xfe) !== 0) throw new DecodeError('reserved flag bits set');
  return flags & 1 ? readLocation(r) : null;
}

function writeFlagsLocation(w: ByteWriter, loc: Location | null): void {
  w.u8(loc ? 1 : 0);
  if (loc) writeLocation(w, loc);
}

function writeId(w: ByteWriter, idHex: string): void {
  const b = fromHex(idHex);
  if (b.length !== 16) throw new RangeError('id must be 16 bytes');
  w.bytes(b);
}

function readIds(r: ByteReader, count: number): string[] {
  const ids: string[] = [];
  for (let i = 0; i < count; i++) ids.push(toHex(r.bytes(16)));
  return ids;
}

// ---- encoders --------------------------------------------------------------

/** Plaintext of a DIRECT_MESSAGE (before sealing). */
export function encodeDirectMessagePlaintext(text: string): Uint8Array {
  return new ByteWriter().str(checkStr(text, 1, 2000, 'text')).finish();
}

export function decodeDirectMessagePlaintext(plaintext: Uint8Array): DirectMessagePayload {
  const r = new ByteReader(plaintext);
  const text = r.strRange(1, 2000, 'text');
  r.expectEnd();
  return { kind: 'directMessage', text };
}

export function encodePublicBroadcast(p: Omit<PublicBroadcastPayload, 'kind'>): Uint8Array {
  return new ByteWriter()
    .str(checkStr(p.senderName, 0, 64, 'senderName'))
    .str(checkStr(p.text, 1, 1000, 'text'))
    .finish();
}

export function encodeSosAlert(p: Omit<SosAlertPayload, 'kind'>): Uint8Array {
  if (p.category < 1 || p.category > 9) throw new RangeError('unknown SOS category');
  const w = new ByteWriter().u8(p.category).u16(p.peopleCount);
  writeFlagsLocation(w, p.location);
  return w
    .str(checkStr(p.senderName, 0, 64, 'senderName'))
    .str(checkStr(p.description, 0, 500, 'description'))
    .finish();
}

export function encodeSosUpdate(p: Omit<SosUpdatePayload, 'kind'>): Uint8Array {
  if (p.status < 1 || p.status > 4) throw new RangeError('SOS_UPDATE status must be 1..4');
  const w = new ByteWriter();
  writeId(w, p.emergencyId);
  w.u8(p.status).u16(p.peopleCount);
  writeFlagsLocation(w, p.location);
  return w.str(checkStr(p.note, 0, 500, 'note')).finish();
}

export function encodeSosCancel(p: Omit<SosCancelPayload, 'kind'>): Uint8Array {
  const w = new ByteWriter();
  writeId(w, p.emergencyId);
  return w.str(checkStr(p.reason, 0, 200, 'reason')).finish();
}

export function encodeLocationSharePublic(p: Omit<LocationSharePublicPayload, 'kind'>): Uint8Array {
  const w = new ByteWriter().str(checkStr(p.senderName, 0, 64, 'senderName'));
  writeLocation(w, p.location);
  return w.str(checkStr(p.note, 0, 200, 'note')).finish();
}

/** Plaintext of an addressed LOCATION_SHARE (before sealing). */
export function encodeLocationSharePlaintext(p: Omit<LocationSharePrivatePayload, 'kind'>): Uint8Array {
  const w = new ByteWriter();
  writeLocation(w, p.location);
  return w.str(checkStr(p.note, 0, 200, 'note')).finish();
}

export function decodeLocationSharePlaintext(plaintext: Uint8Array): LocationSharePrivatePayload {
  const r = new ByteReader(plaintext);
  const location = readLocation(r);
  const note = r.strRange(0, 200, 'note');
  r.expectEnd();
  return { kind: 'locationSharePrivate', location, note };
}

export function encodeAck(ids: string[]): Uint8Array {
  if (ids.length < 1 || ids.length > MAX_ACK_IDS) throw new RangeError('ack must name 1..16 ids');
  const w = new ByteWriter().u8(ids.length);
  for (const id of ids) writeId(w, id);
  return w.finish();
}

export function encodeSyncRequest(p: Omit<SyncRequestPayload, 'kind'>): Uint8Array {
  const tag = fromHex(p.sessionTag);
  if (tag.length !== 8) throw new RangeError('sessionTag must be 8 bytes');
  if (p.ids.length > SYNC_PAGE_SIZE) throw new RangeError('too many ids');
  const w = new ByteWriter()
    .bytes(tag)
    .u8(p.more ? 1 : 0)
    .u16(p.ids.length);
  for (const id of p.ids) writeId(w, id);
  return w.finish();
}

export function encodeSyncResponse(p: Omit<SyncResponsePayload, 'kind'>): Uint8Array {
  const tag = fromHex(p.sessionTag);
  if (tag.length !== 8) throw new RangeError('sessionTag must be 8 bytes');
  if (p.ids.length > SYNC_PAGE_SIZE) throw new RangeError('too many ids');
  const w = new ByteWriter().bytes(tag).u16(p.ids.length);
  for (const id of p.ids) writeId(w, id);
  return w.finish();
}

export function encodeSafetyStatus(p: Omit<SafetyStatusPayload, 'kind'>): Uint8Array {
  if (p.status < 1 || p.status > 5) throw new RangeError('unknown safety status');
  const w = new ByteWriter().u8(p.status);
  writeFlagsLocation(w, p.location);
  return w
    .str(checkStr(p.senderName, 0, 64, 'senderName'))
    .str(checkStr(p.note, 0, 200, 'note'))
    .finish();
}

// ---- decoder ---------------------------------------------------------------

export interface PayloadContext {
  /** True when recipientId is all-zero. */
  broadcast: boolean;
  senderKey: Uint8Array;
  verify?: VerifyFn;
}

function decodeSealed(payload: Uint8Array): SealedPayload {
  // A relay cannot look inside; it can only check that the container is long
  // enough to hold ephPub(32) ‖ nonce(24) ‖ tag(16).
  if (payload.length < SEALED_OVERHEAD) throw new DecodeError('sealed payload too short');
  return {
    kind: 'sealed',
    ephPub: toHex(payload.subarray(0, 32)),
    nonce: toHex(payload.subarray(32, 56)),
    ciphertext: toHex(payload.subarray(56)),
  };
}

/**
 * Validation check 12. Throws {@link DecodeError} on truncated fields,
 * trailing bytes, invalid UTF-8 or out-of-range values. Sealed payloads are
 * returned as an opaque {@link SealedPayload}; opening them needs the
 * recipient's key (see sealed.ts).
 */
export function decodePayload(messageType: number, payload: Uint8Array, ctx: PayloadContext): DecodedPayload {
  const r = new ByteReader(payload);
  switch (messageType) {
    case MessageType.DIRECT_MESSAGE:
      return decodeSealed(payload);
    case MessageType.PUBLIC_BROADCAST: {
      const senderName = r.strRange(0, 64, 'senderName');
      const text = r.strRange(1, 1000, 'text');
      r.expectEnd();
      return { kind: 'publicBroadcast', senderName, text };
    }
    case MessageType.SOS_ALERT: {
      const category = r.u8();
      if (category < 1 || category > 9) throw new DecodeError('unknown SOS category');
      const peopleCount = r.u16();
      const location = readFlagsLocation(r);
      const senderName = r.strRange(0, 64, 'senderName');
      const description = r.strRange(0, 500, 'description');
      r.expectEnd();
      return { kind: 'sosAlert', category, peopleCount, location, senderName, description };
    }
    case MessageType.SOS_UPDATE: {
      const emergencyId = toHex(r.bytes(16));
      const status = r.u8();
      if (status < 1 || status > 4) throw new DecodeError('SOS_UPDATE status must be 1..4');
      const peopleCount = r.u16();
      const location = readFlagsLocation(r);
      const note = r.strRange(0, 500, 'note');
      r.expectEnd();
      return { kind: 'sosUpdate', emergencyId, status, peopleCount, location, note };
    }
    case MessageType.SOS_CANCEL: {
      const emergencyId = toHex(r.bytes(16));
      const reason = r.strRange(0, 200, 'reason');
      r.expectEnd();
      return { kind: 'sosCancel', emergencyId, reason };
    }
    case MessageType.LOCATION_SHARE: {
      if (!ctx.broadcast) return decodeSealed(payload);
      const senderName = r.strRange(0, 64, 'senderName');
      const location = readLocation(r);
      const note = r.strRange(0, 200, 'note');
      r.expectEnd();
      return { kind: 'locationShare', senderName, location, note };
    }
    case MessageType.DELIVERY_ACK:
    case MessageType.READ_ACK: {
      const count = r.u8();
      if (count < 1 || count > MAX_ACK_IDS) throw new DecodeError('ack count must be 1..16');
      const ids = readIds(r, count);
      r.expectEnd();
      return { kind: messageType === MessageType.DELIVERY_ACK ? 'deliveryAck' : 'readAck', ids };
    }
    case MessageType.PEER_ANNOUNCEMENT: {
      const card = decodeCard(payload, ctx.verify ?? ed25519Verify);
      if (toHex(card.edPub) !== toHex(ctx.senderKey)) throw new DecodeError('card key does not match senderKey');
      return {
        kind: 'peerAnnouncement',
        card: toHex(payload),
        edPub: toHex(card.edPub),
        xPub: toHex(card.xPub),
        name: card.name,
      };
    }
    case MessageType.SYNC_REQUEST: {
      const sessionTag = toHex(r.bytes(8));
      const flags = r.u8();
      if ((flags & 0xfe) !== 0) throw new DecodeError('reserved flag bits set');
      const count = r.u16();
      if (count > SYNC_PAGE_SIZE) throw new DecodeError('sync count exceeds 256');
      const ids = readIds(r, count);
      r.expectEnd();
      return { kind: 'syncRequest', sessionTag, more: (flags & 1) === 1, ids };
    }
    case MessageType.SYNC_RESPONSE: {
      const sessionTag = toHex(r.bytes(8));
      const count = r.u16();
      if (count > SYNC_PAGE_SIZE) throw new DecodeError('sync count exceeds 256');
      const ids = readIds(r, count);
      r.expectEnd();
      return { kind: 'syncResponse', sessionTag, ids };
    }
    case MessageType.SAFETY_STATUS: {
      const status = r.u8();
      if (status < 1 || status > 5) throw new DecodeError('unknown safety status');
      const location = readFlagsLocation(r);
      const senderName = r.strRange(0, 64, 'senderName');
      const note = r.strRange(0, 200, 'note');
      r.expectEnd();
      return { kind: 'safetyStatus', status, location, senderName, note };
    }
    default:
      throw new DecodeError('unknown message type');
  }
}
