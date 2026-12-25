import 'dart:async';

import 'package:flutter/services.dart';

import 'mesh_transport.dart';

/// Snapshot of what the device currently allows the transport to do.
class TransportEnvironment {
  const TransportEnvironment({
    required this.sdkInt,
    required this.requiredPermissions,
    required this.missingPermissions,
    required this.needsNotificationPermission,
    required this.needsLocationServiceEnabled,
    required this.playServicesAvailable,
    required this.manufacturer,
    required this.model,
  });

  final int sdkInt;
  final List<String> requiredPermissions;
  final List<String> missingPermissions;
  final bool needsNotificationPermission;
  final bool needsLocationServiceEnabled;
  final bool playServicesAvailable;
  final String manufacturer;
  final String model;
}

/// Radio and permission state reported by the native side.
class RadioState {
  const RadioState({
    this.bluetoothEnabled = true,
    this.wifiEnabled = true,
    this.locationEnabled = true,
    this.missingPermissions = const [],
  });

  final bool bluetoothEnabled;
  final bool wifiEnabled;
  final bool locationEnabled;
  final List<String> missingPermissions;
}

/// Low-level access to the native `disastermesh/nearby` channels. Shared by
/// [NearbyTransport] and the platform service controller.
class NearbyChannel {
  NearbyChannel() {
    _subscription = _events.receiveBroadcastStream().listen((Object? event) {
      if (event is Map) _controller.add(event.cast<String, Object?>());
    }, onError: (Object _) {});
  }

  static const MethodChannel _methods = MethodChannel('disastermesh/nearby');
  static const EventChannel _events = EventChannel('disastermesh/nearby/events');

  final _controller = StreamController<Map<String, Object?>>.broadcast();
  late final StreamSubscription<Object?> _subscription;

  Stream<Map<String, Object?>> get events => _controller.stream;

  Future<T?> invoke<T>(String method, [Map<String, Object?>? arguments]) =>
      _methods.invokeMethod<T>(method, arguments);

  Future<void> dispose() async {
    await _subscription.cancel();
    await _controller.close();
  }
}

/// Production link transport: Google Nearby Connections (P2P_CLUSTER) over
/// Bluetooth and Wi-Fi, implemented in Kotlin (`NearbyManager`).
class NearbyTransport implements MeshTransport {
  NearbyTransport(this._channel) {
    _subscription = _channel.events.listen(_onEvent);
  }

  final NearbyChannel _channel;
  late final StreamSubscription<Map<String, Object?>> _subscription;

  final _discovery = StreamController<DiscoveryEvent>.broadcast();
  final _connections = StreamController<ConnectionEvent>.broadcast();
  final _payloads = StreamController<IncomingPayload>.broadcast();
  final _errors = StreamController<TransportError>.broadcast();
  final _statusChanges = StreamController<TransportStatus>.broadcast();
  final _radio = StreamController<RadioState>.broadcast();
  TransportStatus _status = const TransportStatus();
  RadioState _radioState = const RadioState();

  @override
  TransportCapabilities get capabilities => const TransportCapabilities(
    name: 'Nearby Connections (Bluetooth + Wi-Fi)',
    maxPayloadBytes: 32768,
    // Nearby Connections exposes neither RSSI nor distance.
    providesSignalStrength: false,
    providesDistance: false,
    encryptsLink: true,
    isSimulated: false,
  );

  @override
  Stream<DiscoveryEvent> get discoveryEvents => _discovery.stream;
  @override
  Stream<ConnectionEvent> get connectionEvents => _connections.stream;
  @override
  Stream<IncomingPayload> get payloads => _payloads.stream;
  @override
  Stream<TransportError> get errors => _errors.stream;
  @override
  Stream<TransportStatus> get statusChanges => _statusChanges.stream;
  @override
  TransportStatus get status => _status;

  Stream<RadioState> get radioChanges => _radio.stream;
  RadioState get radioState => _radioState;

