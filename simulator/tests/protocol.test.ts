import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import Ajv2020 from 'ajv/dist/2020';
import { describe, expect, it } from 'vitest';
import { buildSchema } from '../scripts/schema-builder';
import { buildVectors } from '../scripts/vector-builder';
import {
  ByteReader,
  ByteWriter,
  DecodeError,
  MessageType,
  assembleEnvelope,
  cardToQr,
  createIdentity,
  decodeCard,
  decodeDirectMessagePlaintext,
  decodeFrame,
  decodeLocationSharePlaintext,
  decodePayload,
  deviceIdOf,
  ed25519Sign,
  ed25519Verify,
  encodeFrame,
  envelopeSignedBytes,
  fingerprintOf,
  formatFingerprint,
  fromBase64Url,
  fromHex,
  negotiateVersion,
  open,
  parseEnvelope,
  qrToCard,
  seal,
  sessionTagOf,
  signAuth,
  toBase64Url,
  toHex,
  validateEnvelopeFrame,
  verifyAuth,
  verifyEnvelopeSignature,
  type Frame,
} from '../src/protocol';

/* eslint-disable @typescript-eslint/no-explicit-any */
const root = resolve(import.meta.dirname, '../../protocol');
const fileText = readFileSync(resolve(root, 'test-vectors/dmp-v1-vectors.json'), 'utf8');
const vectors = JSON.parse(fileText) as any;
const named = (list: any[], key = 'name'): Array<[string, any]> => list.map((x) => [x[key] as string, x]);
const identity = (id: string): any => vectors.identities.find((i: any) => i.id === id);

