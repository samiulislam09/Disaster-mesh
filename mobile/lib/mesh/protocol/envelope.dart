import 'dart:typed_data';

import '../../security/crypto_suite.dart';
import '../../security/identity.dart';
import 'bytes.dart';
import 'constants.dart';
import 'reject.dart';

/// Immutable signed message (specification §3).
class Envelope {
  Envelope._({
    required this.type,
    required this.priority,
    required this.maxHops,
    required this.createdAt,
    required this.expiresAt,
    required this.senderKey,
    required this.recipientId,
    required this.nonce,
    required this.payload,
    required this.signature,
    required this.body,
    required this.messageId,
    required this.senderId,
  });

  final MessageType type;
  final Priority priority;
  final int maxHops;
  final int createdAt;
  final int expiresAt;
  final Uint8List senderKey;
  final Uint8List recipientId;
  final Uint8List nonce;
  final Uint8List payload;
  final Uint8List signature;

  /// Signed bytes: everything except the signature.
  final Uint8List body;
  final Uint8List messageId;
  final Uint8List senderId;

  String get idHex => hexEncode(messageId);
  String get senderIdHex => hexEncode(senderId);
  String get recipientIdHex => hexEncode(recipientId);
  bool get isBroadcast => isAllZero(recipientId);
  int get lifetimeMs => expiresAt - createdAt;
  Uint8List get header => Uint8List.sublistView(body, 0, envelopeHeaderLength);
  int get encodedLength => body.length + signatureLength;

  Uint8List encode() => concatBytes([body, signature]);

  /// The first 76 bytes of an envelope, needed as AEAD associated data before
  /// the payload exists.
  static Uint8List buildHeader({
    required MessageType type,
    required Priority priority,
    required int maxHops,
    required int createdAt,
    required int expiresAt,
    required List<int> senderKey,
    required List<int> recipientId,
    required List<int> nonce,
  }) {
    final w = ByteWriter()
      ..u8(dmpVersion)
      ..u8(type.code)
      ..u8(priority.code)
      ..u8(maxHops)
      ..u64(createdAt)
      ..u64(expiresAt)
      ..bytes(senderKey)
      ..bytes(recipientId)
      ..bytes(nonce);
    return w.take();
  }

  static Uint8List _messageId(CryptoSuite crypto, List<int> body) => Uint8List.sublistView(
        crypto.sha256(concatBytes([asciiBytes(labelMessageId), body])),
        0,
        idLength,
      );

  /// Builds and signs an envelope from a header produced by [buildHeader].
  static Future<Envelope> seal({
    required CryptoSuite crypto,
    required LocalIdentity author,
    required Uint8List header,
    required List<int> payload,
  }) async {
    if (payload.length > maxPayloadLength) {
      throw const DmpReject(Reject.oversized, 'payload too large');
    }
    final body = concatBytes([
      header,
      [(payload.length >> 8) & 0xff, payload.length & 0xff],
      payload,
    ]);
    final signature = await crypto.sign(
      author.edSeed,
      concatBytes([asciiBytes(labelEnvelope), body]),
    );
    return decode(crypto, concatBytes([body, signature]));
  }

  /// Structural decoding: checks 1–3 of specification §8. Field rules,
  /// time and signature are checked by the validator.
  static Envelope decode(CryptoSuite crypto, Uint8List data) {
    if (data.length > maxEnvelopeLength) {
      throw const DmpReject(Reject.oversized, 'envelope too large');
    }
    if (data.length < envelopeFixedLength + signatureLength) {
      throw const DmpReject(Reject.malformed, 'envelope too short');
    }
    final r = ByteReader(data);
    final version = r.u8();
    final typeCode = r.u8();
    final priorityCode = r.u8();
    final maxHops = r.u8();
    final createdAt = r.u64();
    final expiresAt = r.u64();
    final senderKey = r.bytes(32);
    final recipientId = r.bytes(idLength);
    final nonce = r.bytes(8);
    final payloadLength = r.u16();
    if (payloadLength > maxPayloadLength) {
      throw const DmpReject(Reject.oversized, 'payload too large');
    }
    if (r.remaining != payloadLength + signatureLength) {
      throw const DmpReject(Reject.malformed, 'length mismatch');
    }
    final payload = r.bytes(payloadLength);
    final signature = r.bytes(signatureLength);
    if (version != dmpVersion) {
      throw const DmpReject(Reject.unsupportedVersion);
    }
    final type = MessageType.fromCode(typeCode);
    if (type == null) throw const DmpReject(Reject.unsupportedType);
    final priority = Priority.fromCode(priorityCode);
    if (priority == null) {
      throw const DmpReject(Reject.invalidField, 'priority');
    }
    final body = Uint8List.sublistView(data, 0, envelopeFixedLength + payloadLength);
    return Envelope._(
      type: type,
      priority: priority,
      maxHops: maxHops,
      createdAt: createdAt,
      expiresAt: expiresAt,
      senderKey: senderKey,
      recipientId: recipientId,
      nonce: nonce,
      payload: payload,
      signature: signature,
      body: Uint8List.fromList(body),
      messageId: _messageId(crypto, body),
      senderId: deviceIdFor(crypto, senderKey),
    );
  }

  /// Checks 4 and 5 of specification §8.
  void checkFieldRules() {
    if (priority.code > type.maxPriority.code) {
      throw const DmpReject(Reject.invalidField, 'priority too high for type');
    }
    final lifetime = lifetimeMs;
    if (lifetime <= 0 || lifetime > type.maxLifetime.inMilliseconds) {
      throw const DmpReject(Reject.invalidField, 'lifetime');
    }
    if (maxHops > type.maxHops) {
      throw const DmpReject(Reject.invalidField, 'maxHops');
    }
    switch (type.recipientRule) {
      case RecipientRule.required:
        if (isBroadcast) {
          throw const DmpReject(Reject.invalidRecipient, 'recipient required');
        }
      case RecipientRule.none:
        if (!isBroadcast) {
          throw const DmpReject(Reject.invalidRecipient, 'recipient not allowed');
        }
      case RecipientRule.optional:
        break;
    }
  }

  /// Check 7 of specification §8.2.
  void checkTime({required int nowMs, required int ageSeconds}) {
    if (ageSeconds * 1000 >= lifetimeMs) {
      throw const DmpReject(Reject.expired, 'age');
    }
    if (nowMs > expiresAt + maxClockSkew.inMilliseconds) {
      throw const DmpReject(Reject.expired, 'absolute');
    }
    if (createdAt > nowMs + maxClockSkew.inMilliseconds) {
      throw const DmpReject(Reject.fromFuture);
    }
  }

  Future<bool> verifySignature(CryptoSuite crypto) => crypto.verify(
        senderKey,
        concatBytes([asciiBytes(labelEnvelope), body]),
        signature,
      );

  @override
  String toString() => 'Envelope(${type.wireName} $idHex)';
}
