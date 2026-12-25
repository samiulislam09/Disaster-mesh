# Hardware roadmap

Nothing in this document is implemented. The first release contains software
for Android phones only. This describes how hardware could be added later
and what would have to be true first.

## Why hardware

Phones reach tens of metres and need Google Play services for the current
transport. Fixed relays with long-range radios could bridge clusters of
phones that never come near each other, and could run from a small solar
panel when the grid is down.

## Where it plugs in

```mermaid
flowchart LR
  subgraph phone["Android phone"]
    engine["MeshEngine"]
    nearby["NearbyTransport"]
    bridge["RelayLinkTransport (future)"]
    engine --- nearby
    engine --- bridge
  end
  bridge -- "BLE or USB serial" --> esp["ESP32 relay"]
  esp -- "LoRa" --> esp2["ESP32 relay"]
  esp2 -- "BLE" --> phone2["Another phone"]
  esp --- gw["Gateway (future):\nMeshtastic / coordination server"]
```

Two extension points exist in the code today:

* **`MeshTransport`** (`mobile/lib/mesh/transport/mesh_transport.dart`). The
  engine only needs ordered byte payloads between neighbours. A second
  transport can run next to Nearby Connections; the engine does not care
  which link a peer arrived on.
* **`ExternalRelayLink`** (`mobile/lib/mesh/transport/external_relay.dart`).
  An interface-only sketch of the phone side of a link to a relay device.
  It has no implementation.
* **`OfflineMapProvider`** (`mobile/lib/features/location/offline_map.dart`)
  for map packages; only the coordinate grid exists.

## Candidate components

| Component | Role | Open questions |
|---|---|---|
| ESP32 relay | Store-and-forward node that speaks DMP over BLE to phones | Ed25519 verification cost and flash wear on a microcontroller; whether it verifies or only forwards |
| LoRa module (for example SX1262) | Long-range, low-rate link between relays | A DMP envelope is up to about 4.2 kB; LoRa frames carry roughly 50–250 bytes. Needs fragmentation, and airtime limits make anything but SOS and short text impractical |
| Meshtastic-compatible gateway | Carry a compact SOS summary into an existing Meshtastic mesh | Protocols differ; this would be a lossy, one-way translation, and DMP signatures cannot be verified on the Meshtastic side |
| Solar relay station | Enclosure, battery, panel, mast | Power budget, weatherproofing, theft, who maintains it |
| Local coordination server | A laptop or single-board computer at a shelter that runs a DMP node with a larger store and a dashboard | Must remain optional; the mesh must not depend on it |
| Offline map packages | Pre-downloaded tiles for a district | Licensing of map data, storage size, update channel |

## A compact profile would be needed

DMP v1 was sized for Bluetooth and Wi-Fi links. A LoRa profile would need,
at least: fragmentation and reassembly, a much smaller SOS encoding, strict
airtime budgeting per node, and a rule for which message types may cross a
low-rate link at all (probably SOS, SOS cancel, safety status and
acknowledgements only). That is a protocol revision, not a configuration
change.

## Regulatory considerations

Radio transmission is regulated, and the rules differ by country.

* **Bangladesh.** Use of radio spectrum is regulated by the Bangladesh
  Telecommunication Regulatory Commission (BTRC). Whether a particular LoRa
  band, power level and duty cycle may be used without an individual licence
  must be confirmed with BTRC's current frequency allocation and
  short-range-device rules **before** any transmitter is deployed. This
  project has not obtained such confirmation and makes no claim about what
  is permitted.
* **Elsewhere.** Typical licence-exempt sub-GHz bands are 863–870 MHz in
  much of Europe (with duty-cycle limits), 902–928 MHz in the United States
  (FCC Part 15), and other allocations in other regions. Limits on power,
  duty cycle and antenna gain apply. Devices generally need type approval.
* **Importing and installing** radio equipment may itself require approval.
* **Encryption** over amateur-radio bands is prohibited in most countries;
  DMP private messages must not be carried on amateur allocations.
* Fixed outdoor installations raise questions of site permission, electrical
  safety and lightning protection.

Anyone building hardware on this design is responsible for compliance where
they operate.

## Preconditions before starting hardware work

1. The phone-to-phone acceptance tests in [testing.md](testing.md) pass.
2. Real hardware is on the bench; nothing is specified against imagined
   devices.
3. The regulatory position for the target country and band is documented.
4. A compact protocol profile is specified and has test vectors.
