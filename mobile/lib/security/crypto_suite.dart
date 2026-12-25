import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../mesh/protocol/bytes.dart';

/// Thin wrapper around the `cryptography` package. All primitives come from
/// that library; nothing here implements cryptography itself. Keeping the
/// calls in one place makes it possible to swap the backend (for example for
/// libsodium bindings) without touching protocol code.
class CryptoSuite {
  CryptoSuite({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  static final Ed25519 _ed = Ed25519();
  static final X25519 _x = X25519();
  static final Xchacha20 _aead = Xchacha20.poly1305Aead();
  static const DartSha256 _sha = DartSha256();

  Uint8List randomBytes(int n) {
    final out = Uint8List(n);
    for (var i = 0; i < n; i++) {
      out[i] = _random.nextInt(256);
    }
    return out;
  }

  Uint8List sha256(List<int> data) => Uint8List.fromList(_sha.hashSync(data).bytes);

  Future<Uint8List> edPublicFromSeed(List<int> seed) async {
    final kp = await _ed.newKeyPairFromSeed(seed);
    return Uint8List.fromList((await kp.extractPublicKey()).bytes);
  }

  Future<Uint8List> xPublicFromSeed(List<int> seed) async {
    final kp = await _x.newKeyPairFromSeed(seed);
    return Uint8List.fromList((await kp.extractPublicKey()).bytes);
  }

  Future<Uint8List> sign(List<int> edSeed, List<int> message) async {
    final kp = await _ed.newKeyPairFromSeed(edSeed);
    final sig = await _ed.sign(message, keyPair: kp);
    return Uint8List.fromList(sig.bytes);
  }

  Future<bool> verify(List<int> edPublic, List<int> message, List<int> signature) async {
    if (edPublic.length != 32 || signature.length != 64) return false;
    try {
      return await _ed.verify(
        message,
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(edPublic, type: KeyPairType.ed25519),
        ),
      );
    } on Object {
      // Invalid curve points and similar decoding failures are a failed
      // verification, not a crash.
      return false;
    }
  }

  /// X25519 followed by HKDF-SHA256. Returns null when the shared secret is
  /// all-zero (low-order public key).
  Future<Uint8List?> deriveSealKey({
    required List<int> xSeed,
    required List<int> remoteXPublic,
    required List<int> salt,
    required List<int> info,
  }) async {
    final kp = await _x.newKeyPairFromSeed(xSeed);
    final shared = await _x.sharedSecretKey(
      keyPair: kp,
      remotePublicKey: SimplePublicKey(remoteXPublic, type: KeyPairType.x25519),
    );
    final sharedBytes = await shared.extractBytes();
    if (isAllZero(sharedBytes)) return null;
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
    final key = await hkdf.deriveKey(
      secretKey: SecretKey(sharedBytes),
      nonce: salt,
      info: info,
    );
    return Uint8List.fromList(await key.extractBytes());
  }

  /// Returns `ciphertext ‖ tag`.
  Future<Uint8List> aeadEncrypt({
    required List<int> key,
    required List<int> nonce,
    required List<int> plaintext,
    required List<int> aad,
  }) async {
    final box = await _aead.encrypt(
      plaintext,
      secretKey: SecretKey(key),
      nonce: nonce,
      aad: aad,
    );
    return concatBytes([box.cipherText, box.mac.bytes]);
  }

  /// Returns null when authentication fails.
  Future<Uint8List?> aeadDecrypt({
    required List<int> key,
    required List<int> nonce,
    required List<int> ciphertextAndTag,
    required List<int> aad,
  }) async {
    if (ciphertextAndTag.length < 16) return null;
    final split = ciphertextAndTag.length - 16;
    try {
      final clear = await _aead.decrypt(
        SecretBox(
          ciphertextAndTag.sublist(0, split),
          nonce: nonce,
          mac: Mac(ciphertextAndTag.sublist(split)),
        ),
        secretKey: SecretKey(key),
        aad: aad,
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      return null;
    }
  }
}
