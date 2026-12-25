import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/providers.dart';
import '../database/app_database.dart';
import '../mesh/transport/nearby_transport.dart';
import '../security/key_store.dart';
import '../core/services/platform_services.dart';

/// Production wiring: SQLite on disk, Android Keystore-backed key storage and
/// the Nearby Connections transport. The simulated transport is not
/// referenced anywhere in this file or in `main.dart`.
Future<ProviderContainer> bootstrap() async {
  final channel = NearbyChannel();
  final transport = NearbyTransport(channel);
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(AppDatabase(driftDatabase(name: 'disastermesh'))),
      keyStoreProvider.overrideWithValue(SecureKeyStore()),
      transportProvider.overrideWithValue(transport),
      meshPlatformProvider.overrideWithValue(AndroidMeshPlatform(channel, transport)),
    ],
  );
  await restoreState(container);
  return container;
}

/// Loads settings and identity and resumes mesh mode if it was on. Runs
/// before any UI exists, so it also works when Android starts the process
/// for the foreground service alone (boot, restart after being killed).
Future<void> restoreState(ProviderContainer container) async {
  await container.read(settingsProvider.notifier).load();
  await container.read(identityProvider.notifier).load();
  await container.read(meshControllerProvider.notifier).restore();
}