  static TransportErrorKind _kind(String? name) => TransportErrorKind.values.firstWhere(
    (k) => k.name == name,
    orElse: () => TransportErrorKind.unknown,
  );

  void _onEvent(Map<String, Object?> e) {
    final endpointId = e['endpointId'] as String? ?? '';
    switch (e['type']) {
      case 'endpointFound':
        _discovery.add(EndpointFound(endpointId, e['name'] as String? ?? ''));
      case 'endpointLost':
        _discovery.add(EndpointLost(endpointId));
      case 'connected':
        _connections.add(EndpointConnected(endpointId, incoming: e['incoming'] == true));
      case 'disconnected':
        _connections.add(EndpointDisconnected(endpointId));
      case 'connectionFailed':
        _connections.add(EndpointConnectionFailed(endpointId, e['reason'] as String? ?? ''));
      case 'payload':
        final bytes = e['bytes'];
        if (bytes is Uint8List) _payloads.add(IncomingPayload(endpointId, bytes));
      case 'error':
        _errors.add(
          TransportError(
            _kind(e['kind'] as String?),
            e['message'] as String? ?? '',
            endpointId: e['endpointId'] as String?,
          ),
        );
      case 'status':
        _applyStatus(e);
    }
  }

  void _applyStatus(Map<String, Object?> e) {
    final missing = (e['missingPermissions'] as List?)?.cast<String>() ?? const <String>[];
    _radioState = RadioState(
      bluetoothEnabled: e['bluetoothEnabled'] != false,
      wifiEnabled: e['wifiEnabled'] != false,
      locationEnabled: e['locationEnabled'] != false,
      missingPermissions: missing,
    );
    _radio.add(_radioState);
    final problems = <String>[
      if (missing.isNotEmpty) 'permissions',
      if (!_radioState.bluetoothEnabled) 'bluetooth',
      if (!_radioState.wifiEnabled) 'wifi',
    ];
    _status = TransportStatus(
      advertising: e['advertising'] == true,
      discovering: e['discovering'] == true,
      available: missing.isEmpty && _radioState.bluetoothEnabled,
      detail: problems.join(','),
    );
    _statusChanges.add(_status);
  }

  Future<bool> _call(String method, [Map<String, Object?>? args]) async {
    try {
      return await _channel.invoke<bool>(method, args) ?? false;
    } on PlatformException catch (e) {
      _errors.add(TransportError(TransportErrorKind.unknown, e.message ?? e.code));
      return false;
    } on MissingPluginException {
      _errors.add(
        const TransportError(TransportErrorKind.unknown, 'Nearby transport is not available'),
      );
      return false;
    }
  }

  @override
  Future<void> startAdvertising(String localName) => _call('startAdvertising', {'name': localName});
  @override
  Future<void> stopAdvertising() => _call('stopAdvertising');
  @override
  Future<void> startDiscovery() => _call('startDiscovery');
  @override
  Future<void> stopDiscovery() => _call('stopDiscovery');
  @override
  Future<void> connect(String endpointId) => _call('connect', {'endpointId': endpointId});
  @override
  Future<void> disconnect(String endpointId) => _call('disconnect', {'endpointId': endpointId});

  @override
  Future<bool> send(String endpointId, Uint8List payload) =>
      _call('send', {'endpointId': endpointId, 'bytes': payload});

  /// Stops advertising and discovery and drops every link.
  Future<void> shutdown() => _call('shutdown');

  Future<void> refresh() async {
    try {
      final state = await _channel.invoke<Map<Object?, Object?>>('state');
      if (state != null) _applyStatus(state.cast<String, Object?>());
    } on Exception {
      // Leave the last known status in place.
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription.cancel();
    await _discovery.close();
    await _connections.close();
    await _payloads.close();
    await _errors.close();
    await _statusChanges.close();
    await _radio.close();
  }
}
