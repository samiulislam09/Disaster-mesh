import 'dart:typed_data';

/// Phone-side contract for a link to an external relay device (for example
/// an ESP32 with a LoRa radio, reached over Bluetooth LE or USB serial).
///
/// **Interface only.** No implementation exists and no hardware is
/// supported in this release; see `docs/hardware-roadmap.md`. It is here so
/// that a future `MeshTransport` for such devices has an agreed seam: the
/// transport would wrap one of these and expose the relay as a neighbour.
abstract class ExternalRelayLink {
  /// Short description for diagnostics, e.g. `ESP32 relay over BLE`.
  String get description;

  /// Largest payload the device accepts in one write. Long-range radios
  /// carry far less than a DMP frame; a transport built on this must
  /// fragment or restrict message types accordingly.
  int get maxPayloadBytes;

  /// Whether the device verifies envelope signatures itself or forwards
  /// blindly. A blind forwarder must not be trusted to enforce limits.
  bool get verifiesSignatures;

  Stream<Uint8List> get incoming;

  /// Resolves true when the device accepted the payload for transmission.
  Future<bool> write(Uint8List payload);

  Future<void> close();
}