describe('vector file', () => {
  it('is reproduced exactly by the generator', () => {
    expect(JSON.stringify(buildVectors(), null, 2) + '\n').toBe(fileText);
  });

  it('matches the published JSON Schema, and the schema file matches its builder', () => {
    const schemaText = readFileSync(resolve(root, 'schemas/test-vectors.schema.json'), 'utf8');
    expect(JSON.stringify(buildSchema(), null, 2) + '\n').toBe(schemaText);
    const ajv = new Ajv2020({ allErrors: true, strict: false });
    const validate = ajv.compile(JSON.parse(schemaText));
    const ok = validate(vectors);
    expect(validate.errors ?? []).toEqual([]);
    expect(ok).toBe(true);
  });

  it('covers every message type and every rejection reason that needs no node state', () => {
    const types = new Set(vectors.envelopes.map((e: any) => e.fields.messageType));
    expect([...types].sort((a: any, b: any) => a - b)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
    const reasons = new Set(vectors.invalid.map((e: any) => e.expected));
    for (const r of [
      'MALFORMED',
      'OVERSIZED',
      'UNSUPPORTED_VERSION',
      'UNSUPPORTED_TYPE',
      'INVALID_FIELD',
      'INVALID_RECIPIENT',
      'HOP_LIMIT',
      'EXPIRED',
      'FROM_FUTURE',
      'DUPLICATE',
      'BLOCKED',
      'INVALID_SIGNATURE',
    ]) {
      expect(reasons.has(r), r).toBe(true);
    }
  });
});

describe('identities', () => {
  it.each(named(vectors.identities, 'id'))('%s derives from its seeds', (_id, v: any) => {
    const idn = createIdentity(fromHex(v.edSeed), fromHex(v.xSeed), v.name);
    expect(toHex(idn.edPub)).toBe(v.edPub);
    expect(toHex(idn.xPub)).toBe(v.xPub);
    expect(idn.deviceIdHex).toBe(v.deviceId);
    expect(toHex(deviceIdOf(fromHex(v.edPub)))).toBe(v.deviceId);
    expect(toHex(fingerprintOf(fromHex(v.edPub), fromHex(v.xPub)))).toBe(v.fingerprint);
    expect(formatFingerprint(idn.fingerprint)).toBe(v.fingerprintDisplay);
    expect(v.fingerprintDisplay.split(' ')).toHaveLength(16);
    expect(toHex(idn.card)).toBe(v.card);
    expect(cardToQr(idn.card)).toBe(v.qr);
    expect(toHex(qrToCard(v.qr))).toBe(v.card);
    const card = decodeCard(fromHex(v.card));
    expect(card.name).toBe(v.name);
    expect(toHex(card.xPub)).toBe(v.xPub);
  });

  it.each(named(vectors.invalidCards))('rejects invalid card: %s', (_n, c: any) => {
    expect(() => decodeCard(fromHex(c.card))).toThrow(DecodeError);
  });
});

describe('envelopes', () => {
  it.each(named(vectors.envelopes))('%s', (_name, v: any) => {
    const f = v.fields;
    const fields = {
      version: f.version,
      messageType: f.messageType,
      priority: f.priority,
      maxHops: f.maxHops,
      createdAt: f.createdAt,
      expiresAt: f.expiresAt,
      senderKey: fromHex(f.senderKey),
      recipientId: fromHex(f.recipientId),
      nonce: fromHex(f.nonce),
      payload: fromHex(f.payload),
    };
    const sender = identity(v.sender);
    expect(f.senderKey).toBe(sender.edPub);
    expect(f.recipientId).toBe(v.recipient ? identity(v.recipient).deviceId : '00'.repeat(16));

    // encode: fields → body → signature → id
    const signature = ed25519Sign(fromHex(sender.edSeed), envelopeSignedBytes(fromHex(v.body)));
    const env = assembleEnvelope(fields, signature);
    expect(toHex(env.body)).toBe(v.body);
    expect(toHex(env.body.subarray(0, 76))).toBe(v.header);
    expect(toHex(signature)).toBe(v.signature);
    expect(env.idHex).toBe(v.messageId);
    expect(toHex(env.encoded)).toBe(v.encoded);

    // decode: bytes → fields
    const parsed = parseEnvelope(fromHex(v.encoded));
    expect(parsed.ok).toBe(true);
    if (!parsed.ok) return;
    expect(parsed.envelope.idHex).toBe(v.messageId);
    expect(parsed.envelope.createdAt).toBe(f.createdAt);
    expect(parsed.envelope.expiresAt).toBe(f.expiresAt);
    expect(verifyEnvelopeSignature(parsed.envelope)).toBe(true);

    // sealed payload reproduces, and opens
    if (v.sealed) {
      const recipient = identity(v.recipient);
      const payload = seal({
        ephPriv: fromHex(v.sealed.ephPriv),
        nonce: fromHex(v.sealed.nonce),
        recipientXPub: fromHex(recipient.xPub),
        header: fromHex(v.header),
        plaintext: fromHex(v.sealed.plaintext),
      });
      expect(toHex(payload)).toBe(f.payload);
      const plaintext = open(fields.payload, fromHex(recipient.xSeed), fromHex(recipient.xPub), fromHex(v.header));
      expect(plaintext && toHex(plaintext)).toBe(v.sealed.plaintext);
      const decoded =
        f.messageType === MessageType.DIRECT_MESSAGE
          ? decodeDirectMessagePlaintext(plaintext!)
          : decodeLocationSharePlaintext(plaintext!);
      expect(decoded).toEqual(v.payloadFields);
    } else {
      const decoded = decodePayload(f.messageType, fields.payload, {
        broadcast: v.recipient === null,
        senderKey: fields.senderKey,
      });
      expect(decoded).toEqual(v.payloadFields);
    }

    // the whole pipeline accepts it
    const result = validateEnvelopeFrame(fromHex(v.frame), { now: v.now });
    expect(result.ok).toBe(true);
  });
});

describe('sealed payloads', () => {
  it.each(named(vectors.sealed))('%s', (_n, v: any) => {
    const payload = seal({
      ephPriv: fromHex(v.ephPriv),
      nonce: fromHex(v.nonce),
      recipientXPub: fromHex(v.recipientXPub),
      header: fromHex(v.header),
      plaintext: fromHex(v.plaintext),
    });
    expect(toHex(payload)).toBe(v.payload);
    expect(v.payload.startsWith(v.ephPub + v.nonce)).toBe(true);
    const plain = open(fromHex(v.payload), fromHex(v.recipientXSeed), fromHex(v.recipientXPub), fromHex(v.header));
    expect(plain && toHex(plain)).toBe(v.plaintext);
    // wrong header (AAD) and wrong recipient both fail
    const otherHeader = fromHex(v.header);
    otherHeader[70]! ^= 1;
    expect(open(fromHex(v.payload), fromHex(v.recipientXSeed), fromHex(v.recipientXPub), otherHeader)).toBeNull();
    const other = identity(v.recipient === 'alice' ? 'bob' : 'alice');
    expect(open(fromHex(v.payload), fromHex(other.xSeed), fromHex(other.xPub), fromHex(v.header))).toBeNull();
  });
});

describe('frames', () => {
  it.each(named(vectors.frames))('%s encodes and decodes', (_n, v: any) => {
    const f = v.fields;
    let frame: Frame;
    switch (v.type) {
      case 'HELLO':
        frame = { type: 'HELLO', ...f, nonce: fromHex(f.nonce), card: fromHex(f.card) };
        break;
      case 'AUTH':
        frame = { type: 'AUTH', signature: fromHex(f.signature) };
        break;
      case 'ENVELOPE':
        frame = { type: 'ENVELOPE', hopCount: f.hopCount, ageSeconds: f.ageSeconds, envelope: fromHex(f.envelope) };
        break;
      case 'ERROR':
        frame = { type: 'ERROR', code: f.code };
        break;
      default:
        frame = { type: 'BYE' };
    }
    expect(toHex(encodeFrame(frame))).toBe(v.encoded);
    expect(toHex(encodeFrame(decodeFrame(fromHex(v.encoded))))).toBe(v.encoded);
    expect(decodeFrame(fromHex(v.encoded)).type).toBe(v.type);
  });

  it.each(named(vectors.invalidFrames))('rejects malformed frame: %s', (_n, v: any) => {
    expect(() => decodeFrame(fromHex(v.encoded))).toThrow(DecodeError);
  });
});

describe('handshake', () => {
  it.each(named(vectors.handshake))('%s', (_n, v: any) => {
    const a = identity(v.a);
    const b = identity(v.b);
    const [aPub, bPub, nA, nB] = [fromHex(a.edPub), fromHex(b.edPub), fromHex(v.nonceA), fromHex(v.nonceB)];
    expect(toHex(signAuth(fromHex(a.edSeed), aPub, bPub, nA, nB))).toBe(v.authA);
    expect(toHex(signAuth(fromHex(b.edSeed), bPub, aPub, nB, nA))).toBe(v.authB);
    expect(ed25519Verify(fromHex(v.authA), fromHex(v.transcriptA), aPub)).toBe(true);
    expect(ed25519Verify(fromHex(v.authB), fromHex(v.transcriptB), bPub)).toBe(true);
    // B verifies A's AUTH and vice versa
    expect(verifyAuth(fromHex(v.authA), aPub, bPub, nA, nB)).toBe(true);
    expect(verifyAuth(fromHex(v.authB), bPub, aPub, nB, nA)).toBe(true);
    // a reflected or replayed signature does not verify
    expect(verifyAuth(fromHex(v.authA), bPub, aPub, nB, nA)).toBe(false);
    expect(verifyAuth(fromHex(v.authA), aPub, bPub, nA, nA)).toBe(false);
    expect(toHex(sessionTagOf(nA, nB))).toBe(v.sessionTag);
    expect(toHex(sessionTagOf(nB, nA))).toBe(v.sessionTag);
  });

  it('negotiates the lowest common version and refuses below minVersion', () => {
    expect(negotiateVersion({ version: 1, minVersion: 1 }, { version: 1, minVersion: 1 })).toBe(1);
    expect(negotiateVersion({ version: 3, minVersion: 1 }, { version: 2, minVersion: 1 })).toBe(2);
    expect(negotiateVersion({ version: 3, minVersion: 2 }, { version: 1, minVersion: 1 })).toBeNull();
  });
});

function runCase(v: any) {
  const who = v.recipient ? identity(v.recipient) : null;
  const seen = new Set<string>(v.seenMessageIds);
  const blocked = new Set<string>(v.blockedSenderIds);
  return validateEnvelopeFrame(fromHex(v.frame), {
    now: v.now,
    hasSeen: (id) => seen.has(id),
    isBlocked: (id) => blocked.has(id),
    recipient: who ? { deviceIdHex: who.deviceId, xSeed: fromHex(who.xSeed), xPub: fromHex(who.xPub) } : undefined,
  });
}

describe('validation (spec §8)', () => {
  it.each((vectors.invalid as any[]).map((c): [string, string, object] => [c.name, c.expected, c]))(
    '%s → %s',
    (_n, expected, v) => {
      const result = runCase(v);
      expect(result.ok).toBe(false);
      if (!result.ok) expect(result.reason).toBe(expected);
    },
  );

  it.each(named(vectors.boundary))('accepts boundary case: %s', (_n, v: any) => {
    expect(runCase(v).ok).toBe(true);
  });

  it('opens a sealed message only for its recipient', () => {
    const dm = vectors.boundary.find((c: any) => c.name === 'sealed_opened_by_recipient');
    const asBob = runCase(dm);
    expect(asBob.ok && asBob.payload.kind).toBe('directMessage');
    const asCarol = runCase({ ...dm, recipient: 'carol' });
    expect(asCarol.ok && asCarol.payload.kind).toBe('sealed');
  });

  it('reports RATE_LIMITED from the injected limiter, after BLOCKED and before the signature', () => {
    const v = vectors.invalid.find((c: any) => c.name === 'bad_signature');
    const result = validateEnvelopeFrame(fromHex(v.frame), { now: v.now, withinRateLimits: () => false });
    expect(!result.ok && result.reason).toBe('RATE_LIMITED');
  });
});

describe('byte codecs', () => {
  it('round-trips integers and strings', () => {
    const bytes = new ByteWriter()
      .u8(255)
      .u16(65535)
      .u32(0xdeadbeef)
      .i32(-123456789)
      .u64(Number.MAX_SAFE_INTEGER)
      .str('নমস্কার')
      .finish();
    const r = new ByteReader(bytes);
    expect(r.u8()).toBe(255);
    expect(r.u16()).toBe(65535);
    expect(r.u32()).toBe(0xdeadbeef);
    expect(r.i32()).toBe(-123456789);
    expect(r.u64()).toBe(Number.MAX_SAFE_INTEGER);
    expect(r.str()).toBe('নমস্কার');
    expect(() => r.expectEnd()).not.toThrow();
    expect(() => r.u8()).toThrow(DecodeError);
  });

  it('refuses u64 values above 2^53-1', () => {
    expect(() => new ByteReader(fromHex('0020000000000000')).u64()).toThrow(DecodeError);
  });

  it('round-trips base64url for every length mod 3', () => {
    for (let n = 0; n < 40; n++) {
      const data = Uint8Array.from({ length: n }, (_, i) => (i * 37 + n) & 0xff);
      const text = toBase64Url(data);
      expect(text).not.toMatch(/[=+/]/);
      expect(toHex(fromBase64Url(text))).toBe(toHex(data));
    }
    expect(() => fromBase64Url('a')).toThrow(DecodeError);
    expect(() => fromBase64Url('ab=')).toThrow(DecodeError);
  });

  it('rejects uppercase or odd-length hex', () => {
    expect(() => fromHex('AB')).toThrow(DecodeError);
    expect(() => fromHex('abc')).toThrow(DecodeError);
  });
});
