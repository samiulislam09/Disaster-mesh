/**
 * JSON Schema (draft 2020-12) for protocol/test-vectors/dmp-v1-vectors.json.
 * Kept as code so the field documentation lives next to the generator;
 * `npm run vectors` writes it to protocol/schemas/test-vectors.schema.json.
 */
type Schema = Record<string, unknown>;

const hex = (description: string, bytes?: number): Schema => ({
  type: 'string',
  pattern: bytes === undefined ? '^([0-9a-f]{2})*$' : `^[0-9a-f]{${bytes * 2}}$`,
  description: description + (bytes === undefined ? ' Lowercase hex.' : ` ${bytes} bytes, lowercase hex.`),
});
const int = (description: string, extra: Schema = {}): Schema => ({
  type: 'integer',
  minimum: 0,
  description,
  ...extra,
});
const str = (description: string): Schema => ({ type: 'string', description });
const obj = (description: string, properties: Record<string, Schema>, optional: string[] = []): Schema => ({
  type: 'object',
  description,
  additionalProperties: false,
  required: Object.keys(properties).filter((k) => !optional.includes(k)),
  properties,
});
const list = (description: string, items: Schema, minItems = 1): Schema => ({
  type: 'array',
  description,
  minItems,
  items,
});

const identityRef = (description: string): Schema => ({
  type: 'string',
  enum: ['alice', 'bob', 'carol', 'dave'],
  description: description + ' Refers to identities[].id.',
});

const REASONS = [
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
  'RATE_LIMITED',
  'INVALID_SIGNATURE',
];

const validationCase = (expected: Schema): Schema =>
  obj('One run of the spec §8 validation pipeline on a complete ENVELOPE frame.', {
    name: str('Unique case name.'),
    description: str('What is wrong (or deliberately borderline) in this case.'),
    frame: hex('The complete ENVELOPE link frame to validate: 0x03 ‖ hopCount(u8) ‖ ageSeconds(u32) ‖ envelope.'),
    envelope: hex('The envelope bytes inside `frame` (possibly malformed), for convenience.'),
    hopCount: int('hopCount carried in `frame` (repeated for convenience).', { maximum: 255 }),
    ageSeconds: int('ageSeconds carried in `frame` (repeated for convenience).'),
    now: int("Receiver's clock in ms since the Unix epoch."),
    recipient: {
      description:
        'Identity that performs the validation, or null. When set and the envelope is a sealed message addressed to that identity, check 12 includes opening the sealed payload with its xSeed.',
      oneOf: [{ type: 'null' }, identityRef('Validating identity.')],
    },
    seenMessageIds: list('messageIds already present in the receiver inventory (check 8).', hex('A messageId.', 16), 0),
    blockedSenderIds: list('Author deviceIds blocked by the receiver (check 9).', hex('A deviceId.', 16), 0),
    expected,
  });

const location: Schema = obj('Location block (spec §4.1).', {
  latE7: { type: 'integer', description: 'Latitude in degrees × 10^7 (i32).' },
  lonE7: { type: 'integer', description: 'Longitude in degrees × 10^7 (i32).' },
  accuracyDm: int('Horizontal accuracy in decimetres; 4294967295 = unknown.'),
  capturedAt: int('Capture time, ms since the Unix epoch.'),
  source: int('1 device GNSS, 2 entered manually.'),
});

