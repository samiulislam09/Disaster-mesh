import 'dart:typed_data';

import '../../security/identity.dart';
import 'bytes.dart';
import 'constants.dart';
import 'reject.dart';

const int _unknownAccuracy = 0xFFFFFFFF;

/// A position fix (specification §4.1). Coordinates are stored as degrees
/// ×10⁷ so encoding is exact and deterministic.
class GeoPoint {
  const GeoPoint({
    required this.latE7,
    required this.lonE7,
    required this.accuracyDm,
    required this.capturedAt,
    required this.source,
  });

  factory GeoPoint.fromDegrees({
    required double latitude,
    required double longitude,
    double? accuracyMeters,
    required int capturedAt,
    required LocationSource source,
  }) {
    if (!latitude.isFinite || !longitude.isFinite || latitude.abs() > 90 || longitude.abs() > 180) {
      throw ArgumentError('coordinates out of range');
    }
    return GeoPoint(
      latE7: (latitude * 1e7).round(),
      lonE7: (longitude * 1e7).round(),
      accuracyDm: accuracyMeters == null || !accuracyMeters.isFinite || accuracyMeters < 0
          ? null
          : (accuracyMeters * 10).round().clamp(0, _unknownAccuracy - 1),
      capturedAt: capturedAt,
      source: source,
    );
  }

  final int latE7;
  final int lonE7;

  /// Horizontal accuracy in decimetres, null when unknown.
  final int? accuracyDm;
  final int capturedAt;
  final LocationSource source;

  double get latitude => latE7 / 1e7;
  double get longitude => lonE7 / 1e7;
  double? get accuracyMeters => accuracyDm == null ? null : accuracyDm! / 10;

  void write(ByteWriter w) {
    w
      ..i32(latE7)
      ..i32(lonE7)
      ..u32(accuracyDm ?? _unknownAccuracy)
      ..u64(capturedAt)
      ..u8(source.code);
  }

  static GeoPoint read(ByteReader r) {
    final lat = r.i32();
    final lon = r.i32();
    final acc = r.u32();
    final at = r.u64();
    final source = LocationSource.fromCode(r.u8());
    if (lat.abs() > 900000000 || lon.abs() > 1800000000 || source == null) {
      throw const DmpReject(Reject.malformed, 'location');
    }
    return GeoPoint(
      latE7: lat,
      lonE7: lon,
      accuracyDm: acc == _unknownAccuracy ? null : acc,
      capturedAt: at,
      source: source,
    );
  }
}

int _flags(ByteReader r) {
  final f = r.u8();
  if (f & ~1 != 0) throw const DmpReject(Reject.malformed, 'reserved flag bits');
  return f;
}

String _clamp(String s, int max) => clampUtf8(s, max);

class TextBody {
  const TextBody(this.text);
  final String text;

  Uint8List encode() => (ByteWriter()..str(_clamp(text, 2000))).take();

  static TextBody decode(Uint8List data) {
    final r = ByteReader(data);
    final text = r.str(maxBytes: 2000, minBytes: 1);
    r.end();
    return TextBody(text);
  }
}

class PublicBroadcastPayload {
  const PublicBroadcastPayload({required this.senderName, required this.text});
  final String senderName;
  final String text;

  Uint8List encode() =>
      (ByteWriter()
            ..str(_clamp(senderName, 64))
            ..str(_clamp(text, 1000)))
          .take();

  static PublicBroadcastPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final name = r.str(maxBytes: 64);
    final text = r.str(maxBytes: 1000, minBytes: 1);
    r.end();
    return PublicBroadcastPayload(senderName: name, text: text);
  }
}

class SosAlertPayload {
  const SosAlertPayload({
    required this.category,
    required this.peopleCount,
    required this.senderName,
    required this.description,
    this.location,
  });

  final SosCategory category;
  final int peopleCount;
  final GeoPoint? location;
  final String senderName;
  final String description;

  Uint8List encode() {
    final w = ByteWriter()
      ..u8(category.code)
      ..u16(peopleCount.clamp(0, 0xffff))
      ..u8(location == null ? 0 : 1);
    location?.write(w);
    w
      ..str(_clamp(senderName, 64))
      ..str(_clamp(description, 500));
    return w.take();
  }

  static SosAlertPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final category = SosCategory.fromCode(r.u8());
    if (category == null) throw const DmpReject(Reject.malformed, 'category');
    final people = r.u16();
    final flags = _flags(r);
    final location = flags & 1 != 0 ? GeoPoint.read(r) : null;
    final name = r.str(maxBytes: 64);
    final description = r.str(maxBytes: 500);
    r.end();
    return SosAlertPayload(
      category: category,
      peopleCount: people,
      location: location,
      senderName: name,
      description: description,
    );
  }
}

class SosUpdatePayload {
  const SosUpdatePayload({
    required this.emergencyId,
    required this.status,
    required this.peopleCount,
    required this.note,
    this.location,
  });

  final Uint8List emergencyId;
  final SosStatus status;
  final int peopleCount;
  final GeoPoint? location;
  final String note;

  Uint8List encode() {
    final w = ByteWriter()
      ..bytes(emergencyId)
      ..u8(status.code)
      ..u16(peopleCount.clamp(0, 0xffff))
      ..u8(location == null ? 0 : 1);
    location?.write(w);
    w.str(_clamp(note, 500));
    return w.take();
  }

