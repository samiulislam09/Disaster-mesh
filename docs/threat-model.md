# Threat model

Scope: DMP v1 and the Android application as implemented in this repository.

## Assets

* Content of private messages.
* Integrity and authorship of all messages, in particular SOS alerts.
* Availability of the mesh for emergency traffic.
* The user's identity key.
* Information about who talks to whom, and where people are.

## Adversaries considered

| Adversary | Capability |
|---|---|
| Passive neighbour | Receives radio traffic nearby |
| Malicious relay | Runs a modified client; participates in the mesh |
| Spammer / prankster | Creates identities and messages at will |
| Thief | Has physical possession of a device, possibly unlocked |
| Compromised device | Malware with access to the app's process or storage |

Not considered: an adversary who can jam radios, a compromised operating
system on the user's own phone at install time, or supply-chain attacks on
dependencies.

## Threats

Status: **Mitigated** — handled, with tests · **Partly** — reduced but not
eliminated · **Open** — not addressed.

### Malicious relay nodes — Partly

| Action | Outcome |
|---|---|
| Read private messages | Prevented: end-to-end encrypted. |
| Modify a message | Prevented: signature fails, message dropped. |
| Forge a sender | Prevented: needs the sender's private key. |
| Drop messages | **Not prevented.** Other paths, if any, still deliver; a sole relay can silently withhold. The sender sees "handed to a peer" and no delivery. |
| Lower `hopCount` | Possible: fields outside the signature. Extends reach by at most `maxHops` beyond that relay; cannot cause loops because every node accepts an id once. |
| Lower `ageSeconds` | Possible. Lifetime remains capped by the signed `expiresAt` plus 12 h. |
| Claim delivery | Prevented: only an acknowledgement signed by the recipient counts. |
| Withhold or fabricate inventory | Can cause extra transfers on its own link or deny its own messages; no effect on others. |
| Traffic analysis | **Not prevented.** See metadata leakage. |

### Impersonation — Partly

Mitigated cryptographically: the handshake and every envelope prove
possession of a key, and reflection and stale-nonce attacks are rejected.

Residual: a display name is free text. Anyone can call themselves "Fire
Service". The UI labels everything not verified in person as Unverified, but
a user can still be fooled by a name.

### Message modification — Mitigated

Any change to a signed envelope invalidates the signature. Sealed payloads
are additionally authenticated by the AEAD with the header as associated
data.

### Replay attacks — Mitigated

Duplicate by id inside the retention window, expired after it. Handshake
transcripts contain fresh nonces from both sides. Sync messages carry a
session tag.

### Spam broadcasts — Partly

Per-author and per-link rate limits, bounded storage with priority eviction,
and blocking are implemented. They bound what **one identity** can do through
honest nodes. They do not bound an attacker who creates many identities.

### Fake SOS messages — Partly

Mitigated: nobody can cancel, resolve or alter someone else's SOS; third
party responses never change its status; each identity is limited to three
alerts per ten minutes; senders are labelled verified or unverified.

**Open:** a fabricated emergency from a fresh identity is indistinguishable
from a real one sent by a stranger. Responders must judge. This is a real
safety risk: false alerts can waste scarce rescue effort or lure people to a
location.

### Sybil attacks — Open

Identities cost nothing. An attacker can multiply every per-author limit by
the number of identities created, and can fill relay stores with broadcast
traffic. Only the per-link token bucket and the storage bound limit this.
Possible future work: proof-of-work on envelopes, or priority for traffic
from verified contacts.

### Metadata leakage — Open

Visible to every relay and to passive neighbours with a modified client:
author key, recipient id, message type, size, creation time, and which
neighbour handed over which message. Acknowledgements reveal that a given
message was delivered or read. Announcements link a display name to a key.
Radio-level identifiers are visible to anyone nearby. Public location
shares, SOS alerts and safety statuses with location reveal where the
sender was.

Read receipts can be switched off. There is no cover traffic, no onion
routing and no recipient hiding.

### Device theft — Partly

Private keys are encrypted with an Android Keystore key and excluded from
backups. The message database is plaintext in app-private storage and relies
on the device's lock screen and file encryption. There is no in-app
passcode, no remote wipe and no key revocation: a thief with an unlocked
phone can read stored messages and send messages as the owner until contacts
block that identity.

### Resource exhaustion — Partly

Bounded: frame size (4400 bytes), payload size (4096), frames per link,
messages per author, relay store size, inventory size, diagnostics size,
malformed frames per link, and signature verification happens only after the
cheaper checks. Signature verification in pure Dart is comparatively
expensive; an attacker within radio range using many identities can still
make a phone spend battery verifying. Radio jamming is out of scope.

### Compromised devices — Open

Malware with access to the app's memory or storage can read the identity
seeds and all stored messages and can impersonate the user. There is no
forward secrecy, so recorded past ciphertext addressed to that device
becomes readable too. Nothing in the protocol lets other users detect or
revoke a compromised identity.

## Summary

| Threat | Status |
|---|---|
| Reading private messages in transit | Mitigated |
| Message modification | Mitigated |
| Replay | Mitigated |
| Impersonation of a key | Mitigated |
| Misleading display names | Partly |
| Malicious relays dropping traffic | Open |
| Malicious relays altering routing metadata | Partly |
| Spam from one identity | Mitigated within limits |
| Fake SOS | Partly |
| Sybil attacks | Open |
| Metadata leakage | Open |
| Device theft | Partly |
| Resource exhaustion | Partly |
| Compromised devices | Open |
| Forward secrecy | Not provided |
| Anonymity | Not provided |
