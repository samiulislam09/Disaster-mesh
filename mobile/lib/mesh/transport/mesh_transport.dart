import 'dart:typed_data';

/// What a transport can and cannot tell the mesh engine. The UI shows
/// unavailable metrics as unavailable instead of inventing values.
class TransportCapabilities {
  const TransportCapabilities({
    required this.name,
    required this.maxPayloadBytes,
    required this.providesSignalStrength,
    required this.providesDistance,
    required this.encryptsLink,
    required this.isSimulated,
  });

  final String name;
  final int maxPayloadBytes;
  final bool providesSignalStrength;
  final bool providesDistance;

  /// Whether the transport itself encrypts traffic between neighbours.
  final bool encryptsLink;

  /// True only for the in-memory test transport.
  final bool isSimulated;
}

sealed class DiscoveryEvent {
  const DiscoveryEvent(this.endpointId);
  final String endpointId;
}

class EndpointFound extends DiscoveryEvent {
  const EndpointFound(super.endpointId, this.advertisedName);

  /// Name the remote device advertises. Unauthenticated.
  final String advertisedName;
}

class EndpointLost extends DiscoveryEvent {
  const EndpointLost(super.endpointId);
}

sealed class ConnectionEvent {
  const ConnectionEvent(this.endpointId);
  final String endpointId;
}

class EndpointConnected extends ConnectionEvent {
  const EndpointConnected(super.endpointId, {required this.incoming});
  final bool incoming;
}

class EndpointDisconnected extends ConnectionEvent {
  const EndpointDisconnected(super.endpointId);
}

class EndpointConnectionFailed extends ConnectionEvent {
  const EndpointConnectionFailed(super.endpointId, this.reason);
  final String reason;
}

class IncomingPayload {
  const IncomingPayload(this.endpointId, this.bytes);
  final String endpointId;
  final Uint8List bytes;
}

enum TransportErrorKind {
  permissionDenied,
  bluetoothDisabled,
  wifiDisabled,
  locationDisabled,
  playServicesUnavailable,
  advertisingFailed,
  discoveryFailed,
  connectionFailed,
  sendFailed,
  unknown,
}

class TransportError {
  const TransportError(this.kind, this.message, {this.endpointId});
  final TransportErrorKind kind;
  final String message;
  final String? endpointId;

  @override
  String toString() => 'TransportError(${kind.name}: $message)';
}

class TransportStatus {
  const TransportStatus({
    this.advertising = false,
    this.discovering = false,
    this.available = true,
    this.detail = '',
  });

  final bool advertising;
  final bool discovering;

  /// False when the radios or permissions the transport needs are missing.
  final bool available;
  final String detail;

  TransportStatus copyWith({bool? advertising, bool? discovering, bool? available, String? detail}) =>
      TransportStatus(
        advertising: advertising ?? this.advertising,
        discovering: discovering ?? this.discovering,
        available: available ?? this.available,
        detail: detail ?? this.detail,
      );
}

/// Link transport used by the mesh engine. The engine knows nothing about
/// Bluetooth, Wi-Fi or Nearby Connections; an implementation only has to move
/// opaque byte payloads between neighbouring endpoints, in order per endpoint.
///
/// Implementations: `NearbyTransport` (Android Nearby Connections, production)
/// and `SimulatedTransport` (in-memory, tests only). Future transports such as
/// a LoRa or ESP32 bridge implement the same interface.
abstract class MeshTransport {
  TransportCapabilities get capabilities;

  Stream<DiscoveryEvent> get discoveryEvents;
  Stream<ConnectionEvent> get connectionEvents;
  Stream<IncomingPayload> get payloads;
  Stream<TransportError> get errors;
  Stream<TransportStatus> get statusChanges;
  TransportStatus get status;

  Future<void> startAdvertising(String localName);
  Future<void> stopAdvertising();
  Future<void> startDiscovery();
  Future<void> stopDiscovery();

  Future<void> connect(String endpointId);
  Future<void> disconnect(String endpointId);

  /// Completes with true once the transport confirmed the payload reached the
  /// neighbouring endpoint, false otherwise. A true result is a link-level
  /// confirmation only; it says nothing about the final recipient.
  Future<bool> send(String endpointId, Uint8List payload);

  Future<void> dispose();
}
