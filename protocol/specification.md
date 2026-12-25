# DMP — DisasterMesh Protocol, version 1

Status: experimental. This document is the normative description of the wire
format and node behaviour. The mobile application (`mobile/lib/mesh/protocol`)
and the simulator (`simulator/src/protocol`) both implement it, and both are
checked against the shared vectors in `protocol/test-vectors/`.

The key words MUST, MUST NOT, SHOULD and MAY are used as in RFC 2119.

## 1. Overview

DMP has two layers.

| Layer | Scope | Unit | Authenticated by |
|---|---|---|---|
| Message layer | End to end, multi-hop | **Envelope** | Ed25519 signature of the author |
| Link layer | One transport connection between two neighbours | **Frame** | Challenge-response handshake |

An envelope is immutable once signed. Everything a relay is allowed to change
(hop count, age) lives in the link frame that carries the envelope and is
**not** covered by the author's signature (see §7 for what that implies).

All integers are unsigned big-endian unless stated otherwise. `‖` is
concatenation. ASCII labels such as `"DMP-ENV-v1"` are the literal bytes of the
string with no terminator.

## 2. Cryptographic primitives

| Purpose | Primitive |
|---|---|
| Signatures | Ed25519 (RFC 8032) |
| Key agreement | X25519 (RFC 7748) |
| Key derivation | HKDF-SHA256 (RFC 5869) |
| Authenticated encryption | XChaCha20-Poly1305 (24-byte nonce) |
| Hash | SHA-256 |

Implementations MUST use an existing library for each primitive.

### 2.1 Identity

A node identity consists of two key pairs generated on the device:

* `edKey` — Ed25519 signing key pair (the identity key).
* `xKey` — X25519 key-agreement key pair.

```
deviceId    = SHA-256("DMP-ID-v1" ‖ edPub)[0..16]          (16 bytes)
fingerprint = SHA-256("DMP-FP-v1" ‖ edPub ‖ xPub)           (32 bytes)
```

`deviceId` is written as 32 lowercase hex characters. The fingerprint is shown
to users as 16 groups of 4 hex characters for manual comparison.

### 2.2 Identity card

A card binds the X25519 key and a display name to the identity key.

```
card     = version(1)=0x01 ‖ edPub(32) ‖ xPub(32) ‖ name(str) ‖ sig(64)
sig      = Ed25519(edPriv, "DMP-CARD-v1" ‖ version ‖ edPub ‖ xPub ‖ name(str))
```

`str` is a `u16` byte length followed by UTF-8 bytes. `name` is 1..64 bytes.
A card is valid only if the signature verifies under `edPub`.

The QR / text form is `dmesh:1:` followed by unpadded base64url of `card`.

A valid card proves that the holder of `edPriv` chose `xPub` and `name`. It
does **not** prove who that person is. A contact is *verified* only after a
user scanned the card directly from the other person's screen or compared
fingerprints; every other identity MUST be shown as unverified.

## 3. Envelope

```
offset  size  field
0       1     version        = 1
1       1     messageType    (§4)
2       1     priority       0 LOW, 1 NORMAL, 2 HIGH, 3 EMERGENCY
3       1     maxHops        maximum number of relay forwards
4       8     createdAt      ms since Unix epoch, author's clock
12      8     expiresAt      ms since Unix epoch, author's clock
20      32    senderKey      author's Ed25519 public key
52      16    recipientId    deviceId of the recipient, all-zero = broadcast
68      8     nonce          random
76      2     payloadLength  N
78      N     payload
78+N    64    signature
```

```
body      = bytes[0 .. 78+N)
signature = Ed25519(senderPriv, "DMP-ENV-v1" ‖ body)
messageId = SHA-256("DMP-MSG-v1" ‖ body)[0..16]
senderId  = deviceId(senderKey)
header    = bytes[0 .. 76)            (used as AEAD associated data)
```

`messageId` is derived, never transmitted. Two different bodies cannot share an
id, so a node cannot suppress someone else's message by pre-announcing its id.

Limits: `N ≤ 4096`; total envelope ≤ 4238 bytes; `maxHops ≤ 16`.

## 4. Message types

