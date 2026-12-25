# Architecture

DisasterMesh has three parts that share one protocol definition.

| Part | Location | Purpose |
|---|---|---|
| Protocol | `protocol/` | DMP v1 specification, shared test vectors, shared routing scenarios |
| Mobile app | `mobile/` | Flutter application with a Kotlin Nearby Connections transport |
| Simulator | `simulator/` | Browser model of the same protocol for networks you cannot build with phones |

There is no server. Nothing in the mobile app opens an internet connection,
and the release manifest does not request the `INTERNET` permission.

## Layers of the mobile app

```mermaid
flowchart TB
  subgraph UI["Flutter UI (lib/features, lib/app)"]
    screens["18 screens · Riverpod · GoRouter · en/bn"]
  end
  subgraph Services["Application services (lib/core/services)"]
    mc["MeshController"]
    ic["IdentityController"]
    sc["SettingsController"]
    q["Reactive read models"]
  end
  subgraph Engine["Mesh engine (lib/mesh/routing) — pure Dart"]
    me["MeshEngine\nhandshake · sync · validation\nstore-and-forward · acks"]
    rl["Rate limiters"]
    ds["DiscoveryScheduler"]
  end
  subgraph Protocol["Protocol (lib/mesh/protocol, lib/security)"]
    codec["Envelope / frame / payload codecs"]
    crypto["CryptoSuite · SealedBox · Identity"]
  end
  subgraph Storage["Persistence"]
    store["MeshStore"]
    db[("SQLite via Drift")]
    ks["KeyStore\n(Android Keystore-backed)"]
  end
  subgraph Transport["MeshTransport interface"]
    nt["NearbyTransport"]
    st["SimulatedTransport\n(tests only)"]
  end
  subgraph Native["Android (Kotlin)"]
    nb["NearbyBridge\nMethodChannel + EventChannel"]
    nm["NearbyManager\nNearby Connections P2P_CLUSTER"]
    fs["MeshForegroundService"]
    br["BootReceiver"]
  end
  screens --> Services
  q --> db
  mc --> me
  ic --> ks
  me --> codec
  me --> crypto
  me --> store --> db
  me --> Transport
  nt --> nb --> nm
  fs -. keeps process alive .-> me
  br --> fs
```

### Dependency rule

Dependencies point downwards only.

* `lib/mesh/protocol` and `lib/security` depend on nothing but the
  `cryptography` package. They contain no Flutter imports.
* `lib/mesh/routing` depends on the protocol, on `MeshStore` and on the
  `MeshTransport` **interface**. It does not know Nearby Connections, Android,
  Bluetooth or Wi-Fi exist.
* `lib/mesh/transport/nearby_transport.dart` is the only Dart file that talks
  to the platform channel.
* Screens never touch the engine's internals; they call `MeshEngine`'s public
  methods and watch database queries.

This is what makes it possible to run the real engine, real cryptography and
real SQLite in unit tests, connected by an in-memory transport, and what will
let another transport (LoRa bridge, Wi-Fi Aware, a wired link) be added by
implementing one interface.

### Production never uses the simulated transport

`transportProvider`, `databaseProvider`, `keyStoreProvider` and
`meshPlatformProvider` have **no default**. They throw unless bound.
`lib/app/bootstrap.dart` binds the production implementations, and neither it
nor `main.dart` imports `simulated_transport.dart`. A build that forgot to
bind a transport fails at start-up instead of silently simulating.

## Life of a private message

```mermaid
sequenceDiagram
  participant A as Phone A (author)
  participant B as Phone B (relay)
  participant C as Phone C (recipient)
  Note over A: seal text to C's X25519 key,<br/>sign envelope, store (QUEUED)
  A->>B: HELLO / AUTH (both ways)
  A->>B: SYNC_REQUEST [id]
  B->>A: SYNC_RESPONSE [id]  (never seen)
  A->>B: ENVELOPE hop=0
  Note over A: transport confirmed → FORWARDED
  Note over B: validate, cannot decrypt,<br/>store for relay
  B->>C: HELLO / AUTH, SYNC_REQUEST [id]
  C->>B: SYNC_RESPONSE [id]
  B->>C: ENVELOPE hop=1
  Note over C: validate, decrypt, show,<br/>create DELIVERY_ACK
  C->>B: ENVELOPE (DELIVERY_ACK)
  Note over B: ack signed by C for a message to C<br/>→ drop stored copy
  B->>A: ENVELOPE (DELIVERY_ACK)
  Note over A: ack signed by the recipient → DELIVERED
```

A and C never need to be in range of each other, and the three steps can be
hours apart: B keeps the message in its relay store until it expires.

## Routing: controlled epidemic

DMP v1 uses epidemic (flooding) routing with the controls below. There is no
route discovery and no routing table; that is a deliberate choice for
networks whose topology changes faster than a route could be learned
([ADR 0002](adr/0002-controlled-epidemic-routing.md)).

| Control | Mechanism |
|---|---|
| No uncontrolled flooding | Peers exchange inventories and transfer only what the other side has never seen |
| Deduplication | Inventory of accepted message ids, kept as tombstones after the body is gone |
| Hop limit | Signed `maxHops` in the envelope, `hopCount` in the link frame |
| Expiry | Relative age carried hop by hop, capped by the signed `expiresAt` |
| Rate limits | Token bucket per link; sliding windows per author and message class |
| Bounded storage | Relay store limited by count and bytes; eviction lowest priority first |
| Priority | EMERGENCY > HIGH > NORMAL > LOW for both offers and transfers |
| Retry | Nothing is recorded for unconfirmed transfers; they are offered again |
| Purge | A recipient's signed acknowledgement lets relays drop the message |

## Background operation

```mermaid
flowchart LR
  boot["BOOT_COMPLETED"] --> br["BootReceiver"]
  br -->|mesh was on and permissions granted| svc
  ui["User: Start mesh"] --> svc["MeshForegroundService\n(connectedDevice)"]
  svc --> rt["MeshRuntime\n(process-wide FlutterEngine)"]
  rt --> dart["Dart main() → bootstrap()\n→ MeshController.restore()"]
  dart --> eng["MeshEngine.start()"]
  act["MainActivity"] -. attaches to the same engine .-> rt
```

The Flutter engine belongs to the process (`MeshRuntime`), not to the
activity. The foreground service keeps the process alive, so the Dart mesh
engine keeps running when the UI is closed. After a reboot or a process kill
the service creates the engine without any UI, `main()` runs, and
`bootstrap()` resumes the mesh if the persisted setting says it was on.

What this does not achieve is described in [limitations.md](limitations.md).

## Persistence

SQLite through Drift, schema version 2 (`lib/database/tables.dart`).

| Table | Content |
|---|---|
| `identity_meta` | Public keys and display name of this device (never private keys) |
| `contacts` | Identities the user saved; verified, blocked, muted flags |
| `peers` | Every identity heard of: direct or via relayed announcements |
| `conversations`, `messages` | User-visible chats |
| `message_inventory` | Every accepted message id; body present while relayable |
| `forwarding_history` | Which peer is known to hold which message |
| `delivery_acks` | Authenticated acknowledgements received |
| `emergency_alerts`, `emergency_responses` | SOS state and third-party responses |
| `safety_statuses` | Newest status per sender |
| `network_events` | Bounded diagnostic log without content |
| `app_settings` | Key-value settings |

A received message and everything it causes (inventory row, chat row, status
change) are written in one transaction. WAL journaling is enabled so a kill
during a write does not corrupt the file. A periodic sweep expires bodies,
purges tombstones and trims bounded tables.

## Decisions

Architectural decision records are in [`docs/adr`](adr/).
