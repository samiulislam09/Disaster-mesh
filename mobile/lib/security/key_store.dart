import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage for the identity's private key seeds.
abstract class KeyStore {
  Future<({Uint8List edSeed, Uint8List xSeed})?> read();
  Future<void> write({required Uint8List edSeed, required Uint8List xSeed});
  Future<void> clear();
}

/// Seeds encrypted at rest with a key held in the Android Keystore
/// (`flutter_secure_storage`). The seeds are never written to SQLite, logs
/// or backups.
///
/// Limit: the seeds are decrypted into application memory while the app
/// runs, so a compromised or rooted device can read them. Signing inside the
/// Keystore itself is not possible because Android Keystore does not offer
/// Ed25519/X25519 on the API levels this app supports.
class SecureKeyStore implements KeyStore {
  SecureKeyStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _edKey = 'dmesh.identity.ed25519.seed';
  static const _xKey = 'dmesh.identity.x25519.seed';

  @override
  Future<({Uint8List edSeed, Uint8List xSeed})?> read() async {
    final ed = await _storage.read(key: _edKey);
    final x = await _storage.read(key: _xKey);
    if (ed == null || x == null) return null;
    try {
      final edSeed = base64.decode(ed);
      final xSeed = base64.decode(x);
      if (edSeed.length != 32 || xSeed.length != 32) return null;
      return (edSeed: edSeed, xSeed: xSeed);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write({required Uint8List edSeed, required Uint8List xSeed}) async {
    await _storage.write(key: _edKey, value: base64.encode(edSeed));
    await _storage.write(key: _xKey, value: base64.encode(xSeed));
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _edKey);
    await _storage.delete(key: _xKey);
  }
}

/// Test double; never used by the application.
class InMemoryKeyStore implements KeyStore {
  ({Uint8List edSeed, Uint8List xSeed})? _value;

  @override
  Future<({Uint8List edSeed, Uint8List xSeed})?> read() async => _value;

  @override
  Future<void> write({required Uint8List edSeed, required Uint8List xSeed}) async {
    _value = (edSeed: edSeed, xSeed: xSeed);
  }

  @override
  Future<void> clear() async => _value = null;
}
