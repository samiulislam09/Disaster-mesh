import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../mesh/repositories/mesh_store.dart';
import '../../mesh/transport/mesh_transport.dart';
import '../../security/crypto_suite.dart';
import '../../security/key_store.dart';
import 'identity_controller.dart';
import 'mesh_controller.dart';
import 'platform_services.dart';
import 'settings.dart';

// Infrastructure. The four "must be overridden" providers are bound in
// `bootstrap.dart` for the real app and in test harnesses for tests; there
// is deliberately no default, so a simulated transport can never end up in
// a production build by accident.

Never _unbound(String name) => throw StateError('$name was not provided at start-up');

final databaseProvider = Provider<AppDatabase>((ref) => _unbound('databaseProvider'));
final transportProvider = Provider<MeshTransport>((ref) => _unbound('transportProvider'));
final meshPlatformProvider = Provider<MeshPlatform>((ref) => _unbound('meshPlatformProvider'));
final keyStoreProvider = Provider<KeyStore>((ref) => _unbound('keyStoreProvider'));

final locationServiceProvider = Provider<LocationService>((ref) => DeviceLocationService());
final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => DeviceConnectivityService(),
);
final cryptoProvider = Provider<CryptoSuite>((ref) => CryptoSuite());
final clockProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);
final meshStoreProvider = Provider<MeshStore>((ref) => MeshStore(ref.watch(databaseProvider)));

// Application state.

final settingsProvider = NotifierProvider<SettingsController, AppSettingsState>(
  SettingsController.new,
);
final identityProvider = NotifierProvider<IdentityController, LocalProfile?>(
  IdentityController.new,
);
final meshControllerProvider = NotifierProvider<MeshController, MeshUiState>(MeshController.new);

final localeProvider = Provider<Locale>((ref) => Locale(ref.watch(settingsProvider).localeCode));

final networkLinkProvider = StreamProvider<NetworkLink>(
  (ref) => ref.watch(connectivityServiceProvider).watch(),
);
