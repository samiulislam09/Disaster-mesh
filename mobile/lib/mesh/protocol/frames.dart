import 'dart:typed_data';

import '../../security/crypto_suite.dart';
import '../../security/identity.dart';
import 'bytes.dart';
import 'constants.dart';
import 'reject.dart';

/// Link-layer frames (specification §6).
sealed class Frame {
  const Frame();

  Uint8List encode();

  static Frame decode(Uint8List data) {
    if (data.isEmpty) throw const DmpReject(Reject.malformed, 'empty frame');
    if (data.length > maxFrameLength) {
      throw const DmpReject(Reject.oversized, 'frame too large');
    }
    final type = FrameType.fromCode(data[0]);
    final r = ByteReader(Uint8List.sublistView(data, 1));
    switch (type) {
      case null:
        throw const DmpReject(Reject.malformed, 'unknown frame type');
      case FrameType.hello:
        final version = r.u8();
        final minVersion = r.u8();
        final capabilities = r.u32();
        final timeMs = r.u64();
        final nonce = r.bytes(32);
        final cardLength = r.u16();
        final card = IdentityCard.decode(r.bytes(cardLength));
        r.end();
        return HelloFrame(
          version: version,
          minVersion: minVersion,
          capabilities: capabilities,
          timeMs: timeMs,
          nonce: nonce,
          card: card,
        );
      case FrameType.auth:
        final sig = r.bytes(64);
        r.end();
        return AuthFrame(sig);
      case FrameType.envelope:
        final hop = r.u8();
        final age = r.u32();
        final envelope = r.rest();
        if (envelope.length < envelopeFixedLength + signatureLength) {
          throw const DmpReject(Reject.malformed, 'envelope frame too short');
        }
        return EnvelopeFrame(hopCount: hop, ageSeconds: age, envelope: envelope);
      case FrameType.error:
        final code = r.u8();
        r.end();
        return ErrorFrame(code);
      case FrameType.bye:
        r.end();
        return const ByeFrame();
    }
  }
}

class HelloFrame extends Frame {
  const HelloFrame({
    required this.version,
    required this.minVersion,
    required this.capabilities,
    required this.timeMs,
    required this.nonce,
    required this.card,
  });

  final int version;
  final int minVersion;
  final int capabilities;
  final int timeMs;
  final Uint8List nonce;
  final IdentityCard card;

  @override
  Uint8List encode() {
    final cardBytes = card.encode();
    final w = ByteWriter()
      ..u8(FrameType.hello.code)
      ..u8(version)
      ..u8(minVersion)
      ..u32(capabilities)
      ..u64(timeMs)
      ..bytes(nonce)
      ..u16(cardBytes.length)
      ..bytes(cardBytes);
    return w.take();
  }
}

class AuthFrame extends Frame {
  const AuthFrame(this.signature);
  final Uint8List signature;

  @override
  Uint8List encode() => concatBytes([
    [FrameType.auth.code],
    signature,
  ]);
}

class EnvelopeFrame extends Frame {
  const EnvelopeFrame({required this.hopCount, required this.ageSeconds, required this.envelope});

  final int hopCount;
  final int ageSeconds;
  final Uint8List envelope;

  @override
  Uint8List encode() {
    final w = ByteWriter()
      ..u8(FrameType.envelope.code)
      ..u8(hopCount)
      ..u32(ageSeconds.clamp(0, 0xFFFFFFFF))
      ..bytes(envelope);
    return w.take();
  }
}

class ErrorFrame extends Frame {
  const ErrorFrame(this.code);
  final int code;

  @override
  Uint8List encode() => Uint8List.fromList([FrameType.error.code, code]);
}

class ByeFrame extends Frame {
  const ByeFrame();

  @override
  Uint8List encode() => Uint8List.fromList([FrameType.bye.code]);
}

/// Bytes signed in an AUTH frame.
Uint8List authTranscript({
  required List<int> signerEdPublic,
  required List<int> verifierEdPublic,
  required List<int> signerNonce,
  required List<int> verifierNonce,
}) => concatBytes([
  asciiBytes(labelAuth),
  signerEdPublic,
  verifierEdPublic,
  signerNonce,
  verifierNonce,
]);

Uint8List sessionTagFor(CryptoSuite crypto, List<int> nonceA, List<int> nonceB) {
  final aFirst = compareBytes(nonceA, nonceB) <= 0;
  return Uint8List.sublistView(
    crypto.sha256(
      concatBytes([asciiBytes(labelSession), aFirst ? nonceA : nonceB, aFirst ? nonceB : nonceA]),
    ),
    0,
    8,
  );
}
