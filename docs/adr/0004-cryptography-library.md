# 0004 — Cryptography libraries

Status: accepted, with an open item

## Context

The protocol needs Ed25519, X25519, HKDF-SHA256 and XChaCha20-Poly1305 in
Dart and in TypeScript. The project must not implement primitives itself and
should prefer audited libraries.

## Decision

* Simulator: `@noble/curves`, `@noble/hashes`, `@noble/ciphers`, which have
  published third-party audits.
* Mobile: the `cryptography` package, pure Dart, wrapped in `CryptoSuite`.

libsodium bindings were considered for mobile. They were not chosen for the
first release because they need a native library on every platform including
the test host, which would have made the routing and security tests depend
on a locally installed libsodium.

## Consequences

* All tests run with the same cryptographic code as the app, on any machine.
* The two implementations cross-check each other through shared vectors.
* **Open item.** We know of no published independent audit of the
  `cryptography` package, and pure-Dart arithmetic is not guaranteed to be
  constant time. Verification speed on low-end phones is unmeasured.
  Replacing the backend with libsodium is a change confined to
  `crypto_suite.dart`; the shared vectors would validate it.
