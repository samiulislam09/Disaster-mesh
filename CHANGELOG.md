# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions
follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

* Android 13+: discovery was refused by Play services because
  `neverForLocation` was not declared.
* Bluetooth being turned on after the mesh started without it could go
  unnoticed (not yet verified on a phone).
* A refused scan was shown as a battery-saving pause.
* Selected icons were almost invisible in both themes.
* The SOS button was announced twice by screen readers.

## [0.1.0] - 2026-12-26

First implementation. Not verified on physical devices.

### Added

* DMP v1 specification, JSON schema for test vectors, shared vectors and 18
  shared routing scenarios.
* Mobile app (Flutter, Android):
  * identity generation, Keystore-backed key storage, contact QR codes and
    fingerprint verification;
  * mesh engine with authenticated handshake, inventory synchronisation,
    multi-hop forwarding, store-and-forward, deduplication, hop limit,
    age-based expiry, rate limits, bounded relay store with priority
    eviction, delivery and read acknowledgements, acknowledgement-based
    purge;
  * end-to-end encrypted private messages, signed public broadcasts;
  * SOS alerts with press-and-hold confirmation, authenticated update and
    cancel, third-party responses;
  * safety statuses, GPS and manual location sharing, coordinate grid;
  * network view with topology diagram, peer list, diagnostics;
  * Nearby Connections transport in Kotlin, foreground service, boot
    receiver, per-version permission handling, adaptive scan scheduling;
  * English and Bengali localisation, dark and light themes;
  * SQLite schema version 2 with migration from version 1.
* Network simulator (React, TypeScript): up to 500 nodes, movement,
  partitions, failures, loss, delay, storage limits, private messages, SOS,
  metrics, routing log, seeded determinism, JSON export, five built-in
  scenarios.
* Documentation: architecture, networking, security, threat model, testing,
  limitations, hardware roadmap, six decision records.
* GitHub Actions for formatting, analysis, tests, Android build, simulator
  build, dependency checks and signed releases.

### Known issues

* Device-to-device communication untested.
* On-device integration test not run.
* Simulator Docker image not built locally.
