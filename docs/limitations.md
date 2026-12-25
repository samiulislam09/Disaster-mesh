# Limitations

DisasterMesh is experimental. It is not a rescue system and does not replace
official emergency communication.

## Not verified on real devices

The automated tests run the real routing engine, cryptography and database,
but with an in-memory transport instead of radios. **No test in this
repository has exercised two physical phones.** The Kotlin Nearby Connections
integration compiles and its pure logic is unit tested; its behaviour on
actual hardware is unverified until the acceptance tests in
[testing.md](testing.md) have been performed and recorded.

## Reach and delivery

* A message moves only when two phones running the app are within radio
  range of each other. With few users, nothing is delivered.
* Range between two phones is that of Bluetooth and Wi-Fi: typically tens of
  metres, much less through walls. The app cannot measure or display it.
* Delivery is never guaranteed and may take hours. "Handed to a peer" means
  one nearby phone took the message, nothing more.
* A message crosses at most 16 relays (10 by default) and lives at most 72
  hours (24 by default for private messages).
* A reply to someone needs their encryption key, which arrives with their
  contact code, a direct connection, or an announcement that travels at most
  4 relays.
* Official emergency services are not contacted in any way.

## Platform

* Android 8.0 or newer only. No iOS version.
* Requires Google Play services (Nearby Connections).
* Android may stop background work. The foreground service makes this less
  likely but cannot prevent it. Several manufacturers apply additional
  battery restrictions that kill background apps; the user must exempt the
  app manually, and the procedure differs per brand.
* After a reboot, mesh mode resumes only if it was on and the permissions
  are still granted. Android may delay or refuse the restart.
* A phone holds only a handful of simultaneous Bluetooth links, which limits
  how dense a cluster can be.
* Running the radios continuously uses noticeable battery.

## Transport metrics

Nearby Connections reports neither signal strength nor distance. The app
shows these as unavailable. "Relays away" figures are derived from relayed
announcements and may be stale; the topology diagram is schematic and does
not show physical positions.

## Routing

* Epidemic routing spends bandwidth and storage on copies. In dense networks
  a share of transfers is redundant: the simulator's 500-node run recorded
  34,338 duplicate rejections against 70,247 forwarding operations
  (`simulator/results/README.md`).
* There is no congestion feedback between nodes beyond per-link rate limits.
* Clocks more than 12 hours wrong prevent communication until corrected.

## Security

See [security.md](security.md) and [threat-model.md](threat-model.md). In
short: no forward secrecy, no anonymity, no Sybil resistance, no way to prove
an SOS is genuine, plaintext message storage on the device, and no
independent audit.

## Location

* A first GPS fix without network assistance can take minutes and needs open
  sky. If no fix is available the app says so; it never substitutes a guess.
* No map tiles are included; positions are shown as coordinates and on a
  plain grid.

## Simulator

The simulator models the protocol and routing logic. Its delay, range and
loss are parameters the user sets. Its results say nothing about real
Bluetooth or Wi-Fi performance.

## Known gaps in this release

* No group chats, attachments, voice or images.
* No message editing or remote deletion.
* No key backup, rotation or multi-device identity.
* Integration tests on a device (`mobile/integration_test`) exist but have
  not been run.
* The simulator's Docker image has not been built on the development machine.
