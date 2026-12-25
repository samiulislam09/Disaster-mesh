import 'dart:async';

import 'package:disaster_mesh/app/app.dart';
import 'package:disaster_mesh/app/bootstrap.dart';
import 'package:disaster_mesh/app/router.dart';
import 'package:disaster_mesh/core/services/platform_services.dart';
import 'package:disaster_mesh/core/services/providers.dart';
import 'package:disaster_mesh/database/app_database.dart';
import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/protocol/payloads.dart';
import 'package:disaster_mesh/mesh/transport/nearby_transport.dart';
import 'package:disaster_mesh/mesh/transport/simulated_transport.dart';
import 'package:disaster_mesh/security/key_store.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stand-in for Android: permissions, foreground service and radio state.
class FakeMeshPlatform implements MeshPlatform {
  List<String> missing = [];

  /// What the user "answers" when asked: true grants everything.
  bool grantOnRequest = true;
  bool playServices = true;
  bool serviceAllowed = true;
  bool serviceRunning = false;
  int permissionRequests = 0;
  String? notificationText;
  // Closed by the test process ending; fakes live for one test.
  // ignore: close_sinks
  final stopController = StreamController<void>.broadcast();
  // ignore: close_sinks
  final radioController = StreamController<RadioState>.broadcast();

  @override
  Future<TransportEnvironment> environment() async => TransportEnvironment(
    sdkInt: 34,
    requiredPermissions: const [
      'android.permission.BLUETOOTH_ADVERTISE',
      'android.permission.BLUETOOTH_CONNECT',
      'android.permission.BLUETOOTH_SCAN',
      'android.permission.NEARBY_WIFI_DEVICES',
    ],
    missingPermissions: List.of(missing),
    needsNotificationPermission: true,
    needsLocationServiceEnabled: false,
    playServicesAvailable: playServices,
    manufacturer: 'Test',
    model: 'Device',
  );

  @override
  Future<List<String>> requestTransportPermissions() async {
    permissionRequests++;
    if (grantOnRequest) missing = [];
    return List.of(missing);
  }

  @override
  Future<bool> requestNotificationPermission() async => grantOnRequest;
  @override
  Future<bool> notificationPermissionGranted() async => missing.isEmpty;
  @override
  Future<void> openSystemSettings() async {}

  @override
  Future<bool> startService() async {
    if (serviceAllowed) serviceRunning = true;
    return serviceAllowed;
  }

  @override
  Future<void> stopService() async => serviceRunning = false;

  @override
  Future<void> updateNotification({
    required String title,
    required String text,
    required String stopLabel,
  }) async => notificationText = text;

  @override
  Stream<void> get stopRequests => stopController.stream;
  @override
  Stream<RadioState> get radioChanges => radioController.stream;
  @override
  RadioState get radioState => const RadioState();
}

class FakeLocationService implements LocationService {
  LocationResult result = const LocationResult.failed(LocationFailure.timeout);
  int calls = 0;

  @override
  Future<LocationResult> currentPosition({Duration timeout = const Duration(seconds: 45)}) async {
    calls++;
    return result;
  }
}

class FakeConnectivityService implements ConnectivityService {
  @override
  Stream<NetworkLink> watch() => Stream.value(NetworkLink.none);
}

GeoPoint dhaka(int now) => GeoPoint.fromDegrees(
  latitude: 23.8103,
  longitude: 90.4125,
  accuracyMeters: 12,
  capturedAt: now,
  source: LocationSource.gnss,
);

/// The whole application on an in-memory database and the in-memory test
/// transport, with Android replaced by fakes.
class TestApp {
  TestApp(this.tester);

  final WidgetTester tester;
  final platform = FakeMeshPlatform();
  final location = FakeLocationService();
  final medium = SimulatedMedium();
  final keyStore = InMemoryKeyStore();
  late final AppDatabase db;
  late final ProviderContainer container;
  int now = 1750000000000;

  Future<void> start({String? identityName, bool onboardingDone = false}) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        keyStoreProvider.overrideWithValue(keyStore),
        transportProvider.overrideWithValue(medium.join('me')),
        meshPlatformProvider.overrideWithValue(platform),
        locationServiceProvider.overrideWithValue(location),
        connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    if (identityName != null) {
      await container.read(identityProvider.notifier).create(identityName);
    }
    if (onboardingDone) await container.read(settingsProvider.notifier).setOnboardingDone();
    await restoreState(container);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DisasterMeshApp()),
    );
    await settle();
  }

  /// Lets database streams, crypto futures and navigation finish.
  Future<void> settle([int rounds = 8]) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// Opens a route directly, as a deep link or a tap elsewhere would.
  Future<void> open(String path) async {
    unawaited(container.read(routerProvider).push<void>(path));
    await settle();
  }

  /// Scrolls the topmost list until [finder] exists; long screens build
  /// their children lazily.
  Future<void> reveal(Finder finder) async {
    // Down first, then back up: the target may be above the viewport.
    for (final step in const [Offset(0, -250), Offset(0, 250)]) {
      for (var i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
        // The page's own list is the tallest scrollable; text fields and
        // chips are scrollables too.
        final candidates = find.byType(Scrollable).evaluate().toList()
          ..sort((a, b) => (b.size?.height ?? 0).compareTo(a.size?.height ?? 0));
        if (candidates.isEmpty) break;
        await tester.drag(find.byWidget(candidates.first.widget), step, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 60));
      }
    }
    if (finder.evaluate().isNotEmpty) {
      // Centre it, so it is not left under an app bar or at a screen edge.
      await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> tap(Finder finder) async {
    await reveal(finder);
    await tester.tap(finder.first);
    await settle();
  }

  /// Runs [action] to completion while advancing the test clock. Awaiting it
  /// directly would deadlock on timers that only fire when time is pumped.
  Future<void> _drive(Future<void> Function() action) async {
    var done = false;
    unawaited(action().whenComplete(() => done = true));
    for (var i = 0; i < 100 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(done, isTrue, reason: 'shutdown did not finish');
  }

  Future<void> dispose() async {
    await tester.pumpWidget(const SizedBox.shrink());
    final engine = container.read(meshControllerProvider.notifier).engine;
    if (engine != null) await _drive(engine.dispose);
    container.dispose();
    await tester.pump(const Duration(seconds: 1));
    await _drive(db.close);
    await tester.pump(const Duration(seconds: 1));
  }
}
