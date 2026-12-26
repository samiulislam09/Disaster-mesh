# DisasterMesh — implementation plan and status

Legend: `[x]` done and verified by an automated check or a build ·
`[~]` implemented, not verified · `[ ]` not started ·
`[!]` pending manual verification or blocked

Last updated: 2026-12-26

## Phase 1 — Foundation

- [x] Verify environment (JDK 17, Node 24, Android SDK 36/37; Flutter 3.50.4 installed to `/Volumes/work/sdks/flutter`)
- [x] Repository structure, git
- [x] Protocol specification (`protocol/specification.md`)
- [x] Flutter project in `mobile/`
- [x] Simulator project in `simulator/`
- [x] Architecture documentation
- [x] Task tracking (this file)

## Phase 2 — Core networking

- [x] Transport abstraction (`MeshTransport`)
- [x] Simulated transport (imported by tests only)
- [x] Kotlin Nearby Connections manager, P2P_CLUSTER — advertising and discovery start on one phone; **links between phones unverified**
- [x] MethodChannel / EventChannel bridge — works on one phone; payloads unverified
- [x] Foreground service (connectedDevice), boot receiver, process-wide Flutter engine — works on one phone; **reboot unverified**
- [x] Permission handling per Android version (unit tested)
- [x] Adaptive discovery scheduling, tie-break, reconnect backoff
- [x] Kotlin unit tests (15)

## Phase 3 — Routing

- [x] Envelope / frame / payload codecs
- [x] Drift database, schema v2, migration v1 → v2, indexes
- [x] Inventory, deduplication, tombstones
- [x] Store-and-forward relay store with bounded, priority-aware eviction
- [x] Peer sessions: handshake, inventory sync, prioritised transfer, retry
- [x] Delivery and read acknowledgements, acknowledgement-based purge
- [x] Per-link and per-author rate limiting, emergency priority
- [x] Routing tests: direct, multi-hop, ring, hop limit, expiry, clock skew, reconnection, store-and-forward, partition recovery, priority, bounded store, interrupted sync, lost payloads

## Phase 4 — Security

- [x] Identity generation, device id, fingerprint, signed card, QR form
- [x] Key storage through Android Keystore-backed secure storage — identity survives force-stop on one phone
- [x] Peer authentication (challenge-response, reflection and stale-nonce rejection)
- [x] Sealed payloads (X25519 + HKDF-SHA256 + XChaCha20-Poly1305)
- [x] Envelope signatures and ordered validation
- [x] Security tests (29)
- [x] Release build without `INTERNET` permission (checked on the built APK)

## Phase 5 — Application features

- [x] App shell, theme (dark and light), router, localisation (en, bn; 370 strings)
- [x] Splash, onboarding, identity creation, permissions
- [x] Dashboard with real metrics
- [x] Conversations, search, chat, public broadcasts, retry, delete, mute, block
- [x] SOS screen with hold-to-send and dialog confirmation; emergency feed and detail; author update/cancel; responses
- [x] Location: GPS, manual entry, copy, share, coordinate grid, offline-map interface
- [x] Safety status broadcast and feed
- [x] Contacts, QR scan, paste, fingerprint verification
- [x] Network overview, topology diagram, nearby peers
- [x] Settings, diagnostics, about and limitations
- [x] Widget tests (11)
- [~] Camera QR scanning, GPS — implemented against plugins, never run on a device

## Phase 6 — Simulator

- [x] DMP v1 in TypeScript, shared vectors and schema
- [x] Deterministic discrete-event engine, five scenarios, metrics, export
- [x] Canvas UI: nodes, links, movement, partitions, failures, inspector, log
- [x] Tests (169)
- [!] Docker image: Dockerfile written, **not built locally** (CI job builds it)

## Phase 7 — Final verification

- [x] `flutter analyze` — no issues
- [x] `dart format` check
- [x] `flutter test` — 188 passed
- [x] Debug APK build
- [x] Release APK build (debug-signed)
- [x] Kotlin unit tests — 15 passed
- [x] Simulator lint, typecheck, format, tests, production build
- [x] Cross-implementation conformance: vectors (byte-exact) and 18 routing scenarios
- [x] Documentation set, ADRs, README
- [x] GitHub Actions workflows — written; **not executed** (no remote repository yet)
- [x] Final report

## Pending manual verification

- [!] Physical-device acceptance tests A–E (`docs/testing.md`) — need two or three phones; one-phone check done 2026-12-26
- [!] `mobile/integration_test/app_test.dart` on a device or emulator
- [!] Background behaviour across manufacturers (battery restrictions, boot restart)
- [!] Signature-verification speed and battery use on low-end phones
- [!] Simulator Docker image build
- [!] First run of the CI workflows

## Known follow-ups

- Replace pure-Dart cryptography backend or obtain evidence about its timing behaviour (ADR 0004)
- Transport that does not need Google Play services
- In-app passcode and encrypted message storage
- Screenshots for the README once the app has run on a device