| Code | Type | Recipient | Payload confidentiality | Max priority | Max lifetime | Max hops |
|---|---|---|---|---|---|---|
| 1 | DIRECT_MESSAGE | required | sealed (§5) | NORMAL | 72 h | 16 |
| 2 | PUBLIC_BROADCAST | none | public | NORMAL | 12 h | 16 |
| 3 | SOS_ALERT | none | public | EMERGENCY | 24 h | 16 |
| 4 | SOS_UPDATE | none | public | EMERGENCY | 24 h | 16 |
| 5 | SOS_CANCEL | none | public | EMERGENCY | 24 h | 16 |
| 6 | LOCATION_SHARE | optional | sealed if recipient set, else public | NORMAL | 24 h | 16 |
| 7 | DELIVERY_ACK | required | public (ids only) | HIGH | 72 h | 16 |
| 8 | READ_ACK | required | public (ids only) | HIGH | 72 h | 16 |
| 9 | PEER_ANNOUNCEMENT | none | public | LOW | 6 h | 4 |
| 10 | SYNC_REQUEST | required | public | HIGH | 2 min | 0 |
| 11 | SYNC_RESPONSE | required | public | HIGH | 2 min | 0 |
| 12 | SAFETY_STATUS | none | public | HIGH | 72 h | 16 |

"Lifetime" is `expiresAt − createdAt`. A message whose `priority`, lifetime or
`maxHops` exceeds the row for its type is invalid. Only SOS types may use
EMERGENCY priority.

SYNC_REQUEST and SYNC_RESPONSE are link-scoped: they are never stored in the
relay store and never forwarded.

### 4.1 Payload encodings

Field types: `u8`, `u16`, `u32`, `u64`, `i32` (two's complement), `id` (16
bytes), `str` (`u16` length + UTF-8). A decoder MUST reject a payload with
trailing bytes, a truncated field, or invalid UTF-8.

**Location block** (21 bytes)

```
latE7(i32) ‖ lonE7(i32) ‖ accuracyDm(u32) ‖ capturedAt(u64) ‖ source(u8)
```

Degrees × 10⁷; `|lat| ≤ 90°`, `|lon| ≤ 180°`. `accuracyDm` is horizontal
accuracy in decimetres, `0xFFFFFFFF` when unknown. `source`: 1 device GNSS,
2 entered manually.

**DIRECT_MESSAGE** — sealed (§5). Plaintext: `text(str)`, 1..2000 bytes.

**PUBLIC_BROADCAST** — `senderName(str ≤64) ‖ text(str 1..1000)`.

**SOS_ALERT**

```
category(u8) ‖ peopleCount(u16) ‖ flags(u8) ‖ [location] ‖ senderName(str ≤64) ‖ description(str ≤500)
```

`flags` bit 0: location block present. Other bits MUST be zero.
Categories: 1 medical, 2 flood rescue, 3 trapped person, 4 fire, 5 food
shortage, 6 drinking water shortage, 7 shelter needed, 8 missing person,
9 other. The **emergency id** is the `messageId` of the SOS_ALERT.

**SOS_UPDATE**

```
emergencyId(id) ‖ status(u8) ‖ peopleCount(u16) ‖ flags(u8) ‖ [location] ‖ note(str ≤500)
```

Status: 1 ACTIVE, 2 ASSISTANCE_OFFERED, 3 ASSISTANCE_REPORTED,
4 RESOLVED_BY_SENDER. (5 CANCELLED and 6 EXPIRED exist as local states;
CANCELLED is reached only through SOS_CANCEL, EXPIRED only through time.)

Authorisation:

* The author of the referenced SOS_ALERT (same `senderId`) may send any of
  the statuses 1–4. Such an update sets the status of the emergency and
  replaces its people count, note and (when present) location.
* Any other identity may send status 2 or 3 only. These are recorded as a
  *response* attributed to that identity. They do **not** change the status
  of the emergency and MUST NOT be presented as confirmation that help is
  arriving. Status 1 or 4 from a non-author is ignored.
* Updates are applied in `createdAt` order of the update; an update older
  than the one currently applied is ignored.
* An update or cancel for an emergency the node has not seen yet has no
  local effect at that moment. It is still relayed, and a node SHOULD apply
  the updates it holds when the SOS_ALERT arrives later, since messages may
  arrive out of order over different paths.

**SOS_CANCEL** — `emergencyId(id) ‖ reason(str ≤200)`. Accepted only from the
author of the referenced SOS_ALERT. RESOLVED_BY_SENDER and CANCELLED are
terminal: later updates are ignored.

**LOCATION_SHARE** — public form: `senderName(str ≤64) ‖ location ‖ note(str ≤200)`.
Sealed form (recipient set): §5 over `location ‖ note(str ≤200)`.

