import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qrtrans/logic/qr_data.dart';
import 'package:qrtrans/logic/qr_data_converter.dart';

class ReceiveScreen extends StatefulWidget {
  const ReceiveScreen({super.key});

  @override
  State<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends State<ReceiveScreen> {
  late MobileScannerController _controller;

  int _expectedSequence = 0;
  QrCode? _currentQr;
  bool _isLast = false;

  final _builder = BytesBuilder(copy: false);

  @override
  void initState() {
    super.initState();
    // Create controller with front camera
    _controller = MobileScannerController(
      facing: CameraFacing.front,
    );
  }

   @override
    void dispose() {
      _controller.dispose();
      super.dispose();
    }

  void _onQrDetected(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;

      try {
        final packet = QrDataConverter.fromQrString(raw);

        if (packet.packetType == PacketType.data &&
            packet.sequenceNumber == _expectedSequence) {
          var qrData = QrData(packet.sequenceNumber, PacketType.ack, 0, Uint8List(0));
          var qrDataString = QrDataConverter.toQrString(qrData);

          _builder.add(packet.payload);

          var qr = QrCode.fromData(
            data: qrDataString,
            errorCorrectLevel: QrErrorCorrectLevel.L,
          );

          setState(() {
            _expectedSequence = _expectedSequence + 1;
            _currentQr = qr;
          });

          return;
        } else if (packet.packetType == PacketType.done) {
          var qrData = QrData(packet.sequenceNumber, PacketType.done, 0, Uint8List(0));
          var qrDataString = QrDataConverter.toQrString(qrData);

          var qr = QrCode.fromData(
            data: qrDataString,
            errorCorrectLevel: QrErrorCorrectLevel.L,
          );

          setState(() {
            _expectedSequence = _expectedSequence + 1;
            _currentQr = qr;
            _isLast = true;
          });
        }
      } catch (ex) {
        print(ex);
      }
    }
  }

  Future<void> saveFileWithPicker() async {
    try {
      var bytes = _builder.toBytes();

      String? outputPath = await FilePicker.saveFile(
        bytes: bytes,
        dialogTitle: 'Save your file',
      );

      if (outputPath == null) {
        return;
      }

      print("File saved successfully to: $outputPath");
    } catch (e) {
      print("An error occurred during saving: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Receiving", overflow: TextOverflow.ellipsis),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          SizedBox.shrink(
            child: MobileScanner(
              onDetect: _onQrDetected,
              controller: _controller)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _currentQr == null
                  ? const Text("Waiting for input")
                  : QrImageView.withQr(
                      qr: _currentQr!,
                      backgroundColor: Colors.white,
                    ),
            ),
          ),

          Text('expected code number: $_expectedSequence'),

          // ── Next / Done button ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: _isLast == true
                ? ElevatedButton.icon(
                    onPressed: saveFileWithPicker,
                    label: Text("Save"),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
