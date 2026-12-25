/**
 * Builds the shared DMP v1 test vectors from fixed labels. Everything is
 * derived deterministically (SHA-256 of ASCII labels), so re-running the
 * generator reproduces the file byte for byte. The keys are public test keys.
 */
import {
  BROADCAST_RECIPIENT,
  MessageType,
  Priority,
  TYPE_RULES,
  ascii,
  authTranscript,
  cardToQr,
  concatBytes,
  createIdentity,
  ed25519Sign,
  encodeAck,
  encodeDirectMessagePlaintext,
  encodeFrame,
  encodeHeader,
  encodeLocationSharePlaintext,
  encodeLocationSharePublic,
  encodePublicBroadcast,
  encodeSafetyStatus,
  encodeSosAlert,
  encodeSosCancel,
  encodeSosUpdate,
  encodeSyncRequest,
  encodeSyncResponse,
  formatFingerprint,
  hkdfSha256,
  seal,
  sessionTagOf,
  sha256,
  signAuth,
  signEnvelope,
  toHex,
  typeName,
  utf8,
  x25519PublicKey,
  x25519Shared,
  type Envelope,
  type EnvelopeFields,
  type Identity,
  type Location,
} from '../src/protocol';

export const VECTOR_BASE_TIME = 1_767_225_600_000; // 2026-01-01T00:00:00Z
const HOUR = 3_600_000;

/** Deterministic pseudo-random bytes for a label: SHA-256(label ‖ counter) blocks. */
export function det(label: string, length: number): Uint8Array {
  const out = new Uint8Array(length);
  for (let i = 0, block = 0; i < length; block++) {
    const h = sha256(ascii(`dmp-v1-vectors/${label}/${block}`));
    for (let j = 0; j < h.length && i < length; j++) out[i++] = h[j]!;
  }
  return out;
}

type Json = string | number | boolean | null | Json[] | { [key: string]: Json };

const IDENTITY_NAMES: Array<[string, string]> = [
  ['alice', 'Alice'],
  ['bob', 'Bob'],
  ['carol', 'ক্যারল'],
  ['dave', 'Dave (relay 4)'],
];

export function buildIdentities(): Map<string, Identity> {
  const map = new Map<string, Identity>();
  for (const [id, name] of IDENTITY_NAMES) {
    map.set(id, createIdentity(det(`identity/${id}/ed`, 32), det(`identity/${id}/x`, 32), name));
  }
  return map;
}

const LOCATION: Location = {
  latE7: 238_103_000, // Dhaka
  lonE7: 904_125_000,
  accuracyDm: 125,
  capturedAt: VECTOR_BASE_TIME - 30_000,
  source: 1,
};
const LOCATION_SOUTH_WEST: Location = {
  latE7: -338_688_000,
  lonE7: -1_512_093_000,
  accuracyDm: 0xffffffff,
  capturedAt: VECTOR_BASE_TIME,
  source: 2,
};

interface EnvelopeSpec {
  name: string;
  sender: string;
  recipient: string | null;
  messageType: number;
  priority: number;
  maxHops: number;
  createdAt?: number;
  lifetimeMs: number;
  /** Either a ready payload, or a sealed plaintext to be sealed for the recipient. */
  payload?: Uint8Array;
  sealedPlaintext?: Uint8Array;
  payloadFields: Json;
}

function fieldsJson(f: EnvelopeFields): Json {
  return {
    version: f.version,
    messageType: f.messageType,
    typeName: typeName(f.messageType),
    priority: f.priority,
    maxHops: f.maxHops,
    createdAt: f.createdAt,
    expiresAt: f.expiresAt,
    senderKey: toHex(f.senderKey),
    recipientId: toHex(f.recipientId),
    nonce: toHex(f.nonce),
    payload: toHex(f.payload),
  };
}

function frameOf(envelope: Uint8Array, hopCount = 0, ageSeconds = 0): Uint8Array {
  return encodeFrame({ type: 'ENVELOPE', hopCount, ageSeconds, envelope });
}

