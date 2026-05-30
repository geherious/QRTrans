import 'dart:typed_data';

class QrData {
  final int sequenceNumber;
  final PacketType packetType;
  final int payloadLength;
  final Uint8List payload;

  QrData(this.sequenceNumber, this.packetType, this.payloadLength, this.payload);
}

enum PacketType {
  data,
  ack,
  done
}