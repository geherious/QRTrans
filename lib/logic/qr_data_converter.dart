import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:qrtrans/logic/qr_data.dart';

class QrDataConverter {
  /// Returns a base64 string ready to encode into a QR code.
  static String toQrString(QrData data) {
    return base64.encode(toQrDataBytes(data));
  }

  /// Parses a base64 string scanned from a QR code.
  static QrData fromQrString(String encoded) {
    return fromQrDataBytes(base64.decode(encoded));
  }

  static Uint8List toQrDataBytes(QrData data) {
    var dataWithoutCrcSize = 4 + 1 + 4 + data.payloadLength;
    final buffer = ByteData(dataWithoutCrcSize + 4);
    int offset = 0;

    buffer.setUint32(offset, data.sequenceNumber, Endian.big); offset += 4;
    buffer.setUint8(offset, data.packetType.index);             offset += 1;
    buffer.setUint32(offset, data.payloadLength, Endian.big);  offset += 4;

    for (int i = 0; i < data.payloadLength; i++) {
      buffer.setUint8(offset + i, data.payload[i]);
    }
    offset += data.payloadLength;

    final raw = Uint8List.sublistView(
      buffer,
      0,
      dataWithoutCrcSize,
    );

    final crc32 = getCrc32(raw);
    buffer.setUint32(offset, crc32, Endian.big); offset += 4;

    return buffer.buffer.asUint8List(0, offset);
    }

  static QrData fromQrDataBytes(Uint8List bytes) {
    final buffer = ByteData.sublistView(bytes);
    int offset = 0;

    final seq  = buffer.getUint32(offset, Endian.big);                 offset += 4;
    final type = PacketType.values[buffer.getUint8(offset)];            offset += 1;
    final len  = buffer.getUint32(offset, Endian.big);                  offset += 4;

    final payload = Uint8List.sublistView(bytes, offset, offset + len); offset += len;

    final expectedCrc = getCrc32(bytes.sublist(0, offset));
    final actualCrc   = buffer.getUint32(offset, Endian.big);
    if (expectedCrc != actualCrc) {
      throw FormatException('CRC mismatch: expected $expectedCrc, got $actualCrc');
    }

    return QrData(seq, type, len, payload);
  }
}