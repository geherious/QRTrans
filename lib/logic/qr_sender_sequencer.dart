import 'dart:math';
import 'dart:typed_data';

import 'package:qr/qr.dart';
import 'package:qrtrans/logic/qr_data.dart';
import 'package:qrtrans/logic/qr_data_converter.dart';

class QrSenderSequencer
{
  int current = 0;
  int total = 0;

  final Uint8List _fullData;
  static const int _payloadBatchSize = 2000;
  
  QrSenderSequencer.fromBytes(this._fullData)
  {
    total = (_fullData.length ~/ _payloadBatchSize) + 1;
  }

  Iterable<QrCode> getQrCodes() sync*
  {
    for (int i = 0; i < total; i++)
    {
      current = i;
      var start = i * _payloadBatchSize;
      var end = min((i + 1) * _payloadBatchSize, _fullData.length);

      var length = end - start;
      var payload = Uint8List.sublistView(_fullData, start, end);

      var qrData = QrData(i, PacketType.data, length, payload);
      var qrDataString = QrDataConverter.toQrString(qrData);

      yield QrCode.fromData(data: qrDataString, errorCorrectLevel: QrErrorCorrectLevel.L);
    }

      var doneQr = QrData(current + 1, PacketType.done, 0, Uint8List(0));
      var doneQrString = QrDataConverter.toQrString(doneQr);

      yield QrCode.fromData(data: doneQrString, errorCorrectLevel: QrErrorCorrectLevel.L);
  }
}
