import 'dart:convert';
import 'dart:typed_data';

import 'reject.dart';

/// Sequential big-endian writer used by every DMP encoder.
class ByteWriter {
  final BytesBuilder _b = BytesBuilder(copy: false);

  void u8(int v) => _b.addByte(v & 0xff);

  void u16(int v) {
    _b.addByte((v >> 8) & 0xff);
    _b.addByte(v & 0xff);
  }

  void u32(int v) {
    final d = ByteData(4)..setUint32(0, v);
    _b.add(d.buffer.asUint8List());
  }

  void i32(int v) {
    final d = ByteData(4)..setInt32(0, v);
    _b.add(d.buffer.asUint8List());
  }

  void u64(int v) {
    final d = ByteData(8)..setUint64(0, v);
    _b.add(d.buffer.asUint8List());
  }

  void bytes(List<int> v) => _b.add(v);

  /// `u16` length followed by UTF-8 bytes.
  void str(String v) {
    final encoded = utf8.encode(v);
    if (encoded.length > 0xffff) {
      throw const DmpReject(Reject.oversized, 'string too long');
    }
    u16(encoded.length);
    _b.add(encoded);
  }

  Uint8List take() => _b.toBytes();
}

/// Sequential big-endian reader. Every read is bounds checked and throws
/// [DmpReject] with [Reject.malformed] instead of a range error, so malformed
/// input can never crash a caller.
class ByteReader {
  ByteReader(this._data) : _view = ByteData.sublistView(_data);

  final Uint8List _data;
  final ByteData _view;
  int _pos = 0;

  int get remaining => _data.length - _pos;

  void _need(int n) {
    if (n < 0 || remaining < n) {
      throw const DmpReject(Reject.malformed, 'truncated');
    }
  }

  int u8() {
    _need(1);
    return _data[_pos++];
  }

  int u16() {
    _need(2);
    final v = _view.getUint16(_pos);
    _pos += 2;
    return v;
  }

  int u32() {
    _need(4);
    final v = _view.getUint32(_pos);
    _pos += 4;
    return v;
  }

  int i32() {
    _need(4);
    final v = _view.getInt32(_pos);
    _pos += 4;
    return v;
  }

  int u64() {
    _need(8);
    final v = _view.getUint64(_pos);
    _pos += 8;
    // Above 2^53-1 a value cannot be represented exactly by every
    // implementation (JavaScript numbers), and is never a legitimate
    // timestamp. Negative means the top bit was set.
    if (v < 0 || v > 0x1FFFFFFFFFFFFF) {
      throw const DmpReject(Reject.malformed, 'u64 out of range');
    }
    return v;
  }

  Uint8List bytes(int n) {
    _need(n);
    final v = Uint8List.sublistView(_data, _pos, _pos + n);
    _pos += n;
    return Uint8List.fromList(v);
  }

  Uint8List rest() => bytes(remaining);

  String str({int maxBytes = 0xffff, int minBytes = 0}) {
    final n = u16();
    if (n > maxBytes || n < minBytes) {
      throw const DmpReject(Reject.malformed, 'string length out of range');
    }
    final raw = bytes(n);
    try {
      return const Utf8Decoder(allowMalformed: false).convert(raw);
    } on FormatException {
      throw const DmpReject(Reject.malformed, 'invalid UTF-8');
    }
  }

  /// Fails when unread bytes remain.
  void end() {
    if (remaining != 0) {
      throw const DmpReject(Reject.malformed, 'trailing bytes');
    }
  }
}

const _hexDigits = '0123456789abcdef';

String hexEncode(List<int> bytes) {
  final out = StringBuffer();
  for (final b in bytes) {
    out
      ..write(_hexDigits[(b >> 4) & 0xf])
      ..write(_hexDigits[b & 0xf]);
  }
  return out.toString();
}

Uint8List hexDecode(String hex) {
  if (hex.length.isOdd) throw const FormatException('odd hex length');
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

bool bytesEqual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

bool isAllZero(List<int> a) {
  var acc = 0;
  for (final b in a) {
    acc |= b;
  }
  return acc == 0;
}

/// Lexicographic comparison of two byte strings.
int compareBytes(List<int> a, List<int> b) {
  final n = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < n; i++) {
    final d = a[i] - b[i];
    if (d != 0) return d;
  }
  return a.length - b.length;
}

Uint8List concatBytes(List<List<int>> parts) {
  final b = BytesBuilder(copy: false);
  for (final p in parts) {
    b.add(p);
  }
  return b.toBytes();
}

Uint8List asciiBytes(String s) => Uint8List.fromList(ascii.encode(s));
