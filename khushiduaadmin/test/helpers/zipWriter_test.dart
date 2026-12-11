import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:khushiduaadmin/helpers/zipWriter.dart';

void main() {
  test('crc32 matches the standard check value', () {
    expect(crc32(ascii.encode('123456789')), 0xCBF43926);
    expect(crc32(const []), 0);
  });

  test('writes headers, central directory and end record', () {
    final zip = ZipWriter()
      ..add('a/one.txt', ascii.encode('hello'))
      ..add('a/one.txt', ascii.encode('again'));
    final bytes = zip.finish();
    final data = ByteData.sublistView(bytes);

    expect(data.getUint32(0, Endian.little), 0x04034b50);
    final end = bytes.length - 22;
    expect(data.getUint32(end, Endian.little), 0x06054b50);
    expect(data.getUint16(end + 10, Endian.little), 2);
    final centralStart = data.getUint32(end + 16, Endian.little);
    expect(data.getUint32(centralStart, Endian.little), 0x02014b50);

    // The repeated name was renamed rather than duplicated.
    final text = latin1.decode(bytes);
    expect(text, contains('a/one (2).txt'));
    expect(zip.length, 2);
  });
}