export function buildSchema(): Schema {
  return {
    $schema: 'https://json-schema.org/draft/2020-12/schema',
    $id: 'https://disastermesh.invalid/protocol/schemas/test-vectors.schema.json',
    title: 'DMP v1 test vectors',
    description:
      'Shared conformance vectors for the DisasterMesh Protocol v1 (protocol/specification.md §12). Byte strings are lowercase hex; timestamps are integer milliseconds since the Unix epoch (all below 2^53).',
    type: 'object',
    additionalProperties: false,
    required: [
      'version',
      'protocol',
      'description',
      'baseTime',
      'identities',
      'envelopes',
      'sealed',
      'frames',
      'handshake',
      'invalid',
      'boundary',
      'invalidFrames',
      'invalidCards',
    ],
    properties: {
      version: { const: 1, description: 'Version of this vector file format.' },
      protocol: { const: 'DMP v1' },
      description: str('Human-readable note.'),
      baseTime: int('Reference timestamp most vectors are built around (2026-01-01T00:00:00Z).'),
      identities: list(
        'Identities derived from fixed seeds (spec §2).',
        obj('One identity.', {
          id: identityRef('Key used by other sections to refer to this identity.'),
          name: str('Display name inside the card (UTF-8, 1..64 bytes).'),
          edSeed: hex('Ed25519 private seed (RFC 8032).', 32),
          xSeed: hex('X25519 private key: used directly as the scalar input, clamped by the library.', 32),
          edPub: hex('Ed25519 public key.', 32),
          xPub: hex('X25519 public key.', 32),
          deviceId: hex('SHA-256("DMP-ID-v1" ‖ edPub)[0..16].', 16),
          fingerprint: hex('SHA-256("DMP-FP-v1" ‖ edPub ‖ xPub).', 32),
          fingerprintDisplay: str('fingerprint as 16 groups of 4 hex characters separated by single spaces.'),
          card: hex('Identity card: 0x01 ‖ edPub ‖ xPub ‖ name(str) ‖ sig (spec §2.2).'),
          qr: str('"dmesh:1:" followed by unpadded base64url of `card`.'),
        }),
      ),
      envelopes: list(
        'Valid envelopes, at least one per message type. Ed25519 is deterministic, so signing `body` with the sender seed must reproduce `signature`.',
        obj('One envelope.', {
          name: str('Unique case name.'),
          sender: identityRef('Author.'),
          recipient: {
            description: 'Recipient identity, or null for broadcast (all-zero recipientId).',
            oneOf: [{ type: 'null' }, identityRef('Recipient.')],
          },
          fields: obj('Envelope fields exactly as encoded (spec §3).', {
            version: int('version byte.'),
            messageType: int('messageType code (spec §4).'),
            typeName: str('Name of the message type, e.g. "SOS_ALERT".'),
            priority: int('0 LOW, 1 NORMAL, 2 HIGH, 3 EMERGENCY.'),
            maxHops: int('maxHops byte.'),
            createdAt: int('createdAt, ms since the Unix epoch.'),
            expiresAt: int('expiresAt, ms since the Unix epoch.'),
            senderKey: hex("Author's Ed25519 public key.", 32),
            recipientId: hex('Recipient deviceId; all-zero = broadcast.', 16),
            nonce: hex('Envelope nonce.', 8),
            payload: hex('Payload bytes (for sealed types: the sealed container).'),
          }),
          payloadFields: {
            type: 'object',
            description:
              'Decoded payload. `kind` names the structure: directMessage {text}; publicBroadcast {senderName,text}; sosAlert {category,peopleCount,location|null,senderName,description}; sosUpdate {emergencyId,status,peopleCount,location|null,note}; sosCancel {emergencyId,reason}; locationShare {senderName,location,note}; locationSharePrivate {location,note}; deliveryAck/readAck {ids[]}; peerAnnouncement {card,edPub,xPub,name}; syncRequest {sessionTag,more,ids[]}; syncResponse {sessionTag,ids[]}; safetyStatus {status,location|null,senderName,note}. Ids, tags and keys are lowercase hex; `location` follows the Location block. For sealed types these are the fields of the plaintext.',
            required: ['kind'],
            properties: {
              kind: str('Payload structure name.'),
              location: { oneOf: [{ type: 'null' }, location] },
            },
          },
          sealed: {
            description:
              'For sealed payloads (DIRECT_MESSAGE, addressed LOCATION_SHARE): the inputs that reproduce fields.payload via spec §5 with aad = header. null otherwise.',
            oneOf: [
              { type: 'null' },
              obj('Sealing inputs.', {
                ephPriv: hex('Ephemeral X25519 private key.', 32),
                ephPub: hex('Ephemeral X25519 public key.', 32),
                nonce: hex('XChaCha20-Poly1305 nonce.', 24),
                plaintext: hex('Plaintext that was sealed (the encoded payloadFields).'),
              }),
            ],
          },
          header: hex('First 76 bytes of the envelope (AEAD associated data).', 76),
          body: hex('bytes[0 .. 78+N): everything except the signature.'),
          signature: hex('Ed25519(senderSeed, "DMP-ENV-v1" ‖ body).', 64),
          messageId: hex('SHA-256("DMP-MSG-v1" ‖ body)[0..16].', 16),
          encoded: hex('body ‖ signature.'),
          frame: hex('ENVELOPE frame carrying `encoded` with hopCount 0 and ageSeconds 0.'),
          now: int('A receiver clock at which `frame` passes all validation checks.'),
        }),
      ),
      sealed: list(
        'Sealed payload vectors (spec §5).',
        obj('One sealing operation.', {
          name: str('Unique case name.'),
          recipient: identityRef('Recipient.'),
          recipientXSeed: hex("Recipient's X25519 private key.", 32),
          recipientXPub: hex("Recipient's X25519 public key.", 32),
          ephPriv: hex('Ephemeral X25519 private key.', 32),
          ephPub: hex('Ephemeral X25519 public key.', 32),
          nonce: hex('XChaCha20-Poly1305 nonce.', 24),
          header: hex('Associated data: the 76-byte envelope header.', 76),
          plaintext: hex('Plaintext.'),
          sharedSecret: hex('X25519(ephPriv, recipientXPub); intermediate value for debugging.', 32),
          key: hex('HKDF-SHA256(ikm = sharedSecret, salt = ephPub ‖ recipientXPub, info = "DMP-SEAL-v1", 32).', 32),
          payload: hex('ephPub ‖ nonce ‖ ciphertext ‖ tag.'),
        }),
      ),
      frames: list(
        'Link frame encodings (spec §6).',
        obj('One frame.', {
          name: str('Unique case name.'),
          type: { enum: ['HELLO', 'AUTH', 'ENVELOPE', 'ERROR', 'BYE'], description: 'Frame type.' },
          fields: {
            type: 'object',
            description:
              'Frame body fields. HELLO: version, minVersion, capabilities, timeMs, nonce (hex 32), card (hex). AUTH: signature (hex 64). ENVELOPE: hopCount, ageSeconds, envelope (hex). ERROR: code. BYE: none.',
          },
          encoded: hex('frameType(u8) ‖ body.'),
        }),
      ),
      handshake: list(
        'Handshake vectors (spec §6.1). Side A is identity `a` with nonceA; side B is `b` with nonceB.',
        obj('One handshake.', {
          name: str('Unique case name.'),
          a: identityRef('Side A.'),
          b: identityRef('Side B.'),
          nonceA: hex("A's HELLO nonce.", 32),
          nonceB: hex("B's HELLO nonce.", 32),
          transcriptA: hex('"DMP-AUTH-v1" ‖ aEdPub ‖ bEdPub ‖ nonceA ‖ nonceB (what A signs).'),
          transcriptB: hex('"DMP-AUTH-v1" ‖ bEdPub ‖ aEdPub ‖ nonceB ‖ nonceA (what B signs).'),
          authA: hex("A's AUTH signature over transcriptA.", 64),
          authB: hex("B's AUTH signature over transcriptB.", 64),
          sessionTag: hex('SHA-256("DMP-SESSION-v1" ‖ min(nonces) ‖ max(nonces))[0..8].', 8),
        }),
      ),
      invalid: list(
        'Frames that must be rejected, with the reason decided by the first failing check of spec §8.',
        validationCase({ enum: REASONS, description: 'Expected rejection reason.' }),
      ),
      boundary: list(
        'Borderline frames that must be accepted (same shape as `invalid`).',
        validationCase({ const: 'ACCEPTED', description: 'Always "ACCEPTED".' }),
      ),
      invalidFrames: list(
        'Link frames that the frame decoder must reject as malformed (spec §6).',
        obj('One malformed frame.', {
          name: str('Unique case name.'),
          description: str('What is wrong.'),
          encoded: hex('Frame bytes.'),
          expected: { const: 'MALFORMED' },
        }),
      ),
      invalidCards: list(
        'Identity cards that must be rejected (spec §2.2).',
        obj('One invalid card.', {
          name: str('Unique case name.'),
          description: str('What is wrong.'),
          card: hex('Card bytes.'),
        }),
      ),
    },
  };
}
