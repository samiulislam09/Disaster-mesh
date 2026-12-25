import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/app_database.dart';
import '../../security/identity.dart';
import 'providers.dart';

class LocalProfile {
  const LocalProfile({required this.identity, required this.displayName, required this.card});

  final LocalIdentity identity;
  final String displayName;

  /// Signed card for the current display name.
  final IdentityCard card;

  String get deviceId => identity.deviceIdHex;
}

/// Owns the local identity: generation, loading at start-up and renaming.
/// Private seeds go to the [KeyStore]; only public metadata reaches SQLite.
class IdentityController extends Notifier<LocalProfile?> {
  @override
  LocalProfile? build() => null;

  AppDatabase get _db => ref.read(databaseProvider);

  /// Loads an existing identity. Returns false when none exists yet.
  Future<bool> load() async {
    final seeds = await ref.read(keyStoreProvider).read();
    final meta = await (_db.select(
      _db.identityMeta,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (seeds == null || meta == null) return false;
    final crypto = ref.read(cryptoProvider);
    final identity = await LocalIdentity.fromSeeds(
      crypto,
      edSeed: seeds.edSeed,
      xSeed: seeds.xSeed,
    );
    state = LocalProfile(
      identity: identity,
      displayName: meta.displayName,
      card: await identity.card(crypto, meta.displayName),
    );
    return true;
  }

  /// Generates a new identity on this device.
  Future<LocalProfile> create(String displayName) async {
    final name = clampUtf8(displayName.trim(), 64);
    if (name.isEmpty) throw ArgumentError('display name must not be empty');
    final crypto = ref.read(cryptoProvider);
    final identity = await LocalIdentity.generate(crypto);
    await ref.read(keyStoreProvider).write(edSeed: identity.edSeed, xSeed: identity.xSeed);
    await _db
        .into(_db.identityMeta)
        .insert(
          IdentityMetaCompanion.insert(
            id: const Value(1),
            deviceId: identity.deviceIdHex,
            displayName: name,
            edPublic: identity.edPublic,
            xPublic: identity.xPublic,
            createdAt: ref.read(clockProvider)(),
          ),
          mode: InsertMode.insertOrReplace,
        );
    final profile = LocalProfile(
      identity: identity,
      displayName: name,
      card: await identity.card(crypto, name),
    );
    state = profile;
    return profile;
  }

  Future<void> rename(String displayName) async {
    final current = state;
    final name = clampUtf8(displayName.trim(), 64);
    if (current == null || name.isEmpty) return;
    await (_db.update(
      _db.identityMeta,
    )..where((t) => t.id.equals(1))).write(IdentityMetaCompanion(displayName: Value(name)));
    state = LocalProfile(
      identity: current.identity,
      displayName: name,
      card: await current.identity.card(ref.read(cryptoProvider), name),
    );
  }
}
