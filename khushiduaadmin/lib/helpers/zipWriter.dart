/// Builds a .zip archive in memory, storing files without compression.
///
/// Enough for bundling images, which are already compressed, without a
/// package dependency. Pure Dart, so it can be unit tested.
library;

import 'dart:convert';
import 'dart:typed_data';

class ZipWriter {
  final List<_Entry> _entries = [];
  final BytesBuilder _body = BytesBuilder(copy: false);

  /// Adds a file at [path] (use `/` between folders). A path already added
  /// gets a numbered name rather than a second entry under the same name.
  void add(String path, List<int> bytes, {DateTime? modified}) {
    final name = _unique(path);
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final entry = _Entry(
      name: utf8.encode(name),
      crc: crc32(data),
      size: data.length,
      offset: _body.length,
      dosTime: _dosTime(modified ?? DateTime.now()),
    );
    _entries.add(entry);
    _body
      ..add(_localHeader(entry))
      ..add(entry.name)
      ..add(data);
  }

  bool get isEmpty => _entries.isEmpty;
  int get length => _entries.length;

  /// The finished archive.
  Uint8List finish() {
    final out = BytesBuilder(copy: false)..add(_body.toBytes());
    final centralStart = out.length;
    for (final e in _entries) {
      out
        ..add(_centralHeader(e))
        ..add(e.name);
    }
    final centralSize = out.length - centralStart;
    final end = ByteData(22)
      ..setUint32(0, 0x06054b50, Endian.little)
      ..setUint16(8, _entries.length, Endian.little)
      ..setUint16(10, _entries.length, Endian.little)
      ..setUint32(12, centralSize, Endian.little)
      ..setUint32(16, centralStart, Endian.little);
    out.add(end.buffer.asUint8List());
    return out.toBytes();
  }

  final Set<String> _names = {};

  String _unique(String path) {
    if (_names.add(path)) return path;
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf('/');
    final hasExt = dot > slash + 1;
    final stem = hasExt ? path.substring(0, dot) : path;
    final ext = hasExt ? path.substring(dot) : '';
    for (var i = 2;; i++) {
      final candidate = '$stem ($i)$ext';
      if (_names.add(candidate)) return candidate;
    }
  }

  // General purpose flag bit 11: names are UTF-8.
  static const int _utf8Flag = 0x0800;

  static Uint8List _localHeader(_Entry e) {
    final h = ByteData(30)
      ..setUint32(0, 0x04034b50, Endian.little)
      ..setUint16(4, 20, Endian.little) // version needed
      ..setUint16(6, _utf8Flag, Endian.little)
      ..setUint16(8, 0, Endian.little) // stored
      ..setUint32(10, e.dosTime, Endian.little)
      ..setUint32(14, e.crc, Endian.little)
      ..setUint32(18, e.size, Endian.little)
      ..setUint32(22, e.size, Endian.little)
      ..setUint16(26, e.name.length, Endian.little)
      ..setUint16(28, 0, Endian.little);
    return h.buffer.asUint8List();
  }

  static Uint8List _centralHeader(_Entry e) {
    final h = ByteData(46)
      ..setUint32(0, 0x02014b50, Endian.little)
      ..setUint16(4, 20, Endian.little) // version made by
      ..setUint16(6, 20, Endian.little) // version needed
      ..setUint16(8, _utf8Flag, Endian.little)
      ..setUint16(10, 0, Endian.little) // stored
      ..setUint32(12, e.dosTime, Endian.little)
      ..setUint32(16, e.crc, Endian.little)
      ..setUint32(20, e.size, Endian.little)
      ..setUint32(24, e.size, Endian.little)
      ..setUint16(28, e.name.length, Endian.little)
      ..setUint32(42, e.offset, Endian.little);
    return h.buffer.asUint8List();
  }

  /// MS-DOS time in the low half, date in the high half.
  static int _dosTime(DateTime t) {
    final year = t.year < 1980 ? 1980 : t.year;
    final time = (t.hour << 11) | (t.minute << 5) | (t.second ~/ 2);
    final date = ((year - 1980) << 9) | (t.month << 5) | t.day;
    return (date << 16) | time;
  }
}

class _Entry {
  _Entry({
    required this.name,
    required this.crc,
    required this.size,
    required this.offset,
    required this.dosTime,
  });

  final List<int> name;
  final int crc;
  final int size;
  final int offset;
  final int dosTime;
}

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

/// The CRC-32 a zip entry carries.
int crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc = _crcTable[(crc ^ b) & 0xFF] ^ (crc >> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}