**DELIVERY_ACK / READ_ACK** — `count(u8, 1..16) ‖ id × count`. The ack is
meaningful only if `senderId` of the ack equals `recipientId` of each named
message. A relay holding a DIRECT_MESSAGE for which it sees such a
DELIVERY_ACK SHOULD drop the stored message body (keeping the id).

**PEER_ANNOUNCEMENT** — the author's identity card (§2.2). `card.edPub` MUST
equal `senderKey`.

**SAFETY_STATUS**

```
status(u8) ‖ flags(u8) ‖ [location] ‖ senderName(str ≤64) ‖ note(str ≤200)
```

Status: 1 safe, 2 need assistance, 3 injured, 4 at a shelter, 5 looking for
family. The newest status per sender (by `createdAt`) replaces older ones.

**SYNC_REQUEST** — `sessionTag(8) ‖ flags(u8) ‖ count(u16 ≤256) ‖ id × count`.
`flags` bit 0: more offers follow after this page.

**SYNC_RESPONSE** — `sessionTag(8) ‖ count(u16 ≤256) ‖ id × count` — the
subset of offered ids the responder wants.

## 5. Sealed payloads

Used by DIRECT_MESSAGE and addressed LOCATION_SHARE.

```
(ephPriv, ephPub) = fresh X25519 key pair, one per message
shared   = X25519(ephPriv, recipientXPub)
key      = HKDF-SHA256(ikm = shared, salt = ephPub ‖ recipientXPub,
                       info = "DMP-SEAL-v1", length = 32)
nonce    = 24 random bytes
ct ‖ tag = XChaCha20-Poly1305(key, nonce, plaintext, aad = header)
payload  = ephPub(32) ‖ nonce(24) ‖ ct ‖ tag(16)
```

`header` is the first 76 bytes of the envelope, so the ciphertext is bound to
the author, recipient, type, timestamps and envelope nonce; copying it into
another envelope makes decryption fail. An all-zero `shared` MUST be rejected.

Properties and non-properties:

* Relays cannot read the plaintext.
* The author is authenticated by the envelope signature.
* The ephemeral private key is discarded, so the *author's* later compromise
  does not reveal sent messages. Compromise of the *recipient's* long-term
  `xPriv` reveals every message ever sealed to it. **DMP v1 does not provide
  forward secrecy.**
* Sender, recipient id, type, size and timing are visible to every relay.

## 6. Link layer

Each transport payload carries exactly one frame: `frameType(u8) ‖ body`.

| Code | Frame | Body |
|---|---|---|
| 1 | HELLO | `version(u8) ‖ minVersion(u8) ‖ capabilities(u32) ‖ timeMs(u64) ‖ nonce(32) ‖ card(u16 length + bytes)` |
| 2 | AUTH | `signature(64)` |
| 3 | ENVELOPE | `hopCount(u8) ‖ ageSeconds(u32) ‖ envelope` |
| 4 | ERROR | `code(u8)` |
| 5 | BYE | empty |

Frames larger than 4400 bytes, unknown frame types and bodies with a wrong
length are malformed. After 5 malformed frames on one connection a node
SHOULD disconnect.

### 6.1 Handshake

1. On connection, both sides send HELLO with a fresh random `nonce`.
2. Version negotiation: the session version is `min(a.version, b.version)`.
   If that is lower than either side's `minVersion`, send
   ERROR(UNSUPPORTED_VERSION) and disconnect.
3. Each side validates the peer's card and then sends

   ```
   AUTH.signature = Ed25519(myEdPriv,
       "DMP-AUTH-v1" ‖ myEdPub ‖ peerEdPub ‖ myNonce ‖ peerNonce)
   ```
4. A side that verified the peer's AUTH treats the link as authenticated for
   the identity in the peer's card.

A node MUST abort if the peer's `edPub` equals its own or the peer's nonce
equals its own (reflection), if the card is invalid, or if AUTH is not
received within 20 s. Before authentication, only HELLO, AUTH, ERROR and BYE
are accepted. If the peer's identity is blocked locally, the node disconnects.

```
sessionTag = SHA-256("DMP-SESSION-v1" ‖ min(nonceA, nonceB) ‖ max(nonceA, nonceB))[0..8]
```

(`min`/`max` by lexicographic byte order.) `timeMs` lets each side estimate
the peer's clock offset; it is advisory only.

The handshake authenticates the peer but does not establish a link encryption
key. Link confidentiality, where present, comes from the transport. Every
frame that matters after the handshake is an envelope and is verified by its
own signature.

