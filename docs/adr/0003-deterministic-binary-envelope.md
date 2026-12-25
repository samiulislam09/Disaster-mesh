# 0003 — Fixed binary envelope with a derived message id

Status: accepted

## Context

Signatures need one unambiguous byte representation. Two implementations
(Dart and TypeScript) must agree exactly.

## Decision

A fixed-layout big-endian binary envelope with no optional fields and no
alternative encodings, instead of JSON, CBOR or Protocol Buffers. Payloads
use the same primitive field types and reject trailing bytes.

The message id is not transmitted. It is the first 16 bytes of a SHA-256
hash over the signed body.

Mutable routing data (hop count, age) is carried outside the envelope, in the
link frame.

## Consequences

* There is exactly one encoding of a message, so "deterministic
  serialisation" needs no canonicalisation rules.
* An attacker cannot pick a message id, and therefore cannot suppress a
  message by announcing its id first.
* Adding a field means a new protocol version.
* Relays can alter hop count and age; the effect is bounded and documented
  in the specification, §7.
