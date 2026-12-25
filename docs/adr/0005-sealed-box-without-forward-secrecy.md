# 0005 — Ephemeral-static sealed messages, no ratchet

Status: accepted

## Context

A private message may be written while the recipient is unreachable and may
arrive hours later through strangers' phones. There is no server to hold
prekeys and no reliable ordered channel between the two parties.

## Decision

Each private message is sealed independently: a fresh ephemeral X25519 key,
the recipient's long-term X25519 key, HKDF-SHA256 and XChaCha20-Poly1305 with
the envelope header as associated data. The envelope signature authenticates
the author.

A Double Ratchet (as in Signal) was not adopted: it needs either an
interactive handshake or a prekey distribution point, and it tolerates
message loss and reordering only within limits that a store-and-forward mesh
routinely exceeds.

## Consequences

* Any message can be decrypted on its own, in any order, with any others
  lost.
* **No forward secrecy.** If a recipient's long-term key leaks, all recorded
  messages to that recipient can be read. This is stated in the app and the
  documentation.
* No deniability: messages are signed.
* A future version could add optional ratcheting between contacts who are
  frequently in direct range.