export function buildVectors(): Json {
  const ids = buildIdentities();
  const id = (name: string): Identity => ids.get(name)!;
  const alice = id('alice');
  const bob = id('bob');
  const carol = id('carol');

  // ---- identities ---------------------------------------------------------
  const identities: Json[] = [...ids.entries()].map(([key, i]) => ({
    id: key,
    name: i.name,
    edSeed: toHex(i.edSeed),
    xSeed: toHex(i.xSeed),
    edPub: toHex(i.edPub),
    xPub: toHex(i.xPub),
    deviceId: i.deviceIdHex,
    fingerprint: toHex(i.fingerprint),
    fingerprintDisplay: formatFingerprint(i.fingerprint),
    card: toHex(i.card),
    qr: cardToQr(i.card),
  }));

  // ---- envelopes ----------------------------------------------------------
  const built = new Map<string, Envelope>();
  const envelopes: Json[] = [];

  const build = (spec: EnvelopeSpec): Envelope => {
    const sender = id(spec.sender);
    const recipient = spec.recipient ? id(spec.recipient) : null;
    const createdAt = spec.createdAt ?? VECTOR_BASE_TIME;
    const header = {
      version: 1,
      messageType: spec.messageType,
      priority: spec.priority,
      maxHops: spec.maxHops,
      createdAt,
      expiresAt: createdAt + spec.lifetimeMs,
      senderKey: sender.edPub,
      recipientId: recipient ? recipient.deviceId : BROADCAST_RECIPIENT,
      nonce: det(`envelope/${spec.name}/nonce`, 8),
    };
    let payload = spec.payload;
    let sealedJson: Json = null;
    if (spec.sealedPlaintext) {
      const ephPriv = det(`envelope/${spec.name}/eph`, 32);
      const sealNonce = det(`envelope/${spec.name}/seal-nonce`, 24);
      payload = seal({
        ephPriv,
        nonce: sealNonce,
        recipientXPub: recipient!.xPub,
        header: encodeHeader(header),
        plaintext: spec.sealedPlaintext,
      });
      sealedJson = {
        ephPriv: toHex(ephPriv),
        ephPub: toHex(x25519PublicKey(ephPriv)),
        nonce: toHex(sealNonce),
        plaintext: toHex(spec.sealedPlaintext),
      };
    }
    const fields: EnvelopeFields = { ...header, payload: payload! };
    const env = signEnvelope(fields, sender.edSeed);
    built.set(spec.name, env);
    envelopes.push({
      name: spec.name,
      sender: spec.sender,
      recipient: spec.recipient,
      fields: fieldsJson(fields),
      payloadFields: spec.payloadFields,
      sealed: sealedJson,
      header: toHex(encodeHeader(header)),
      body: toHex(env.body),
      signature: toHex(env.signature),
      messageId: env.idHex,
      encoded: toHex(env.encoded),
      frame: toHex(frameOf(env.encoded)),
      now: createdAt + 1000,
    });
    return env;
  };

  build({
    name: 'direct_message',
    sender: 'alice',
    recipient: 'bob',
    messageType: MessageType.DIRECT_MESSAGE,
    priority: Priority.NORMAL,
    maxHops: 8,
    lifetimeMs: 24 * HOUR,
    sealedPlaintext: encodeDirectMessagePlaintext('Are you safe? আমরা স্কুলে আছি।'),
    payloadFields: { kind: 'directMessage', text: 'Are you safe? আমরা স্কুলে আছি।' },
  });
  build({
    name: 'public_broadcast',
    sender: 'bob',
    recipient: null,
    messageType: MessageType.PUBLIC_BROADCAST,
    priority: Priority.NORMAL,
    maxHops: 16,
    lifetimeMs: 12 * HOUR,
    payload: encodePublicBroadcast({ senderName: 'Bob', text: 'Shelter open at the primary school.' }),
    payloadFields: { kind: 'publicBroadcast', senderName: 'Bob', text: 'Shelter open at the primary school.' },
  });
  const sosAlertFields = {
    category: 2,
    peopleCount: 4,
    location: LOCATION,
    senderName: 'ক্যারল',
    description: 'Water rising, on the roof. পানি বাড়ছে।',
  };
  const sos = build({
    name: 'sos_alert',
    sender: 'carol',
    recipient: null,
    messageType: MessageType.SOS_ALERT,
    priority: Priority.EMERGENCY,
    maxHops: 16,
    lifetimeMs: 24 * HOUR,
    payload: encodeSosAlert(sosAlertFields),
    payloadFields: { kind: 'sosAlert', ...sosAlertFields },
  });
  const sosNoLoc = { category: 9, peopleCount: 1, location: null, senderName: '', description: '' };
  build({
    name: 'sos_alert_minimal',
    sender: 'alice',
    recipient: null,
    messageType: MessageType.SOS_ALERT,
    priority: Priority.EMERGENCY,
    maxHops: 0,
    lifetimeMs: 1,
    payload: encodeSosAlert(sosNoLoc),
    payloadFields: { kind: 'sosAlert', ...sosNoLoc },
  });
  const sosUpdate = { emergencyId: sos.idHex, status: 4, peopleCount: 4, location: null, note: 'Rescued by boat.' };
  build({
    name: 'sos_update',
    sender: 'carol',
    recipient: null,
    messageType: MessageType.SOS_UPDATE,
    priority: Priority.EMERGENCY,
    maxHops: 16,
    createdAt: VECTOR_BASE_TIME + 600_000,
    lifetimeMs: 24 * HOUR,
    payload: encodeSosUpdate(sosUpdate),
    payloadFields: { kind: 'sosUpdate', ...sosUpdate },
  });
  const sosResponse = {
    emergencyId: sos.idHex,
    status: 2,
    peopleCount: 0,
    location: LOCATION_SOUTH_WEST,
    note: 'We have a boat nearby.',
  };
  build({
    name: 'sos_update_response_with_location',
    sender: 'dave',
    recipient: null,
    messageType: MessageType.SOS_UPDATE,
    priority: Priority.HIGH,
    maxHops: 16,
    createdAt: VECTOR_BASE_TIME + 300_000,
    lifetimeMs: 6 * HOUR,
    payload: encodeSosUpdate(sosResponse),
    payloadFields: { kind: 'sosUpdate', ...sosResponse },
  });
  const sosCancel = { emergencyId: sos.idHex, reason: 'False alarm' };
  build({
    name: 'sos_cancel',
    sender: 'carol',
    recipient: null,
    messageType: MessageType.SOS_CANCEL,
    priority: Priority.EMERGENCY,
    maxHops: 16,
    createdAt: VECTOR_BASE_TIME + 900_000,
    lifetimeMs: 24 * HOUR,
    payload: encodeSosCancel(sosCancel),
    payloadFields: { kind: 'sosCancel', ...sosCancel },
  });
  const locPublic = { senderName: 'Alice', location: LOCATION, note: 'At the embankment' };
  build({
    name: 'location_share_public',
    sender: 'alice',
    recipient: null,
    messageType: MessageType.LOCATION_SHARE,
    priority: Priority.NORMAL,
    maxHops: 8,
    lifetimeMs: 2 * HOUR,
    payload: encodeLocationSharePublic(locPublic),
    payloadFields: { kind: 'locationShare', ...locPublic },
  });
  const locPrivate = { location: LOCATION_SOUTH_WEST, note: '' };
  build({
    name: 'location_share_sealed',
    sender: 'bob',
    recipient: 'alice',
    messageType: MessageType.LOCATION_SHARE,
    priority: Priority.LOW,
    maxHops: 8,
    lifetimeMs: 24 * HOUR,
    sealedPlaintext: encodeLocationSharePlaintext(locPrivate),
    payloadFields: { kind: 'locationSharePrivate', ...locPrivate },
  });
  const dm = built.get('direct_message')!;
  build({
    name: 'delivery_ack',
    sender: 'bob',
    recipient: 'alice',
    messageType: MessageType.DELIVERY_ACK,
    priority: Priority.HIGH,
    maxHops: 8,
    createdAt: VECTOR_BASE_TIME + 5000,
    lifetimeMs: 72 * HOUR,
    payload: encodeAck([dm.idHex]),
    payloadFields: { kind: 'deliveryAck', ids: [dm.idHex] },
  });
  const readIds = [dm.idHex, toHex(det('ack/other-id', 16))];
  build({
    name: 'read_ack',
    sender: 'bob',
    recipient: 'alice',
    messageType: MessageType.READ_ACK,
    priority: Priority.HIGH,
    maxHops: 8,
    createdAt: VECTOR_BASE_TIME + 60_000,
    lifetimeMs: 72 * HOUR,
    payload: encodeAck(readIds),
    payloadFields: { kind: 'readAck', ids: readIds },
  });
  build({
    name: 'peer_announcement',
    sender: 'dave',
    recipient: null,
    messageType: MessageType.PEER_ANNOUNCEMENT,
    priority: Priority.LOW,
    maxHops: 4,
    lifetimeMs: 6 * HOUR,
    payload: id('dave').card,
    payloadFields: {
      kind: 'peerAnnouncement',
      card: toHex(id('dave').card),
      edPub: toHex(id('dave').edPub),
      xPub: toHex(id('dave').xPub),
      name: id('dave').name,
    },
  });
  const nonceA = det('handshake/nonce-a', 32);
  const nonceB = det('handshake/nonce-b', 32);
  const sessionTag = toHex(sessionTagOf(nonceA, nonceB));
  const syncReq = { sessionTag, more: true, ids: [dm.idHex, sos.idHex] };
  build({
    name: 'sync_request',
    sender: 'alice',
    recipient: 'bob',
    messageType: MessageType.SYNC_REQUEST,
    priority: Priority.HIGH,
    maxHops: 0,
    lifetimeMs: 120_000,
    payload: encodeSyncRequest(syncReq),
    payloadFields: { kind: 'syncRequest', ...syncReq },
  });
  const syncResp = { sessionTag, ids: [sos.idHex] };
  build({
    name: 'sync_response',
    sender: 'bob',
    recipient: 'alice',
    messageType: MessageType.SYNC_RESPONSE,
    priority: Priority.HIGH,
    maxHops: 0,
    lifetimeMs: 120_000,
    payload: encodeSyncResponse(syncResp),
    payloadFields: { kind: 'syncResponse', ...syncResp },
  });
  const syncEmpty = { sessionTag, ids: [] as string[] };
  build({
    name: 'sync_response_empty',
    sender: 'bob',
    recipient: 'alice',
    messageType: MessageType.SYNC_RESPONSE,
    priority: Priority.HIGH,
    maxHops: 0,
    lifetimeMs: 120_000,
    payload: encodeSyncResponse(syncEmpty),
    payloadFields: { kind: 'syncResponse', ...syncEmpty },
  });
  const safety = { status: 4, location: LOCATION, senderName: 'Bob', note: 'At the school shelter' };
  build({
    name: 'safety_status',
    sender: 'bob',
    recipient: null,
    messageType: MessageType.SAFETY_STATUS,
    priority: Priority.HIGH,
    maxHops: 16,
    lifetimeMs: 72 * HOUR,
    payload: encodeSafetyStatus(safety),
    payloadFields: { kind: 'safetyStatus', ...safety },
  });

  // ---- sealed -------------------------------------------------------------
  const sealed: Json[] = [];
  const sealCase = (name: string, recipientName: string, header: Uint8Array, plaintext: Uint8Array): void => {
    const recipient = id(recipientName);
    const ephPriv = det(`sealed/${name}/eph`, 32);
    const nonce = det(`sealed/${name}/nonce`, 24);
    const ephPub = x25519PublicKey(ephPriv);
    const shared = x25519Shared(ephPriv, recipient.xPub)!;
    const key = hkdfSha256(shared, concatBytes(ephPub, recipient.xPub), ascii('DMP-SEAL-v1'), 32);
    sealed.push({
      name,
      recipient: recipientName,
      recipientXSeed: toHex(recipient.xSeed),
      recipientXPub: toHex(recipient.xPub),
      ephPriv: toHex(ephPriv),
      ephPub: toHex(ephPub),
      nonce: toHex(nonce),
      header: toHex(header),
      plaintext: toHex(plaintext),
      sharedSecret: toHex(shared),
      key: toHex(key),
      payload: toHex(seal({ ephPriv, nonce, recipientXPub: recipient.xPub, header, plaintext })),
    });
  };
  sealCase('dm_short', 'bob', dm.body.subarray(0, 76), encodeDirectMessagePlaintext('ok'));
  sealCase('dm_bengali', 'carol', dm.body.subarray(0, 76), encodeDirectMessagePlaintext('আমি নিরাপদ আছি'));
  sealCase(
    'location',
    'alice',
    built.get('location_share_sealed')!.body.subarray(0, 76),
    encodeLocationSharePlaintext({ location: LOCATION, note: 'bridge' }),
  );

  // ---- frames -------------------------------------------------------------
  const frames: Json[] = [];
  const helloA = {
    version: 1,
    minVersion: 1,
    capabilities: 3,
    timeMs: VECTOR_BASE_TIME,
    nonce: nonceA,
    card: alice.card,
  };
  frames.push({
    name: 'hello',
    type: 'HELLO',
    fields: { ...helloA, nonce: toHex(nonceA), card: toHex(alice.card) },
    encoded: toHex(encodeFrame({ type: 'HELLO', ...helloA })),
  });
  const authA = signAuth(alice.edSeed, alice.edPub, bob.edPub, nonceA, nonceB);
  const authB = signAuth(bob.edSeed, bob.edPub, alice.edPub, nonceB, nonceA);
  frames.push({
    name: 'auth',
    type: 'AUTH',
    fields: { signature: toHex(authA) },
    encoded: toHex(encodeFrame({ type: 'AUTH', signature: authA })),
  });
  frames.push({
    name: 'envelope',
    type: 'ENVELOPE',
    fields: { hopCount: 3, ageSeconds: 125, envelope: toHex(sos.encoded) },
    encoded: toHex(frameOf(sos.encoded, 3, 125)),
  });
  frames.push({
    name: 'error_rate_limited',
    type: 'ERROR',
    fields: { code: 4 },
    encoded: toHex(encodeFrame({ type: 'ERROR', code: 4 })),
  });
  frames.push({ name: 'bye', type: 'BYE', fields: {}, encoded: toHex(encodeFrame({ type: 'BYE' })) });

  // ---- handshake ----------------------------------------------------------
  const handshake: Json[] = [
    {
      name: 'alice_bob',
      a: 'alice',
      b: 'bob',
      nonceA: toHex(nonceA),
      nonceB: toHex(nonceB),
      transcriptA: toHex(authTranscript(alice.edPub, bob.edPub, nonceA, nonceB)),
      transcriptB: toHex(authTranscript(bob.edPub, alice.edPub, nonceB, nonceA)),
      authA: toHex(authA),
      authB: toHex(authB),
      sessionTag,
    },
  ];
  {
    const nA = det('handshake/2/nonce-a', 32);
    const nB = det('handshake/2/nonce-b', 32);
    handshake.push({
      name: 'carol_dave',
      a: 'carol',
      b: 'dave',
      nonceA: toHex(nA),
      nonceB: toHex(nB),
      transcriptA: toHex(authTranscript(carol.edPub, id('dave').edPub, nA, nB)),
      transcriptB: toHex(authTranscript(id('dave').edPub, carol.edPub, nB, nA)),
      authA: toHex(signAuth(carol.edSeed, carol.edPub, id('dave').edPub, nA, nB)),
      authB: toHex(signAuth(id('dave').edSeed, id('dave').edPub, carol.edPub, nB, nA)),
      sessionTag: toHex(sessionTagOf(nA, nB)),
    });
  }

  // ---- invalid ------------------------------------------------------------
  const invalid: Json[] = [];
  const boundary: Json[] = [];
  interface Ctx {
    now?: number;
    hopCount?: number;
    ageSeconds?: number;
    recipient?: string;
    seenMessageIds?: string[];
    blockedSenderIds?: string[];
  }
  const push = (
    list: Json[],
    name: string,
    description: string,
    envelope: Uint8Array,
    expected: string,
    ctx: Ctx = {},
  ): void => {
    const hopCount = ctx.hopCount ?? 0;
    const ageSeconds = ctx.ageSeconds ?? 0;
    list.push({
      name,
      description,
      frame: toHex(frameOf(envelope, hopCount, ageSeconds)),
      envelope: toHex(envelope),
      hopCount,
      ageSeconds,
      now: ctx.now ?? VECTOR_BASE_TIME + 1000,
      recipient: ctx.recipient ?? null,
      seenMessageIds: ctx.seenMessageIds ?? [],
      blockedSenderIds: ctx.blockedSenderIds ?? [],
      expected,
    });
  };
  const bad = (name: string, description: string, envelope: Uint8Array, expected: string, ctx: Ctx = {}): void =>
    push(invalid, name, description, envelope, expected, ctx);

  /** A correctly signed envelope with arbitrary (possibly rule-breaking) fields. */
  const make = (name: string, over: Partial<EnvelopeFields> & { sender?: string; lifetimeMs?: number }): Envelope => {
    const sender = id(over.sender ?? 'alice');
    const createdAt = over.createdAt ?? VECTOR_BASE_TIME;
    const fields: EnvelopeFields = {
      version: over.version ?? 1,
      messageType: over.messageType ?? MessageType.PUBLIC_BROADCAST,
      priority: over.priority ?? Priority.NORMAL,
      maxHops: over.maxHops ?? 8,
      createdAt,
      expiresAt: over.expiresAt ?? createdAt + (over.lifetimeMs ?? HOUR),
      senderKey: over.senderKey ?? sender.edPub,
      recipientId: over.recipientId ?? BROADCAST_RECIPIENT,
      nonce: over.nonce ?? det(`invalid/${name}/nonce`, 8),
      payload: over.payload ?? encodePublicBroadcast({ senderName: 'Alice', text: 'test' }),
    };
    return signEnvelope(fields, sender.edSeed);
  };
  const flip = (bytes: Uint8Array, index: number): Uint8Array => {
    const out = bytes.slice();
    out[index < 0 ? out.length + index : index]! ^= 0x01;
    return out;
  };

  const good = built.get('public_broadcast')!;
  bad('bad_signature', 'Last signature byte flipped.', flip(good.encoded, -1), 'INVALID_SIGNATURE');
  bad(
    'modified_payload',
    'One payload byte changed after signing (length unchanged).',
    flip(good.encoded, 78 + 5),
    'INVALID_SIGNATURE',
  );
  bad(
    'modified_header',
    'maxHops changed from 16 to 15 after signing (header byte 3).',
    (() => {
      const b = good.encoded.slice();
      b[3] = 15;
      return b;
    })(),
    'INVALID_SIGNATURE',
  );
  bad(
    'wrong_signer',
    "senderKey is Alice's but the signature was made with Bob's key.",
    (() => {
      const f: EnvelopeFields = { ...make('wrong_signer', {}) };
      return signEnvelope(f, bob.edSeed).encoded;
    })(),
    'INVALID_SIGNATURE',
  );
  bad(
    'unsupported_version_2',
    'version = 2, correctly signed.',
    make('unsupported_version_2', { version: 2 }).encoded,
    'UNSUPPORTED_VERSION',
  );
  bad(
    'unsupported_version_0',
    'version = 0, correctly signed.',
    make('unsupported_version_0', { version: 0 }).encoded,
    'UNSUPPORTED_VERSION',
  );
  bad('unknown_type_13', 'messageType = 13.', make('unknown_type_13', { messageType: 13 }).encoded, 'UNSUPPORTED_TYPE');
  bad('unknown_type_0', 'messageType = 0.', make('unknown_type_0', { messageType: 0 }).encoded, 'UNSUPPORTED_TYPE');
  {
    const fields: EnvelopeFields = {
      ...make('oversized', {}),
      payload: det('invalid/oversized/payload', 4097),
    };
    bad(
      'oversized_payload',
      'payloadLength = 4097 with 4097 payload bytes present, correctly signed.',
      signEnvelope(fields, alice.edSeed).encoded,
      'OVERSIZED',
    );
    const declared = good.encoded.slice();
    declared[76] = 0xff;
    declared[77] = 0xff;
    bad(
      'oversized_declared_length',
      'payloadLength field says 65535 but the envelope is short; the length field is checked first.',
      declared,
      'OVERSIZED',
    );
  }
  bad('truncated', 'Last 10 bytes missing.', good.encoded.subarray(0, good.encoded.length - 10), 'MALFORMED');
  bad('too_short', 'Only 100 bytes: shorter than header + signature.', good.encoded.subarray(0, 100), 'MALFORMED');
  bad(
    'trailing_bytes',
    'Two extra bytes after the signature.',
    concatBytes(good.encoded, Uint8Array.of(0, 0)),
    'MALFORMED',
  );
  bad(
    'recipient_missing_on_direct_message',
    'DIRECT_MESSAGE with all-zero recipientId.',
    make('recipient_missing', { messageType: MessageType.DIRECT_MESSAGE, payload: det('x', 80) }).encoded,
    'INVALID_RECIPIENT',
  );
  bad(
    'recipient_set_on_sos_alert',
    'SOS_ALERT addressed to a device.',
    make('recipient_set_sos', {
      messageType: MessageType.SOS_ALERT,
      priority: Priority.EMERGENCY,
      recipientId: bob.deviceId,
      payload: encodeSosAlert(sosNoLoc),
    }).encoded,
    'INVALID_RECIPIENT',
  );
  bad(
    'recipient_missing_on_delivery_ack',
    'DELIVERY_ACK with all-zero recipientId.',
    make('recipient_missing_ack', { messageType: MessageType.DELIVERY_ACK, payload: encodeAck([dm.idHex]) }).encoded,
    'INVALID_RECIPIENT',
  );
  bad(
    'priority_too_high_broadcast',
    'PUBLIC_BROADCAST with priority HIGH (max NORMAL).',
    make('priority_broadcast', { priority: Priority.HIGH }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'priority_emergency_on_direct_message',
    'DIRECT_MESSAGE with priority EMERGENCY; only SOS types may use it.',
    make('priority_dm', {
      messageType: MessageType.DIRECT_MESSAGE,
      priority: Priority.EMERGENCY,
      recipientId: bob.deviceId,
      payload: det('x', 80),
    }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'priority_out_of_range',
    'SOS_ALERT with priority byte 4.',
    make('priority_4', { messageType: MessageType.SOS_ALERT, priority: 4, payload: encodeSosAlert(sosNoLoc) }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'lifetime_too_long',
    'PUBLIC_BROADCAST with lifetime 12 h + 1 ms.',
    make('lifetime_long', { lifetimeMs: TYPE_RULES[2]!.maxLifetimeMs + 1 }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'lifetime_zero',
    'expiresAt equals createdAt.',
    make('lifetime_zero', { lifetimeMs: 0 }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'lifetime_negative',
    'expiresAt before createdAt.',
    make('lifetime_negative', { lifetimeMs: -1000 }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'max_hops_too_high',
    'PUBLIC_BROADCAST with maxHops 17.',
    make('max_hops_17', { maxHops: 17 }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'max_hops_too_high_peer_announcement',
    'PEER_ANNOUNCEMENT with maxHops 5 (max 4).',
    make('max_hops_pa', {
      messageType: MessageType.PEER_ANNOUNCEMENT,
      priority: Priority.LOW,
      maxHops: 5,
      payload: alice.card,
    }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'max_hops_nonzero_sync_request',
    'SYNC_REQUEST with maxHops 1 (link-scoped, max 0).',
    make('max_hops_sync', {
      messageType: MessageType.SYNC_REQUEST,
      priority: Priority.HIGH,
      maxHops: 1,
      lifetimeMs: 120_000,
      recipientId: bob.deviceId,
      payload: encodeSyncRequest(syncReq),
    }).encoded,
    'INVALID_FIELD',
  );
  bad('hop_limit_exceeded', 'hopCount 17 on an envelope with maxHops 16.', good.encoded, 'HOP_LIMIT', {
    hopCount: 17,
  });
  bad(
    'hop_limit_exceeded_small',
    'hopCount 3 on an envelope with maxHops 2.',
    make('hop_small', { maxHops: 2 }).encoded,
    'HOP_LIMIT',
    { hopCount: 3 },
  );
  bad(
    'hop_count_on_link_scoped',
    'SYNC_RESPONSE (maxHops 0) received with hopCount 1.',
    built.get('sync_response')!.encoded,
    'HOP_LIMIT',
    { hopCount: 1 },
  );
  bad(
    'expired_by_age',
    'ageSeconds·1000 equals the lifetime (1 h): expired by relative age even though the clock is before expiresAt.',
    make('expired_age', {}).encoded,
    'EXPIRED',
    { ageSeconds: 3600 },
  );
  bad('expired_by_age_large', 'ageSeconds = 4294967295.', make('expired_age_large', {}).encoded, 'EXPIRED', {
    ageSeconds: 0xffffffff,
  });
  bad(
    'expired_by_absolute_time',
    'ageSeconds 0 but now is 1 ms past expiresAt + 12 h.',
    make('expired_abs', {}).encoded,
    'EXPIRED',
    { now: VECTOR_BASE_TIME + HOUR + 12 * HOUR + 1 },
  );
  bad(
    'from_future',
    'createdAt is 12 h + 1 ms ahead of the receiver clock.',
    make('from_future', { createdAt: VECTOR_BASE_TIME + 12 * HOUR + 1 }).encoded,
    'FROM_FUTURE',
    { now: VECTOR_BASE_TIME },
  );
  bad('duplicate', 'messageId already in the inventory.', good.encoded, 'DUPLICATE', {
    seenMessageIds: [good.idHex],
  });
  bad(
    'duplicate_before_signature',
    'Known messageId with a corrupted signature: check 8 precedes check 11.',
    flip(good.encoded, -1),
    'DUPLICATE',
    { seenMessageIds: [good.idHex] },
  );
  bad('blocked_author', 'Author deviceId is blocked locally.', good.encoded, 'BLOCKED', {
    blockedSenderIds: [bob.deviceIdHex],
  });
  bad(
    'version_before_signature',
    'version = 2 and a corrupted signature: check 2 precedes check 11.',
    flip(make('version_before_signature', { version: 2 }).encoded, -1),
    'UNSUPPORTED_VERSION',
  );
  bad(
    'field_before_recipient',
    'DIRECT_MESSAGE with EMERGENCY priority and no recipient: check 4 precedes check 5.',
    make('field_before_recipient', {
      messageType: MessageType.DIRECT_MESSAGE,
      priority: Priority.EMERGENCY,
      payload: det('x', 80),
    }).encoded,
    'INVALID_FIELD',
  );
  bad(
    'peer_announcement_card_key_mismatch',
    "PEER_ANNOUNCEMENT signed by Alice carrying Bob's (valid) card.",
    make('pa_mismatch', {
      messageType: MessageType.PEER_ANNOUNCEMENT,
      priority: Priority.LOW,
      maxHops: 4,
      payload: bob.card,
    }).encoded,
    'MALFORMED',
  );
  bad(
    'peer_announcement_card_bad_signature',
    'PEER_ANNOUNCEMENT whose card signature is corrupted (envelope signature valid).',
    make('pa_badsig', {
      messageType: MessageType.PEER_ANNOUNCEMENT,
      priority: Priority.LOW,
      maxHops: 4,
      payload: flip(alice.card, -1),
    }).encoded,
    'MALFORMED',
  );
  bad(
    'peer_announcement_card_name_changed',
    'Card re-encoded with a different name but the original signature.',
    make('pa_name', {
      messageType: MessageType.PEER_ANNOUNCEMENT,
      priority: Priority.LOW,
      maxHops: 4,
      payload: (() => {
        const c = alice.card.slice();
        c[67] = 0x42; // first name byte
        return c;
      })(),
    }).encoded,
    'MALFORMED',
  );
  const payloadCase = (name: string, description: string, messageType: number, payload: Uint8Array): void => {
    const rule = TYPE_RULES[messageType]!;
    bad(
      name,
      description + ' Envelope correctly signed.',
      make(name, {
        messageType,
        priority: Math.min(rule.maxPriority, Priority.NORMAL),
        recipientId: rule.recipient === 'required' ? bob.deviceId : BROADCAST_RECIPIENT,
        maxHops: Math.min(rule.maxHops, 8),
        lifetimeMs: Math.min(rule.maxLifetimeMs, HOUR),
        payload,
      }).encoded,
      'MALFORMED',
    );
  };
  payloadCase(
    'payload_trailing_bytes',
    'SOS_ALERT payload followed by one extra byte.',
    MessageType.SOS_ALERT,
    concatBytes(encodeSosAlert(sosNoLoc), Uint8Array.of(0)),
  );
  payloadCase(
    'payload_truncated',
    'SOS_ALERT payload cut inside the description string.',
    MessageType.SOS_ALERT,
    encodeSosAlert(sosAlertFields).subarray(0, 40),
  );
  payloadCase(
    'payload_invalid_utf8',
    'PUBLIC_BROADCAST whose text is the bytes c3 28.',
    MessageType.PUBLIC_BROADCAST,
    concatBytes(Uint8Array.of(0, 0, 0, 2, 0xc3, 0x28)),
  );
  payloadCase(
    'payload_empty_text',
    'PUBLIC_BROADCAST with empty text (1..1000 required).',
    MessageType.PUBLIC_BROADCAST,
    Uint8Array.of(0, 0, 0, 0),
  );
  payloadCase(
    'payload_reserved_flag_bits',
    'SOS_ALERT with flags = 0x02.',
    MessageType.SOS_ALERT,
    concatBytes(Uint8Array.of(9, 0, 1, 0x02), Uint8Array.of(0, 0, 0, 0)),
  );
  payloadCase(
    'payload_unknown_sos_category',
    'SOS_ALERT with category 10.',
    MessageType.SOS_ALERT,
    Uint8Array.of(10, 0, 1, 0, 0, 0, 0, 0),
  );
  payloadCase(
    'payload_latitude_out_of_range',
    'Public LOCATION_SHARE with latE7 = 900000001.',
    MessageType.LOCATION_SHARE,
    (() => {
      const p = encodeLocationSharePublic(locPublic).slice();
      const v = 900_000_001;
      const at = 2 + utf8('Alice').length;
      p[at] = v >>> 24;
      p[at + 1] = (v >>> 16) & 0xff;
      p[at + 2] = (v >>> 8) & 0xff;
      p[at + 3] = v & 0xff;
      return p;
    })(),
  );
  payloadCase(
    'payload_sos_update_local_status',
    'SOS_UPDATE carrying status 5 (CANCELLED), which is a local-only state.',
    MessageType.SOS_UPDATE,
    (() => {
      const p = encodeSosUpdate(sosUpdate).slice();
      p[16] = 5;
      return p;
    })(),
  );
  payloadCase('payload_ack_count_zero', 'DELIVERY_ACK with count 0.', MessageType.DELIVERY_ACK, Uint8Array.of(0));
  payloadCase(
    'payload_ack_count_mismatch',
    'DELIVERY_ACK with count 2 but one id.',
    MessageType.DELIVERY_ACK,
    concatBytes(Uint8Array.of(2), dm.messageId),
  );
  payloadCase(
    'payload_sealed_too_short',
    'DIRECT_MESSAGE payload of 71 bytes: cannot hold ephPub, nonce and tag.',
    MessageType.DIRECT_MESSAGE,
    det('invalid/sealed-short', 71),
  );
  {
    // Sealed payload tampering is only detectable by the recipient.
    const base = built.get('direct_message')!;
    const tampered: EnvelopeFields = { ...base, payload: flip(base.payload, 60) };
    bad(
      'sealed_ciphertext_modified',
      'DIRECT_MESSAGE to Bob with one ciphertext byte changed and the envelope re-signed by Alice; validated by Bob.',
      signEnvelope(tampered, alice.edSeed).encoded,
      'MALFORMED',
      { recipient: 'bob' },
    );
    const moved: EnvelopeFields = { ...base, nonce: det('invalid/sealed-moved/nonce', 8) };
    bad(
      'sealed_payload_copied_to_other_envelope',
      'Sealed payload copied into an envelope with a different nonce (different header = different AAD), re-signed; validated by Bob.',
      signEnvelope(moved, alice.edSeed).encoded,
      'MALFORMED',
      { recipient: 'bob' },
    );
    const lowOrder: EnvelopeFields = {
      ...base,
      payload: concatBytes(new Uint8Array(32), base.payload.subarray(32)),
    };
    bad(
      'sealed_all_zero_ephemeral_key',
      'ephPub is all-zero, so the X25519 shared secret is all-zero and must be rejected; validated by Bob.',
      signEnvelope(lowOrder, alice.edSeed).encoded,
      'MALFORMED',
      { recipient: 'bob' },
    );
  }

  // ---- boundary (must be accepted) ---------------------------------------
  const ok = (name: string, description: string, envelope: Uint8Array, ctx: Ctx = {}): void =>
    push(boundary, name, description, envelope, 'ACCEPTED', ctx);
  ok('hop_count_equals_max_hops', 'hopCount 16 with maxHops 16.', good.encoded, { hopCount: 16 });
  ok('age_just_below_lifetime', 'ageSeconds 3599 with a 1 h lifetime.', make('expired_age', {}).encoded, {
    ageSeconds: 3599,
  });
  ok(
    'receiver_clock_12h_ahead',
    'now equals expiresAt + 12 h exactly (not greater).',
    make('expired_abs', {}).encoded,
    { now: VECTOR_BASE_TIME + HOUR + 12 * HOUR },
  );
  ok(
    'created_12h_ahead',
    'createdAt equals now + 12 h exactly (not greater).',
    make('created_ahead', { createdAt: VECTOR_BASE_TIME + 12 * HOUR }).encoded,
    { now: VECTOR_BASE_TIME },
  );
  ok(
    'max_payload',
    'payloadLength 4096 for a sealed DIRECT_MESSAGE as seen by a relay.',
    make('max_payload', {
      messageType: MessageType.DIRECT_MESSAGE,
      recipientId: bob.deviceId,
      payload: det('boundary/max-payload', 4096),
    }).encoded,
  );
  ok('sealed_opened_by_recipient', 'The direct_message envelope validated by Bob, who can open it.', dm.encoded, {
    recipient: 'bob',
  });
  ok(
    'sealed_seen_by_relay',
    'The direct_message envelope validated by Carol, who relays it without opening.',
    dm.encoded,
    { recipient: 'carol' },
  );

  // ---- invalid frames and cards ------------------------------------------
  const helloEncoded = encodeFrame({ type: 'HELLO', ...helloA });
  const invalidFrames: Json[] = [
    { name: 'empty', description: 'Zero-length frame.', encoded: '', expected: 'MALFORMED' },
    { name: 'unknown_frame_type', description: 'frameType 6.', encoded: '06', expected: 'MALFORMED' },
    { name: 'unknown_frame_type_0', description: 'frameType 0.', encoded: '00', expected: 'MALFORMED' },
    {
      name: 'hello_truncated',
      description: 'HELLO cut inside the card.',
      encoded: toHex(helloEncoded.subarray(0, helloEncoded.length - 5)),
      expected: 'MALFORMED',
    },
    {
      name: 'hello_trailing_byte',
      description: 'HELLO followed by one extra byte.',
      encoded: toHex(concatBytes(helloEncoded, Uint8Array.of(0))),
      expected: 'MALFORMED',
    },
    {
      name: 'auth_short',
      description: 'AUTH with a 63-byte signature.',
      encoded: toHex(concatBytes(Uint8Array.of(2), authA.subarray(0, 63))),
      expected: 'MALFORMED',
    },
    { name: 'error_no_code', description: 'ERROR without a code byte.', encoded: '04', expected: 'MALFORMED' },
    { name: 'bye_with_body', description: 'BYE with a body byte.', encoded: '0500', expected: 'MALFORMED' },
    {
      name: 'envelope_frame_too_short',
      description: 'ENVELOPE frame whose envelope is shorter than header + signature.',
      encoded: toHex(frameOf(good.encoded.subarray(0, 100))),
      expected: 'MALFORMED',
    },
    {
      name: 'frame_too_large',
      description: 'A 4401-byte frame.',
      encoded: toHex(concatBytes(Uint8Array.of(3), new Uint8Array(4400))),
      expected: 'MALFORMED',
    },
  ];
  const invalidCards: Json[] = [
    { name: 'signature_flipped', description: 'Last signature byte flipped.', card: toHex(flip(alice.card, -1)) },
    {
      name: 'x_key_swapped',
      description: "Alice's card with Bob's xPub substituted (signature no longer matches).",
      card: toHex(concatBytes(alice.card.subarray(0, 33), bob.xPub, alice.card.subarray(65))),
    },
    {
      name: 'unsupported_version',
      description: 'Card version byte 2.',
      card: toHex(concatBytes(Uint8Array.of(2), alice.card.subarray(1))),
    },
    {
      name: 'truncated',
      description: 'Last byte missing.',
      card: toHex(alice.card.subarray(0, alice.card.length - 1)),
    },
    {
      name: 'empty_name',
      description: 'Correctly signed card with a zero-length name (1..64 bytes required).',
      card: (() => {
        // encodeCard refuses an empty name, so the card is assembled by hand.
        const signed = concatBytes(
          ascii('DMP-CARD-v1'),
          Uint8Array.of(1),
          alice.edPub,
          alice.xPub,
          Uint8Array.of(0, 0),
        );
        const sig = ed25519Sign(alice.edSeed, signed);
        return toHex(concatBytes(Uint8Array.of(1), alice.edPub, alice.xPub, Uint8Array.of(0, 0), sig));
      })(),
    },
  ];

  return {
    version: 1,
    protocol: 'DMP v1',
    description:
      'Shared conformance vectors for the DisasterMesh Protocol v1. Generated by simulator/scripts/generate-vectors.ts; do not edit by hand. All byte strings are lowercase hex, timestamps are integer milliseconds since the Unix epoch. Keys are public test keys and MUST NOT be used elsewhere.',
    baseTime: VECTOR_BASE_TIME,
    identities,
    envelopes,
    sealed,
    frames,
    handshake,
    invalid,
    boundary,
    invalidFrames,
    invalidCards,
  };
}
