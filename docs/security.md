# Security design

This document describes what is implemented. Properties that are **not**
provided are listed explicitly at the end; please read that section before
relying on the software.

DisasterMesh has had **no independent security audit**.

## Building blocks

| Purpose | Algorithm | Library |
|---|---|---|
| Signatures | Ed25519 | `cryptography` (Dart), `@noble/curves` (simulator) |
| Key agreement | X25519 | same |
| Key derivation | HKDF-SHA256 | `cryptography`, `@noble/hashes` |
| Authenticated encryption | XChaCha20-Poly1305 | `cryptography`, `@noble/ciphers` |
| Hash | SHA-256 | same |
| Randomness | `Random.secure()` (OS CSPRNG) | Dart SDK |

No primitive is implemented in this repository. All calls into the Dart
library go through one class, `CryptoSuite`, so the backend can be replaced.
The Dart and TypeScript implementations are checked against each other with
shared vectors: every signature, sealed payload and identifier must match
byte for byte (`mobile/test/conformance`, `simulator/tests`).

About the Dart library: `cryptography` is widely used, but we are not aware
of a published third-party audit of it, and its pure-Dart implementations are
not guaranteed to run in constant time. This is recorded as an open item in
[ADR 0004](adr/0004-cryptography-library.md).

## Identity

Each installation generates two key pairs on the device: Ed25519 for signing
and X25519 for key agreement. The device id is the first 16 bytes of
`SHA-256("DMP-ID-v1" ‖ edPub)`. No phone number, email, account or server is
involved.

An **identity card** binds the X25519 key and display name to the Ed25519
key with a signature. It is what the contact QR code contains and what peers
exchange in the handshake.

### Verified and unverified

A valid card proves that whoever holds the private key chose that name. It
proves nothing about who that person is. An identity is shown as **Verified**
only when the user

* scanned the card with the camera and confirmed they did so directly from
  the other person's phone, or
* compared the 64-hex-digit fingerprint with the one on the other phone and
  confirmed the match.

Pasting a code as text never results in a verified contact. Everything else —
names in broadcasts, SOS alerts, announcements, peers met on the mesh — is
labelled **Unverified** in the UI.

Keys from a contact take precedence over keys learned from announcements.

## Key storage

Private seeds are stored with `flutter_secure_storage`, which encrypts them
with a key held in the Android Keystore. They are not written to SQLite, are
not logged, and are excluded from Android backup and device transfer
(`allowBackup="false"` plus data-extraction rules).

Limit: Android Keystore does not offer Ed25519 or X25519 on the API levels
supported, so signing cannot happen inside secure hardware. The seeds are
decrypted into app memory while the app runs.

## Peer authentication

On every new link both sides send a fresh 32-byte nonce and their card, then
sign `"DMP-AUTH-v1" ‖ ownKey ‖ peerKey ‖ ownNonce ‖ peerNonce`. A link is
used for message exchange only after the peer's signature verified.

Rejected: an invalid card, a wrong or stale signature, a peer presenting our
own key or echoing our own nonce (reflection), a blocked identity, a missing
answer within 20 seconds, and any message frame before authentication.

## Private messages

```
ephemeral X25519 key  ──┐
recipient X25519 key  ──┴─ X25519 ─ HKDF-SHA256 ─ key
plaintext ─ XChaCha20-Poly1305(key, random 24-byte nonce, AAD = envelope header) ─ payload
```

* A fresh ephemeral key per message; the private half is discarded.
* The envelope header (type, author key, recipient id, timestamps, envelope
  nonce) is the associated data, so a ciphertext copied into another
  envelope fails to decrypt.
* The envelope is signed by the author, which authenticates the sender.
* If the recipient's key is unknown the message is **not sent**; there is no
  plaintext fallback.

Relays store and forward the ciphertext and cannot read it. This is tested
with three engines, where the relay's copy is captured from the wire and
shown not to contain or decrypt to the plaintext.

## Public messages

Broadcasts, SOS alerts, SOS updates and cancels, safety statuses, public
location shares and announcements are **signed but not encrypted**. The UI
says so wherever such a message is composed.

## Validation

Every received envelope goes through the ordered checks of specification §8:
structure and size, version, type, field rules, recipient rule, hop limit,
time, duplicate, block list, rate limits, signature, payload decoding.
Failures are counted per reason and never crash the app. A link that sends
five malformed frames or five invalid signatures is closed.

## Replay and duplicates

The message id is a hash of the signed content, so it cannot be chosen by an
attacker. Accepted ids are remembered until 12 hours after the signed expiry;
within that window a replay is a duplicate, afterwards it is expired.
Handshake signatures cover both fresh nonces and cannot be replayed.

## Abuse limits

| Limit | Default |
|---|---|
| Frames per link | token bucket: 600 burst, 50 per second |
| SOS alerts per author | 3 per 10 minutes |
| SOS updates and cancels per author | 12 per 10 minutes |
| Other messages per author | 60 per 10 minutes |
| Acknowledgements per author | 240 per 10 minutes |
| Announcements per author | 4 per hour |
| Relay store | 2000 messages and 8 MiB, configurable |

An author's allowance is consumed only after the signature verified, so
forged traffic cannot use up someone else's allowance. Blocking an identity
drops its messages, stops relaying them and refuses direct connections.

## SOS authenticity

Only the key that signed an SOS can update, resolve or cancel it. A cancel or
"resolved" from anyone else is ignored. "I can help" responses from others
are recorded as responses and never change the status of the emergency.

## No internet access

The release build does not hold the `INTERNET` permission, so no code in the
app or its dependencies can open a network connection. This is checked on
the built APK (`aapt2 dump permissions`), not assumed: the QR scanner's
ML Kit dependency brings Google's telemetry transport library, which
declares `INTERNET` in its own manifest, and the release manifest removes
it explicitly. Debug and profile builds keep the permission because Flutter
tooling needs it, so that library could transmit usage data from a debug
build on a connected phone.

`ACCESS_NETWORK_STATE` is held only to show whether a network interface is
attached.

## Plaintext at rest

Stored unencrypted in the app's private SQLite database: received and sent
message text, contacts, peers, SOS alerts, safety statuses, shared
coordinates and diagnostics. Android's file-based encryption protects this
while the device is locked (on devices that have it enabled); an unlocked,
rooted or forensically imaged device exposes it. Private keys are stored
separately as described above.

Diagnostics and logs contain identifiers, sizes, counts and reasons, never
message content.

## What is not provided

* **No forward secrecy.** Compromise of a recipient's long-term X25519 key
  reveals every private message ever sent to it that an attacker recorded.
* **No anonymity.** Author key, recipient id, message type, size and timing
  are visible to every relay. Bluetooth and Wi-Fi identifiers are visible to
  anyone nearby.
* **No protection against Sybil attacks.** Creating identities is free.
* **No proof that an SOS is genuine.** Signatures prove which key sent it,
  not that the emergency is real.
* **No guaranteed delivery,** and no protection against a relay that simply
  drops messages.
* **No key rotation or revocation.** A lost or stolen phone keeps its
  identity; contacts must block it manually.
* **No audit.** Neither this code nor its combination of primitives has been
  reviewed by an independent party.

See [threat-model.md](threat-model.md) for each threat in detail.
