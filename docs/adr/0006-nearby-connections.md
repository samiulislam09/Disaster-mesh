# 0006 — Nearby Connections as the first transport

Status: accepted

## Context

Candidates for phone-to-phone links on Android: raw Bluetooth LE GATT,
Wi-Fi Direct, Wi-Fi Aware, and Google Nearby Connections.

## Decision

Nearby Connections with `P2P_CLUSTER`. It handles discovery, connection
set-up and switching between Bluetooth and Wi-Fi, supports several
simultaneous peers, and needs no internet.

## Consequences

* Much less radio code to write and maintain.
* **Depends on Google Play services.** Phones without it are excluded. This
  matters in exactly the markets the project targets and is the main reason
  the transport sits behind an interface.
* No signal strength, distance or link-quality information.
* Behaviour is controlled by a closed component that changes with Play
  services updates.
* Android only.

Alternatives remain possible behind `MeshTransport`: a BLE GATT transport
would remove the Play services dependency at the cost of throughput and a
great deal of device-specific work.
