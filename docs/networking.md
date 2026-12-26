# Networking

## Transport: Google Nearby Connections

The production transport is Nearby Connections with the `P2P_CLUSTER`
strategy, implemented in Kotlin (`mobile/android/app/src/main/kotlin/org/disastermesh/app/nearby`).

| Property | Value |
|---|---|
| Radios | Bluetooth (Classic and LE) and Wi-Fi, chosen by Play services |
| Topology | M-to-N; a device can be connected to several others at once |
| Internet | Not required |
| Service id | `org.disastermesh.dmp.v1` |
| Payload type used | `BYTES` only, at most 4400 bytes per DMP frame |
| Signal strength / distance | **Not exposed** by the API; the app shows them as unavailable |

### What Nearby Connections does not do

It connects **neighbours**. It does not forward anything on behalf of other
devices. Multi-hop delivery, store-and-forward, deduplication and
acknowledgements are implemented by DisasterMesh in Dart on top of
single-hop links.

Its link encryption is negotiated with an authentication token that this app
does not show to users, so it is not relied upon for identity. Peers are
authenticated by the DMP handshake and every message carries its own
signature.

### Requirements

* **Google Play services** must be installed and reasonably current. Devices
  without it (for example many phones sold without Google apps) cannot use
  this transport. This is the single largest deployment constraint; see
  [hardware-roadmap.md](hardware-roadmap.md) for alternatives behind the same
  interface.
* **Android 8.0 (API 26) or newer.** Built with compileSdk 37.
* Bluetooth on. Wi-Fi on is strongly recommended: without it connections work
  over Bluetooth only and are slower.

### Permissions by Android version

Implemented and unit tested in `PermissionMatrix.kt`.

| Android | Runtime permissions for the transport | Location switch must be on |
|---|---|---|
| 8 – 11 (API 26–30) | `ACCESS_FINE_LOCATION` | yes |
| 12 – 12L (API 31–32) | `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`, `ACCESS_FINE_LOCATION` | yes |
| 13+ (API 33+) | `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`, `NEARBY_WIFI_DEVICES` | no |

`BLUETOOTH_SCAN` and `NEARBY_WIFI_DEVICES` are declared with
`neverForLocation`. Without it, Play services refused discovery on an Android
14 phone with status 8034 unless location permission was also granted.

`POST_NOTIFICATIONS` is requested from Android 13 for the foreground-service
notification. `CAMERA` is requested only when scanning a contact code.
Location permission is additionally used by the optional location features.

## The transport interface

`MeshTransport` (`mobile/lib/mesh/transport/mesh_transport.dart`):

| Operation | Purpose |
|---|---|
| `startAdvertising` / `stopAdvertising` | Become discoverable |
| `startDiscovery` / `stopDiscovery` | Look for others |
| `connect` / `disconnect` | Open or close a link to an endpoint |
| `send` | Deliver one frame; resolves `true` only when the transport confirmed transfer |
| `payloads` | Incoming frames |
| `discoveryEvents`, `connectionEvents`, `errors`, `statusChanges` | Observation |
| `capabilities` | What the transport can report (payload size, signal metrics, link encryption, simulated or not) |

An implementation must deliver payloads of one endpoint in order. Nothing
else is assumed.

## Discovery and connection policy

Implemented in `MeshEngine`, so it applies to any transport.

* The advertised name is `DM1.<first 8 hex of device id>.<display name>`.
  It is unauthenticated and used only for the rule below.
* **Tie-break.** Two devices usually discover each other at the same moment.
  Only the one with the lower token dials immediately; the other waits
  6 seconds and dials only if no connection arrived. This avoids the
  simultaneous-request failure.
* **Reconnect.** After a failed attempt or a dropped link the engine retries
  with exponential backoff from 2 s to 60 s while the endpoint remains
  discovered.
* **Connection cap.** Six links by default. In practice Bluetooth limits a
  phone to a handful of simultaneous connections; the exact number depends on
  the device and is not something the app can query.
* **One link per identity.** If a second link to the same identity
  authenticates, the older one is closed.

## Battery-conscious scanning

Scanning is the costly part, and on Nearby Connections it also degrades
established links. `DiscoveryScheduler` alternates scan windows with pauses:

* scan window 30 s;
* pause starts at 15 s and doubles while the neighbourhood is unchanged, up
  to 5 minutes when at least one peer is connected, or 45 s when isolated;
* any change (endpoint found, link up or down) resets the pause to 15 s;
* "Scan now" in the Network screen ends the pause.

Advertising stays on while mesh mode is on.

## Handling radio and permission changes

| Event | Behaviour |
|---|---|
| Bluetooth turned off | Native side reports status; UI shows a warning; mesh stays "on" and resumes advertising and discovery when Bluetooth returns |
| Wi-Fi turned off | Informational warning; Bluetooth links continue |
| Location turned off (Android ≤ 12L) | Start is refused with an explanation |
| Permission revoked | Android restarts the process; on restart the missing permission is detected, mesh mode is switched off and the dashboard shows why |
| App in background | Foreground service keeps the engine running |
| Process killed | `START_STICKY` service restart recreates the engine; state is reloaded from SQLite |
| Reboot | `BootReceiver` restarts the service if mesh was on and permissions are intact |
| Link drops mid-transfer | Unconfirmed transfers are not recorded and are offered again |

## Clocks

Message lifetime is tracked as relative age carried from hop to hop, so
devices whose clocks differ by up to 12 hours interoperate. Beyond that a
device's messages are rejected until its clock is corrected; the handshake
records a `clock_mismatch` diagnostic event when two clocks differ by more
than 10 minutes. Details: specification §8.2.
