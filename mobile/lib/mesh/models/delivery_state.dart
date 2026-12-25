/// Author-side state of a message (specification §10). Stored by index.
enum DeliveryState {
  created,
  queued,
  forwarded,
  delivered,
  read,
  expired,
  failed;

  /// Wire-independent name used in conformance scenarios.
  String get scenarioName => name.toUpperCase();

  bool get isFinal => this == delivered || this == read || this == expired || this == failed;
}

/// `ForwardingHistory.direction` values.
abstract final class ForwardDirection {
  static const int receivedFrom = 0;
  static const int sentTo = 1;
  static const int peerReported = 2;
}

/// `ChatMessages.kind` values.
abstract final class ChatKind {
  static const int text = 0;
  static const int location = 1;
}

const String publicConversationId = 'public';
