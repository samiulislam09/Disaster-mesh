# DisasterMesh — implementation plan and status

Legend: `[x]` done and verified · `[~]` in progress · `[ ]` not started ·
`[!]` blocked or pending manual verification

## Phase 1 — Foundation

- [x] Verify environment (JDK 17, Node 24, Android SDK 36/37, Docker; Flutter installed to `/Volumes/work/sdks/flutter`)
- [x] Repository structure, git init
- [x] Protocol specification (`protocol/specification.md`)
- [~] Flutter project initialised in `mobile/`
- [~] Simulator project initialised in `simulator/`
- [ ] Architecture documentation
- [x] Task tracking (this file)

## Phase 2 — Core networking

- [ ] Transport abstraction (`MeshTransport`)
- [ ] Simulated transport (tests only)
- [ ] Kotlin Nearby Connections manager (P2P_CLUSTER)
- [ ] MethodChannel / EventChannel bridge
- [ ] Foreground service, boot receiver, permissions per Android version
- [ ] Adaptive discovery scheduling
- [ ] Kotlin unit tests

## Phase 3 — Routing

- [ ] Envelope / frame / payload codecs
- [ ] Drift database, migrations, indexes
- [ ] Inventory, deduplication, tombstones
- [ ] Store-and-forward relay store with bounded eviction
- [ ] Peer sessions: handshake, sync, transfer, retry
- [ ] Delivery and read acknowledgements, ack-based purge
- [ ] Rate limiting and emergency priority
- [ ] Routing tests (direct, multi-hop, ring, hop limit, expiry, partition, store-and-forward, priority, bounded queue, interrupted sync)

## Phase 4 — Security

- [ ] Identity generation, device id, fingerprint, card
- [ ] Key storage (Android Keystore-backed)
- [ ] Peer authentication (challenge-response)
- [ ] Sealed payloads (X25519 + HKDF + XChaCha20-Poly1305)
- [ ] Envelope signatures and validation pipeline
- [ ] Security tests

## Phase 5 — Application features

- [ ] App shell, theme, router, localisation (en, bn)
- [ ] Splash, onboarding, identity creation, permissions
- [ ] Dashboard
- [ ] Conversations, chat, public broadcasts
- [ ] SOS screen, emergency feed
- [ ] Location sharing
- [ ] Safety status
- [ ] Contacts, QR verification
- [ ] Network topology, nearby peers
- [ ] Settings, diagnostics, about and limitations
- [ ] Widget tests

## Phase 6 — Simulator

- [~] Protocol implementation and shared vectors
- [~] Simulation engine, scenarios, metrics
- [~] UI, export
- [~] Tests

## Phase 7 — Final verification

- [ ] `flutter analyze`, `dart format`
- [ ] `flutter test`
- [ ] Android debug APK build
- [ ] Kotlin unit tests
- [ ] Simulator lint, test, build
- [ ] Cross-implementation vector conformance (Dart ⇄ TypeScript)
- [ ] Documentation set, ADRs, README
- [ ] GitHub Actions workflows
- [ ] Final report

## Pending manual verification

- [!] Physical-device acceptance tests A–E (`docs/testing.md`) — no devices attached to the build machine
