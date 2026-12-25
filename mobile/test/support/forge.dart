import 'dart:typed_data';

import 'package:disaster_mesh/mesh/protocol/constants.dart';
import 'package:disaster_mesh/mesh/protocol/envelope.dart';
import 'package:disaster_mesh/mesh/protocol/frames.dart';
import 'package:disaster_mesh/security/crypto_suite.dart';
import 'package:disaster_mesh/security/identity.dart';

/// Builds a correctly signed envelope with arbitrary field values, for tests
/// that need messages a well-behaved engine would never create.
Future<Envelope> forgeEnvelope(
  CryptoSuite crypto,
  LocalIdentity author, {
  required MessageType type,
  required List<int> payload,
  required int createdAt,
  Duration ttl = const Duration(hours: 1),
  int maxHops = 10,
  Priority? priority,
  List<int>? recipientId,
  List<int>? nonce,
}) {
  final header = Envelope.buildHeader(
    type: type,
    priority: priority ?? type.maxPriority,
    maxHops: maxHops,
    createdAt: createdAt,
    expiresAt: createdAt + ttl.inMilliseconds,
    senderKey: author.edPublic,
    recipientId: recipientId ?? Uint8List(idLength),
    nonce: nonce ?? crypto.randomBytes(8),
  );
  return Envelope.seal(crypto: crypto, author: author, header: header, payload: payload);
}

Uint8List frameOf(Envelope env, {int hop = 0, int age = 0}) =>
    EnvelopeFrame(hopCount: hop, ageSeconds: age, envelope: env.encode()).encode();

Uint8List rawFrame(Uint8List envelopeBytes, {int hop = 0, int age = 0}) =>
    EnvelopeFrame(hopCount: hop, ageSeconds: age, envelope: envelopeBytes).encode();
