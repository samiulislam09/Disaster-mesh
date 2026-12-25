/// Reasons a frame or envelope is rejected (specification §8).
enum Reject {
  malformed,
  oversized,
  unsupportedVersion,
  unsupportedType,
  invalidField,
  invalidRecipient,
  hopLimit,
  expired,
  fromFuture,
  duplicate,
  blocked,
  rateLimited,
  invalidSignature,
}

/// Thrown by decoders and validators. Never carries message content.
class DmpReject implements Exception {
  const DmpReject(this.reason, [this.detail = '']);

  final Reject reason;
  final String detail;

  @override
  String toString() => 'DmpReject(${reason.name}${detail.isEmpty ? '' : ': $detail'})';
}