Capabilities bits: bit 0 relay (stores and forwards for others), bit 1 has
location source. Unknown bits are ignored.

Error codes: 1 UNSUPPORTED_VERSION, 2 AUTH_FAILED, 3 MALFORMED,
4 RATE_LIMITED, 5 BLOCKED.

### 6.2 Synchronisation

After authentication each side independently:

1. Selects up to 256 stored, unexpired, forwardable message ids that the peer
   is not already known to hold, highest priority first, then oldest first,
   and sends them in a SYNC_REQUEST (`more` set if others remain).
2. On receiving a SYNC_REQUEST, replies with a SYNC_RESPONSE naming the
   offered ids it has never seen (not in its inventory, tombstones included).
   Every offered id is recorded as "peer holds this".
3. On receiving a SYNC_RESPONSE, sends an ENVELOPE frame for each wanted id
   that it offered in this session, in priority order. Ids it did not offer
   are ignored.
4. When the transport confirms a payload, records "peer holds this". When all
   payloads of a page are confirmed and `more` was set, continues with the
   next page.

A new message that becomes available while a session is open (created locally
or received from a third node) is offered in a fresh SYNC_REQUEST after a
short batching delay.

Sessions may end at any point. Nothing is recorded for payloads the transport
did not confirm, so the next session offers them again; duplicates that slip
through are discarded by id. Synchronisation is therefore idempotent.

## 7. Routing metadata and its limits

`hopCount` is the number of relays that forwarded the envelope before this
transmission. The author transmits with 0. A node that received the envelope
with `hopCount = h` may forward it only if `h < maxHops`, and transmits
`h + 1`. A receiver rejects `hopCount > maxHops`.

`ageSeconds` is the time since creation as accumulated by the nodes on the
path: a node stores the received age and its own receipt time, and transmits
`receivedAge + (now − receivedAt)`, clamped to ≥ 0. The author uses
`now − createdAt`.

Both fields are outside the signature. **A malicious relay can lower them.**
The consequences are bounded as follows:

* A message is never accepted twice by the same node (§8.3), so resetting the
  hop count cannot create loops through honest nodes; it can only extend
  reach by up to `maxHops` beyond the malicious node.
* Lifetime is additionally capped by the signed `expiresAt` (§8.2).

## 8. Validation

A received ENVELOPE frame is processed in this order; the first failing check
decides the outcome.

| # | Check | Outcome |
|---|---|---|
| 1 | Frame and envelope lengths consistent, `payloadLength ≤ 4096` | MALFORMED / OVERSIZED |
| 2 | `version` supported (currently only 1) | UNSUPPORTED_VERSION |
| 3 | `messageType` known | UNSUPPORTED_TYPE |
| 4 | Priority, lifetime (`0 < lifetime ≤ max`), `maxHops` within §4 limits | INVALID_FIELD |
| 5 | Recipient rule of the type (§4) | INVALID_RECIPIENT |
| 6 | `hopCount ≤ maxHops` | HOP_LIMIT |
| 7 | Time (§8.2) | EXPIRED / FROM_FUTURE |
| 8 | `messageId` not in inventory | DUPLICATE |
| 9 | Author not blocked locally | BLOCKED |
| 10 | Per-link and per-author rate limits (§9) | RATE_LIMITED |
| 11 | Signature | INVALID_SIGNATURE |
| 12 | Payload decodes for its type | MALFORMED |

Signature verification is last among the cheap-to-evaluate checks on purpose:
it is the most expensive, and duplicates are the common case. A message that
fails check 11 or 12 is **not** added to the inventory.

Clarifications:

* Check 1: an envelope shorter than its fixed part plus signature is
  MALFORMED; a declared `payloadLength` above 4096 is OVERSIZED and is
  decided before length consistency; any other length mismatch is MALFORMED.
* Check 10 is evaluated before the signature, but an author's allowance is
  consumed only after checks 11 and 12 passed. Forged traffic therefore
  cannot exhaust another author's allowance.
* Check 12 includes: an identity card in a PEER_ANNOUNCEMENT whose key
  differs from `senderKey` or whose card signature is invalid; a sealed
  payload shorter than 72 bytes (the only check a relay can make on it); and,
  at the addressed recipient, a sealed payload that does not open.
* Exception to "not added to the inventory": a recipient MAY record the id
  of an addressed sealed message it could not open, so that it is not
  requested again from every neighbour. Such a message is never shown,
  acknowledged or relayed by that node.
