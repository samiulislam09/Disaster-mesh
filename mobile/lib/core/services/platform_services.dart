import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../mesh/protocol/constants.dart';
import '../../mesh/protocol/payloads.dart';
import '../../mesh/transport/nearby_transport.dart';

/// Everything the app asks of the operating system outside the transport
/// itself. Behind an interface so widget tests run without a device.
abstract class MeshPlatform {
  Future<TransportEnvironment> environment();

  /// Requests the transport permissions that are missing. Returns the ones
  /// still missing afterwards.
  Future<List<String>> requestTransportPermissions();
  Future<bool> requestNotificationPermission();
  Future<bool> notificationPermissionGranted();
  Future<void> openSystemSettings();

  /// Starts the foreground service. False when Android refused.
  Future<bool> startService();
  Future<void> stopService();
  Future<void> updateNotification({
    required String title,
    required String text,
    required String stopLabel,
  });

  /// Fires when the user pressed Stop in the notification.
  Stream<void> get stopRequests;
  Stream<RadioState> get radioChanges;
  RadioState get radioState;
}

class AndroidMeshPlatform implements MeshPlatform {
  AndroidMeshPlatform(this._channel, this._transport);

  final NearbyChannel _channel;
  final NearbyTransport _transport;

  static const Map<String, Permission> _byName = {
    'android.permission.ACCESS_FINE_LOCATION': Permission.locationWhenInUse,
    'android.permission.BLUETOOTH_ADVERTISE': Permission.bluetoothAdvertise,
    'android.permission.BLUETOOTH_CONNECT': Permission.bluetoothConnect,
    'android.permission.BLUETOOTH_SCAN': Permission.bluetoothScan,
    'android.permission.NEARBY_WIFI_DEVICES': Permission.nearbyWifiDevices,
  };

  @override
  Future<TransportEnvironment> environment() async {
    final raw = (await _channel.invoke<Map<Object?, Object?>>('environment'))!;
    return TransportEnvironment(
      sdkInt: raw['sdkInt']! as int,
      requiredPermissions: (raw['requiredPermissions']! as List).cast<String>(),
      missingPermissions: (raw['missingPermissions']! as List).cast<String>(),
      needsNotificationPermission: raw['needsNotificationPermission'] == true,
      needsLocationServiceEnabled: raw['needsLocationServiceEnabled'] == true,
      playServicesAvailable: raw['playServicesAvailable'] == true,
      manufacturer: raw['manufacturer'] as String? ?? '',
      model: raw['model'] as String? ?? '',
    );
  }

  @override
  Future<List<String>> requestTransportPermissions() async {
    final missing = (await environment()).missingPermissions;
    final toRequest = [
      for (final name in missing)
        if (_byName[name] != null) _byName[name]!,
    ];
    if (toRequest.isNotEmpty) await toRequest.request();
    await _transport.refresh();
    return (await environment()).missingPermissions;
  }

  @override
  Future<bool> requestNotificationPermission() async =>
      (await Permission.notification.request()).isGranted;

  @override
  Future<bool> notificationPermissionGranted() => Permission.notification.isGranted;

  @override
  Future<void> openSystemSettings() => openAppSettings();

  @override
  Future<bool> startService() async => await _channel.invoke<bool>('startService') ?? false;

  @override
  Future<void> stopService() => _channel.invoke<bool>('stopService');

  @override
  Future<void> updateNotification({
    required String title,
    required String text,
    required String stopLabel,
  }) => _channel.invoke<bool>('updateNotification', {
    'title': title,
    'text': text,
    'stopLabel': stopLabel,
  });

  @override
  Stream<void> get stopRequests => _channel.events.where((e) => e['type'] == 'stopRequested');

  @override
  Stream<RadioState> get radioChanges => _transport.radioChanges;

  @override
  RadioState get radioState => _transport.radioState;
}

enum LocationFailure { serviceDisabled, permissionDenied, timeout, unavailable }

class LocationResult {
  const LocationResult.fix(GeoPoint this.point) : failure = null;
  const LocationResult.failed(LocationFailure this.failure) : point = null;

  final GeoPoint? point;
  final LocationFailure? failure;
}

/// Position source. Implementations must return a failure when no real fix
/// is available; they never invent coordinates.
abstract class LocationService {
  Future<LocationResult> currentPosition({Duration timeout});
}

/// GNSS through the platform `LocationManager`, which needs neither internet
/// nor Google Play services. A first fix without network assistance can take
/// several minutes under open sky.
class DeviceLocationService implements LocationService {
  @override
  Future<LocationResult> currentPosition({Duration timeout = const Duration(seconds: 45)}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult.failed(LocationFailure.serviceDisabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult.failed(LocationFailure.permissionDenied);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          forceLocationManager: true,
          timeLimit: timeout,
        ),
      );
      return LocationResult.fix(
        GeoPoint.fromDegrees(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy > 0 ? position.accuracy : null,
          capturedAt: position.timestamp.millisecondsSinceEpoch,
          source: LocationSource.gnss,
        ),
      );
    } on TimeoutException {
      return const LocationResult.failed(LocationFailure.timeout);
    } on LocationServiceDisabledException {
      return const LocationResult.failed(LocationFailure.serviceDisabled);
    } on PermissionDeniedException {
      return const LocationResult.failed(LocationFailure.permissionDenied);
    } on Exception {
      return const LocationResult.failed(LocationFailure.unavailable);
    }
  }
}

/// What the device reports about its ordinary network interfaces.
enum NetworkLink { none, wifi, mobile, other }

/// Reports interface state only. An attached Wi-Fi or mobile interface does
/// not prove that the internet is reachable, and the UI says so.
abstract class ConnectivityService {
  Stream<NetworkLink> watch();
}

class DeviceConnectivityService implements ConnectivityService {
  static NetworkLink _map(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) return NetworkLink.wifi;
    if (results.contains(ConnectivityResult.mobile)) return NetworkLink.mobile;
    if (results.any((r) => r != ConnectivityResult.none && r != ConnectivityResult.bluetooth)) {
      return NetworkLink.other;
    }
    return NetworkLink.none;
  }

  @override
  Stream<NetworkLink> watch() async* {
    final connectivity = Connectivity();
    yield _map(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(_map);
  }
}
