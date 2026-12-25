import 'dart:typed_data';

import '../mesh/protocol/bytes.dart';
import '../mesh/protocol/constants.dart';
import 'crypto_suite.dart';

/// Sealed payloads (specification §5): ephemeral X25519 → HKDF-SHA256 →
/// XChaCha20-Poly1305 with the envelope header as associated data.
class SealedBox {
  const SealedBox(this._crypto);

  final CryptoSuite _crypto;

  static const int overhead = 32 + 24 + 16;

  Future<Uint8List> seal({
    required List<int> plaintext,
    required List<int> recipientXPublic,
    required List<int> header,
    List<int>? ephemeralSeed,
    List<int>? nonce,
  }) async {
    final ephSeed = ephemeralSeed ?? _crypto.randomBytes(32);
    final n = nonce ?? _crypto.randomBytes(24);
    final ephPublic = await _crypto.xPublicFromSeed(ephSeed);
    final key = await _crypto.deriveSealKey(
      xSeed: ephSeed,
      remoteXPublic: recipientXPublic,
      salt: concatBytes([ephPublic, recipientXPublic]),
      info: asciiBytes(labelSeal),
    );
    if (key == null) {
      throw ArgumentError('recipient key agreement key is invalid');
    }
    final ct = await _crypto.aeadEncrypt(key: key, nonce: n, plaintext: plaintext, aad: header);
    return concatBytes([ephPublic, n, ct]);
  }

  /// Returns null when the payload was not sealed to this key or was modified.
  Future<Uint8List?> open({
    required List<int> payload,
    required List<int> recipientXSeed,
    required List<int> recipientXPublic,
    required List<int> header,
  }) async {
    if (payload.length < overhead) return null;
    final ephPublic = payload.sublist(0, 32);
    final nonce = payload.sublist(32, 56);
    final key = await _crypto.deriveSealKey(
      xSeed: recipientXSeed,
      remoteXPublic: ephPublic,
      salt: concatBytes([ephPublic, recipientXPublic]),
      info: asciiBytes(labelSeal),
    );
    if (key == null) return null;
    return _crypto.aeadDecrypt(
      key: key,
      nonce: nonce,
      ciphertextAndTag: payload.sublist(56),
      aad: header,
    );
  }
}
