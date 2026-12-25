# DisasterMesh

Offline-first emergency messaging between nearby Android phones. Messages
hop from phone to phone over Bluetooth and Wi-Fi, without internet, SIM card,
account or server.

> **Emergency-use disclaimer.** DisasterMesh is experimental software. It is
> not a rescue system and not a replacement for official emergency
> communication. Delivery is never guaranteed, and police, fire service and
> ambulance are not notified by anything this app does. Communication
> between physical devices has **not yet been verified**; see
> [Status](#status).

## The problem

Floods, cyclones and earthquakes take down mobile networks exactly when
people need them. So do deliberate shutdowns. Phones still have working
radios that reach the next phone. DisasterMesh uses those radios to pass
messages along a chain of phones, and to carry them physically when no chain
exists: a phone that walks from one group to another delivers what it holds.

The first target is Bangladesh; the app is in English and Bengali and
nothing in it is country-specific.

## Status

| | |
|---|---|
| Mobile app compiles, debug APK builds | yes |
| Routing, security, persistence, UI tests | 188 Dart tests and 15 Kotlin tests pass |
| Simulator | runs; 169 tests pass |
| Dart and TypeScript implementations agree byte for byte | yes, on shared vectors and 18 shared routing scenarios |
| Two real phones exchanging a message | **not tested** |
| Independent security audit | **none** |

The routing engine is tested with real cryptography and a real database, but
with an in-memory link in place of radios. The Nearby Connections
integration compiles and its logic is unit tested; whether it behaves on
actual phones is unknown until the [acceptance tests](docs/testing.md#physical-device-acceptance-tests)
are run. Treat everything radio-related as unverified.

## Features

* **Multi-hop delivery.** A reaches D through B and C without ever being in
  range of D.
* **Store-and-forward.** Relays keep messages and hand them over at a later
  encounter, hours later if need be.
* **Private messages**, end-to-end encrypted. Relays cannot read them.
* **Public nearby broadcasts**, signed and clearly labelled as public.
* **SOS alerts** in nine categories with optional position, sent with
  press-and-hold, prioritised over other traffic, and updatable or
  cancellable only by their author.
* **Safety statuses** ("I am safe", "I am injured", …) with a chosen expiry.
* **Location sharing** from GPS without internet, or typed in by hand. Sent
  only when you press share.
* **Offline identities.** Keys are generated on the phone. Contacts are
  verified by scanning a QR code in person or comparing fingerprints;
  everything else is labelled unverified.
* **Honest delivery states.** Queued → handed to a peer → delivered (only on
  a signed acknowledgement from the recipient) → read.
* **Network view** with a topology diagram that separates observed links
  from inferred ones.
* **Background operation** through an Android foreground service, with
  battery-conscious scan scheduling.
* **Browser simulator** for networks of up to 500 nodes.

## Architecture

```mermaid
flowchart TB
  ui["Flutter UI · Riverpod · GoRouter · en/bn"] --> svc["App services"]
  svc --> engine["MeshEngine (pure Dart)\nhandshake · sync · validation\nstore-and-forward · acknowledgements"]
  engine --> proto["DMP v1 codecs · Ed25519 · X25519 · XChaCha20-Poly1305"]
  engine --> db[("SQLite (Drift)")]
  engine --> t{{"MeshTransport interface"}}
  t --> nearby["NearbyTransport"] --> kotlin["Kotlin: Nearby Connections P2P_CLUSTER\nforeground service · boot receiver"]
  t -. tests only .-> sim["SimulatedTransport"]
  spec["protocol/ — specification, test vectors, scenarios"] -.-> proto
  spec -.-> simulator["simulator/ — React + TypeScript model"]
```

The engine knows nothing about Android or radios; it talks to an interface.
That is what allows it to be tested without phones and what would let other
transports be added. More in [docs/architecture.md](docs/architecture.md).

## Technology

| Area | Stack |
|---|---|
| Mobile | Flutter 3.50, Dart 3.14, Material 3, Riverpod, GoRouter, Drift (SQLite) |
| Native | Kotlin, Nearby Connections, coroutines, StateFlow, foreground service |
| Cryptography | Ed25519, X25519, HKDF-SHA256, XChaCha20-Poly1305 via `cryptography` (Dart) and `@noble/*` (TypeScript) |
| Simulator | React 19, TypeScript, Vite, Tailwind CSS, Canvas, Vitest |
| CI | GitHub Actions |

## Repository layout

```
mobile/      Flutter app (lib/, android/, test/, integration_test/)
simulator/   Browser simulator (src/, tests/, results/)
protocol/    DMP v1 specification, JSON schema, shared vectors and scenarios
docs/        Architecture, networking, security, threat model, testing, limitations, ADRs
scripts/     verify.sh, build-apk.sh, regenerate-vectors.sh
```

## Requirements

**To run the app:** Android 8.0 (API 26) or newer with up-to-date Google Play
services, Bluetooth, and preferably Wi-Fi switched on. No internet.

**To build:** Flutter 3.50 (stable), JDK 17, Android SDK with platform 37 and
build-tools 35 or newer. For the simulator: Node 24 and npm.

## Build and run the mobile app

```bash
cd mobile
flutter pub get
flutter gen-l10n
dart run build_runner build      # Drift database code

flutter run                      # on a connected Android device
flutter build apk --debug        # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release      # see signing note below
```

Release signing reads `DISASTERMESH_KEYSTORE`, `DISASTERMESH_KEYSTORE_PASSWORD`,
`DISASTERMESH_KEY_ALIAS` and `DISASTERMESH_KEY_PASSWORD` from the
environment. Without them a release build is signed with the debug key and
must not be distributed. No key material is stored in this repository.

Two phones are the minimum to see anything happen. An emulator cannot use
Bluetooth to reach another device.

## Run the simulator

```bash
cd simulator
npm ci
npm run dev          # http://localhost:5173
npm test             # protocol, conformance and engine tests
npm run scenarios    # headless runs → simulator/results/
```

Or with Docker: `docker build -t disastermesh-simulator simulator && docker run -p 8080:80 disastermesh-simulator`
(the image has not been built on the development machine; CI builds it).

The simulator is a model of protocol and routing behaviour. Range, delay and
loss are numbers you choose; its output is not a measurement of Bluetooth or
Wi-Fi.

## Protocol overview

DMP (DisasterMesh Protocol) v1 is specified in
[protocol/specification.md](protocol/specification.md).

* A message is a fixed-layout binary **envelope** signed with Ed25519. Its
  id is a hash of the signed bytes.
* Twelve message types: direct message, public broadcast, SOS alert, update
  and cancel, location share, delivery and read acknowledgement, peer
  announcement, sync request and response, safety status.
* Neighbours authenticate with a signed challenge-response, exchange
  **inventories** of message ids, and transfer only what the other side has
  never seen, highest priority first.
* Routing is controlled epidemic: hop limit, expiry by relative age, rate
  limits per link and per author, bounded storage, and purge on
  acknowledgement.
* Hop count and age travel outside the signature so relays can update them;
  the specification states what a malicious relay can do with that.

## Security design

| | |
|---|---|
| Identity | Ed25519 + X25519 keys generated on the device; id derived from the public key |
| Private messages | Ephemeral X25519 → HKDF-SHA256 → XChaCha20-Poly1305, bound to the signed envelope header |
| Authenticity | Every message signed; peers authenticated per link |
| Replay | Hash-derived ids, tombstones, expiry |
| Key storage | Encrypted with an Android Keystore key; excluded from backups |
| Abuse limits | Per-link and per-author rate limits, bounded storage, blocking |

**Not provided:** forward secrecy, anonymity, Sybil resistance, proof that an
SOS is genuine, encrypted message storage on the device, or an independent
audit. Read [docs/security.md](docs/security.md) and
[docs/threat-model.md](docs/threat-model.md) before relying on it.

## Testing

```bash
scripts/verify.sh        # everything: format, analysis, tests, builds
```

Details, recorded results and the manual three-phone acceptance procedure:
[docs/testing.md](docs/testing.md).

## Known limitations

* Not verified on physical devices.
* Works only where other people nearby run the app; range per hop is short.
* Android only, and only with Google Play services.
* Android and phone manufacturers may stop it in the background.
* Epidemic routing does not scale to large, dense networks.
* No forward secrecy, no anonymity, no audit.

Full list: [docs/limitations.md](docs/limitations.md).

## How it compares

DisasterMesh is one of several projects for communication without
infrastructure, and it is neither the first nor the most mature. The table
reflects our reading of each project's public documentation; check the
linked sources, because all of them evolve.

| | DisasterMesh | [Briar](https://briarproject.org) | [Bridgefy](https://bridgefy.me) | [Meshtastic](https://meshtastic.org) | [Reticulum](https://reticulum.network) |
|---|---|---|---|---|---|
| Kind | Android app | Android app | App and commercial SDK | Firmware for LoRa devices, with companion apps | Networking stack with several apps |
| Extra hardware | No | No | No | Yes, a LoRa radio | Optional; runs over many link types |
| Links | Bluetooth, Wi-Fi (via Nearby Connections) | Bluetooth, Wi-Fi, Tor | Bluetooth | LoRa; phone connects by Bluetooth or Wi-Fi | LoRa, packet radio, serial, TCP/IP and others |
| Source | Open, Apache 2.0 | Open, GPL | Closed | Open, GPL | Open; see its licence |
| Relaying through strangers' devices | Yes | Messages sync between contacts | Yes | Yes, between radios | Yes, through transport nodes |
| Maturity | Experimental, untested on devices | Years in production, independently audited | Widely installed; academic analyses found serious flaws in earlier versions | Large active community | Active, used in the field |
| Needs Google Play services | Yes | No | No | No | No |

If you need something that works today, look at those projects first.
DisasterMesh explores a narrower question: emergency-specific messaging
(SOS, safety status, location) on ordinary phones, with a protocol small
enough to specify, simulate and test completely.

## Roadmap

1. Run and record the physical-device acceptance tests; fix what they find.
2. Measure battery use and signature-verification cost on low-end phones.
3. A transport without Google Play services (Bluetooth LE GATT).
4. In-app passcode and encrypted message storage.
5. Smarter replication than plain epidemic.
6. Independent security review.
7. Hardware relays and a compact long-range profile — see
   [docs/hardware-roadmap.md](docs/hardware-roadmap.md).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Reports from people who run the
device tests are the most useful contribution right now. Security issues:
[SECURITY.md](SECURITY.md).

## License

[Apache License 2.0](LICENSE).