  static SosUpdatePayload decode(Uint8List data) {
    final r = ByteReader(data);
    final id = r.bytes(idLength);
    final status = SosStatus.fromCode(r.u8());
    if (status == null || status.code > SosStatus.resolvedBySender.code) {
      throw const DmpReject(Reject.malformed, 'status');
    }
    final people = r.u16();
    final flags = _flags(r);
    final location = flags & 1 != 0 ? GeoPoint.read(r) : null;
    final note = r.str(maxBytes: 500);
    r.end();
    return SosUpdatePayload(
      emergencyId: id,
      status: status,
      peopleCount: people,
      location: location,
      note: note,
    );
  }
}

class SosCancelPayload {
  const SosCancelPayload({required this.emergencyId, required this.reason});
  final Uint8List emergencyId;
  final String reason;

  Uint8List encode() =>
      (ByteWriter()
            ..bytes(emergencyId)
            ..str(_clamp(reason, 200)))
          .take();

  static SosCancelPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final id = r.bytes(idLength);
    final reason = r.str(maxBytes: 200);
    r.end();
    return SosCancelPayload(emergencyId: id, reason: reason);
  }
}

/// Public LOCATION_SHARE payload.
class PublicLocationPayload {
  const PublicLocationPayload({
    required this.senderName,
    required this.location,
    required this.note,
  });
  final String senderName;
  final GeoPoint location;
  final String note;

  Uint8List encode() {
    final w = ByteWriter()..str(_clamp(senderName, 64));
    location.write(w);
    w.str(_clamp(note, 200));
    return w.take();
  }

  static PublicLocationPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final name = r.str(maxBytes: 64);
    final location = GeoPoint.read(r);
    final note = r.str(maxBytes: 200);
    r.end();
    return PublicLocationPayload(senderName: name, location: location, note: note);
  }
}

/// Plaintext of a sealed LOCATION_SHARE.
class PrivateLocationBody {
  const PrivateLocationBody({required this.location, required this.note});
  final GeoPoint location;
  final String note;

  Uint8List encode() {
    final w = ByteWriter();
    location.write(w);
    w.str(_clamp(note, 200));
    return w.take();
  }

  static PrivateLocationBody decode(Uint8List data) {
    final r = ByteReader(data);
    final location = GeoPoint.read(r);
    final note = r.str(maxBytes: 200);
    r.end();
    return PrivateLocationBody(location: location, note: note);
  }
}

class AckPayload {
  const AckPayload(this.ids);
  final List<Uint8List> ids;

  Uint8List encode() {
    if (ids.isEmpty || ids.length > maxAckIds) {
      throw ArgumentError('an acknowledgement carries 1..$maxAckIds ids');
    }
    final w = ByteWriter()..u8(ids.length);
    for (final id in ids) {
      w.bytes(id);
    }
    return w.take();
  }

  static AckPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final n = r.u8();
    if (n < 1 || n > maxAckIds) throw const DmpReject(Reject.malformed, 'ack count');
    final ids = [for (var i = 0; i < n; i++) r.bytes(idLength)];
    r.end();
    return AckPayload(ids);
  }
}

class SafetyStatusPayload {
  const SafetyStatusPayload({
    required this.status,
    required this.senderName,
    required this.note,
    this.location,
  });

  final SafetyState status;
  final GeoPoint? location;
  final String senderName;
  final String note;

  Uint8List encode() {
    final w = ByteWriter()
      ..u8(status.code)
      ..u8(location == null ? 0 : 1);
    location?.write(w);
    w
      ..str(_clamp(senderName, 64))
      ..str(_clamp(note, 200));
    return w.take();
  }

  static SafetyStatusPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final status = SafetyState.fromCode(r.u8());
    if (status == null) throw const DmpReject(Reject.malformed, 'status');
    final flags = _flags(r);
    final location = flags & 1 != 0 ? GeoPoint.read(r) : null;
    final name = r.str(maxBytes: 64);
    final note = r.str(maxBytes: 200);
    r.end();
    return SafetyStatusPayload(status: status, location: location, senderName: name, note: note);
  }
}

class SyncRequestPayload {
  const SyncRequestPayload({required this.sessionTag, required this.more, required this.ids});
  final Uint8List sessionTag;
  final bool more;
  final List<Uint8List> ids;

  Uint8List encode() {
    final w = ByteWriter()
      ..bytes(sessionTag)
      ..u8(more ? 1 : 0)
      ..u16(ids.length);
    for (final id in ids) {
      w.bytes(id);
    }
    return w.take();
  }

  static SyncRequestPayload decode(Uint8List data) {
    final r = ByteReader(data);
    final tag = r.bytes(8);
    final flags = _flags(r);
    final n = r.u16();
    if (n > syncPageSize) throw const DmpReject(Reject.malformed, 'sync count');
    final ids = [for (var i = 0; i < n; i++) r.bytes(idLength)];
    r.end();
    return SyncRequestPayload(sessionTag: tag, more: flags & 1 != 0, ids: ids);
  }
}

class SyncResponsePayload {
  const SyncResponsePayload({required this.sessionTag, required this.ids});
  final Uint8List sessionTag;
  final List<Uint8List> ids;

  Uint8List encode() {
    final w = ByteWriter()
      ..bytes(sessionTag)
      ..u16(ids.length);
    for (final id in ids) {
      w.bytes(id);
    }
    return w.take();
  }

  static SyncResponsePayload decode(Uint8List data) {
    final r = ByteReader(data);
    final tag = r.bytes(8);
    final n = r.u16();
    if (n > syncPageSize) throw const DmpReject(Reject.malformed, 'sync count');
    final ids = [for (var i = 0; i < n; i++) r.bytes(idLength)];
    r.end();
    return SyncResponsePayload(sessionTag: tag, ids: ids);
  }
}