* SYNC_REQUEST and SYNC_RESPONSE are not recorded in the inventory and are
  exempt from per-author limits; they are bounded by the link token bucket.
* `u64` values above 2^53 − 1 are MALFORMED.

### 8.1 Outcomes

Rejected envelopes are dropped silently except that MALFORMED counts toward
the link's malformed-frame budget, and RATE_LIMITED MAY be answered with
ERROR(RATE_LIMITED). Rejection never terminates the application.

### 8.2 Time and inaccurate clocks

`MAX_SKEW = 12 h`.

```
lifetime = expiresAt − createdAt
expired      ⇔  ageSeconds·1000 ≥ lifetime   or   now > expiresAt + MAX_SKEW
from future  ⇔  createdAt > now + MAX_SKEW
```

Relative age is the primary rule, so two devices whose clocks disagree by up
to 12 h interoperate normally. A node keeps a message until
`min(receivedAt + (lifetime − receivedAge), expiresAt + MAX_SKEW)`.

A device whose clock is wrong by more than 12 h will see its messages
rejected by others. During the handshake each side compares `timeMs`; if the
difference exceeds 10 minutes the application records a clock-mismatch
network event and warns the user. Correcting the clock restores communication;
nothing is persisted that would keep the device excluded.

### 8.3 Duplicates and replay

The inventory records every accepted `messageId` and keeps the id (a
*tombstone*) after the body is deleted, until `expiresAt + MAX_SKEW`. Within
that window a replay is a duplicate; after it, a replay is expired. Replays of
handshake frames fail because the signed transcript contains both fresh
nonces.

## 9. Flow control and storage

Defaults; all configurable within bounds.

| Limit | Default |
|---|---|
| Envelope frames accepted per link | token bucket, 600 burst, 50 per second |
| Other messages per author per 10 min | 60 |
| SOS_ALERT per author per 10 min | 3 |
| SOS_UPDATE + SOS_CANCEL per author per 10 min | 12 |
| DELIVERY_ACK + READ_ACK per author per 10 min | 240 |
| PEER_ANNOUNCEMENT per author per hour | 4 |
| Relay store | 2000 messages and 8 MiB |
| Inventory including tombstones | 20000 ids |

Eviction when the relay store is full, in order: expired messages;
DIRECT_MESSAGEs already acknowledged; then lowest priority first, oldest
first. A node does not evict messages it authored that are still
undelivered, nor active emergency messages while any lower-priority message
remains. If the incoming message has lower priority than everything that
could be evicted, the incoming message is not stored (its id is still
recorded).

A node keeps the body of a message only while it could still forward it:
a message received with `hopCount = maxHops`, or addressed to the node
itself, is processed and recorded by id but not placed in the relay store.

Outbound transfer is ordered by priority (EMERGENCY first), then age.

## 10. Delivery states (author's view of a DIRECT_MESSAGE)

```
CREATED → QUEUED → FORWARDED → DELIVERED → READ
                 ↘ EXPIRED      (lifetime ended without DELIVERY_ACK)
                 ↘ FAILED       (could not be created/stored, or recipient key unknown)
```

* QUEUED: stored locally, not yet handed to any peer.
* FORWARDED: the transport confirmed transfer to at least one peer. This is
  **not** delivery.
* DELIVERED: a DELIVERY_ACK signed by the recipient identity was received.
* READ: a READ_ACK signed by the recipient identity was received.

## 11. Versioning

`version` is a single byte. A node drops envelopes with a version it does not
implement. New message types within a version are dropped by older nodes
(UNSUPPORTED_TYPE) and therefore not relayed by them. Incompatible changes
require a new version number; HELLO negotiates the highest common version.

## 12. Test vectors

`protocol/test-vectors/dmp-v1-vectors.json` — schema in
`protocol/schemas/test-vectors.schema.json`. All byte strings are lowercase
hex. Keys in the vectors are public test keys and MUST NOT be used elsewhere.

Sections: `identities` (seed → public keys, deviceId, fingerprint, card),
`envelopes` (fields → body, signature, messageId, encoded), `sealed`
(fixed ephemeral key and nonce → payload; recipient decrypts to plaintext),
`frames`, `handshake` (nonces → AUTH signatures, sessionTag), `invalid`
(encoded bytes → expected rejection reason).

`protocol/test-vectors/conformance-scenarios.json` describes routing scenarios
(topology, events, expected deliveries) run by both implementations' routing
tests.
