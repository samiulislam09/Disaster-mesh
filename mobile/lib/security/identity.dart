import 'dart:convert';
import 'dart:typed_data';

import '../mesh/protocol/bytes.dart';
import '../mesh/protocol/constants.dart';
import '../mesh/protocol/reject.dart';
import 'crypto_suite.dart';

Uint8List deviceIdFor(CryptoSuite crypto, List<int> edPublic) => Uint8List.sublistView(
      crypto.sha256(concatBytes([asciiBytes(labelDeviceId), edPublic])),
      0,
      idLength,
    );

Uint8List fingerprintFor(CryptoSuite crypto, List<int> edPublic, List<int> xPublic) =>
    crypto.sha256(concatBytes([asciiBytes(labelFingerprint), edPublic, xPublic]));

/// Fingerprint as 16 groups of four hex characters.
String formatFingerprint(List<int> fingerprint) {
  final hex = hexEncode(fingerprint);
  final groups = <String>[];
  for (var i = 0; i < hex.length; i += 4) {
    groups.add(hex.substring(i, i + 4));
  }
  return groups.join(' ');
}

/// Public identity card (specification §2.2).
class IdentityCard {
  IdentityCard({
    required this.edPublic,
    required this.xPublic,
    required this.name,
    required this.signature,
  });

  static const int version = 1;

  final Uint8List edPublic;
  final Uint8List xPublic;
  final String name;
  final Uint8List signature;

  static Uint8List signedBytes(List<int> edPublic, List<int> xPublic, String name) {
    final w = ByteWriter()
      ..bytes(asciiBytes(labelCard))
      ..u8(version)
      ..bytes(edPublic)
      ..bytes(xPublic)
      ..str(name);
    return w.take();
  }

  Uint8List encode() {
    final w = ByteWriter()
      ..u8(version)
      ..bytes(edPublic)
      ..bytes(xPublic)
      ..str(name)
      ..bytes(signature);
    return w.take();
  }

  String toQr() => '$qrPrefix${base64Url.encode(encode()).replaceAll('=', '')}';

  /// Decodes without verifying the signature; call [verify] afterwards.
  static IdentityCard decode(Uint8List data) {
    final r = ByteReader(data);
    if (r.u8() != version) {
      throw const DmpReject(Reject.unsupportedVersion, 'card version');
    }
    final ed = r.bytes(32);
    final x = r.bytes(32);
    final name = r.str(maxBytes: 64, minBytes: 1);
    final sig = r.bytes(64);
    r.end();
    return IdentityCard(edPublic: ed, xPublic: x, name: name, signature: sig);
  }

  static IdentityCard fromQr(String text) {
    final trimmed = text.trim();
    if (!trimmed.startsWith(qrPrefix)) {
      throw const DmpReject(Reject.malformed, 'not a DisasterMesh contact code');
    }
    final Uint8List raw;
    try {
      raw = base64Url.decode(base64Url.normalize(trimmed.substring(qrPrefix.length)));
    } on FormatException {
      throw const DmpReject(Reject.malformed, 'bad base64');
    }
    return decode(raw);
  }

  Future<bool> verify(CryptoSuite crypto) =>
      crypto.verify(edPublic, signedBytes(edPublic, xPublic, name), signature);

  Uint8List deviceId(CryptoSuite crypto) => deviceIdFor(crypto, edPublic);

  Uint8List fingerprint(CryptoSuite crypto) => fingerprintFor(crypto, edPublic, xPublic);
}

/// The local identity including private key seeds. Instances must not be
/// logged or serialised anywhere except the secure key store.
class LocalIdentity {
  LocalIdentity._({
    required this.edSeed,
    required this.xSeed,
    required this.edPublic,
    required this.xPublic,
    required this.deviceId,
    required this.fingerprint,
  });

  final Uint8List edSeed;
  final Uint8List xSeed;
  final Uint8List edPublic;
  final Uint8List xPublic;
  final Uint8List deviceId;
  final Uint8List fingerprint;

  String get deviceIdHex => hexEncode(deviceId);

  static Future<LocalIdentity> fromSeeds(
    CryptoSuite crypto, {
    required List<int> edSeed,
    required List<int> xSeed,
  }) async {
    if (edSeed.length != 32 || xSeed.length != 32) {
      throw ArgumentError('identity seeds must be 32 bytes');
    }
    final edPublic = await crypto.edPublicFromSeed(edSeed);
    final xPublic = await crypto.xPublicFromSeed(xSeed);
    return LocalIdentity._(
      edSeed: Uint8List.fromList(edSeed),
      xSeed: Uint8List.fromList(xSeed),
      edPublic: edPublic,
      xPublic: xPublic,
      deviceId: deviceIdFor(crypto, edPublic),
      fingerprint: fingerprintFor(crypto, edPublic, xPublic),
    );
  }

  static Future<LocalIdentity> generate(CryptoSuite crypto) => fromSeeds(
        crypto,
        edSeed: crypto.randomBytes(32),
        xSeed: crypto.randomBytes(32),
      );

  Future<IdentityCard> card(CryptoSuite crypto, String name) async {
    final signature = await crypto.sign(
      edSeed,
      IdentityCard.signedBytes(edPublic, xPublic, name),
    );
    return IdentityCard(
      edPublic: edPublic,
      xPublic: xPublic,
      name: name,
      signature: signature,
    );
  }

  @override
  String toString() => 'LocalIdentity($deviceIdHex)';
}

/// Truncates [name] so that its UTF-8 encoding fits [maxBytes] without
/// splitting a code point.
String clampUtf8(String name, int maxBytes) {
  var s = name;
  while (utf8.encode(s).length > maxBytes && s.isNotEmpty) {
    s = String.fromCharCodes(s.runes.toList()..removeLast());
  }
  return s;
}
