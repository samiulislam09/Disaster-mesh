/// DMP v1 constants. See `protocol/specification.md`.
library;

const int dmpVersion = 1;
const int dmpMinVersion = 1;

const int envelopeHeaderLength = 76;
const int envelopeFixedLength = 78;
const int signatureLength = 64;
const int maxPayloadLength = 4096;
const int maxEnvelopeLength = envelopeFixedLength + maxPayloadLength + signatureLength;
const int maxFrameLength = 4400;
const int maxHopsGlobal = 16;
const int defaultMaxHops = 10;
const int idLength = 16;
const int syncPageSize = 256;
const int maxAckIds = 16;

const Duration maxClockSkew = Duration(hours: 12);
const Duration clockWarningThreshold = Duration(minutes: 10);
const Duration handshakeTimeout = Duration(seconds: 20);
const int maxMalformedFramesPerLink = 5;

const String labelDeviceId = 'DMP-ID-v1';
const String labelFingerprint = 'DMP-FP-v1';
const String labelCard = 'DMP-CARD-v1';
const String labelEnvelope = 'DMP-ENV-v1';
const String labelMessageId = 'DMP-MSG-v1';
const String labelSeal = 'DMP-SEAL-v1';
const String labelAuth = 'DMP-AUTH-v1';
const String labelSession = 'DMP-SESSION-v1';
const String qrPrefix = 'dmesh:1:';

const int capabilityRelay = 1 << 0;
const int capabilityLocation = 1 << 1;

enum Priority {
  low(0),
  normal(1),
  high(2),
  emergency(3);

  const Priority(this.code);
  final int code;

  static Priority? fromCode(int code) => code >= 0 && code < values.length ? values[code] : null;
}

enum RecipientRule { required, none, optional }

enum MessageType {
  directMessage(
    1,
    'DIRECT_MESSAGE',
    RecipientRule.required,
    Priority.normal,
    Duration(hours: 72),
    16,
  ),
  publicBroadcast(
    2,
    'PUBLIC_BROADCAST',
    RecipientRule.none,
    Priority.normal,
    Duration(hours: 12),
    16,
  ),
  sosAlert(3, 'SOS_ALERT', RecipientRule.none, Priority.emergency, Duration(hours: 24), 16),
  sosUpdate(4, 'SOS_UPDATE', RecipientRule.none, Priority.emergency, Duration(hours: 24), 16),
  sosCancel(5, 'SOS_CANCEL', RecipientRule.none, Priority.emergency, Duration(hours: 24), 16),
  locationShare(
    6,
    'LOCATION_SHARE',
    RecipientRule.optional,
    Priority.normal,
    Duration(hours: 24),
    16,
  ),
  deliveryAck(7, 'DELIVERY_ACK', RecipientRule.required, Priority.high, Duration(hours: 72), 16),
  readAck(8, 'READ_ACK', RecipientRule.required, Priority.high, Duration(hours: 72), 16),
  peerAnnouncement(9, 'PEER_ANNOUNCEMENT', RecipientRule.none, Priority.low, Duration(hours: 6), 4),
  syncRequest(10, 'SYNC_REQUEST', RecipientRule.required, Priority.high, Duration(minutes: 2), 0),
  syncResponse(11, 'SYNC_RESPONSE', RecipientRule.required, Priority.high, Duration(minutes: 2), 0),
  safetyStatus(12, 'SAFETY_STATUS', RecipientRule.none, Priority.high, Duration(hours: 72), 16);

  const MessageType(
    this.code,
    this.wireName,
    this.recipientRule,
    this.maxPriority,
    this.maxLifetime,
    this.maxHops,
  );

  final int code;
  final String wireName;
  final RecipientRule recipientRule;
  final Priority maxPriority;
  final Duration maxLifetime;
  final int maxHops;

  /// Link-scoped types are never stored for relay and never forwarded.
  bool get isLinkScoped => this == syncRequest || this == syncResponse;

  bool get isEmergency => this == sosAlert || this == sosUpdate || this == sosCancel;

  static MessageType? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

enum FrameType {
  hello(1),
  auth(2),
  envelope(3),
  error(4),
  bye(5);

  const FrameType(this.code);
  final int code;

  static FrameType? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

enum LinkError {
  unsupportedVersion(1),
  authFailed(2),
  malformed(3),
  rateLimited(4),
  blocked(5);

  const LinkError(this.code);
  final int code;

  static LinkError? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

enum SosCategory {
  medical(1),
  floodRescue(2),
  trappedPerson(3),
  fire(4),
  foodShortage(5),
  waterShortage(6),
  shelterNeeded(7),
  missingPerson(8),
  other(9);

  const SosCategory(this.code);
  final int code;

  static SosCategory? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

/// Codes 1–4 travel in SOS_UPDATE. [cancelled] is reached through SOS_CANCEL
/// and [expired] through time; neither is valid inside an SOS_UPDATE.
enum SosStatus {
  active(1),
  assistanceOffered(2),
  assistanceReported(3),
  resolvedBySender(4),
  cancelled(5),
  expired(6);

  const SosStatus(this.code);
  final int code;

  bool get isTerminal => this == resolvedBySender || this == cancelled || this == expired;

  /// Statuses only the author of the SOS may set.
  bool get ownerOnly => this == active || this == resolvedBySender;

  static SosStatus? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

enum SafetyState {
  safe(1),
  needAssistance(2),
  injured(3),
  atShelter(4),
  lookingForFamily(5);

  const SafetyState(this.code);
  final int code;

  static SafetyState? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}

enum LocationSource {
  gnss(1),
  manual(2);

  const LocationSource(this.code);
  final int code;

  static LocationSource? fromCode(int code) {
    for (final t in values) {
      if (t.code == code) return t;
    }
    return null;
  }
}
