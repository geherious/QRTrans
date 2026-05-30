import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qrtrans/logic/qr_data.dart';
import 'package:qrtrans/logic/qr_data_converter.dart';
import 'package:qrtrans/logic/qr_sender_sequencer.dart';
import 'package:qr_flutter/qr_flutter.dart';

class SendScreen extends StatefulWidget {
  final Uint8List fileData;

  const SendScreen({super.key, required this.fileData});

  @override
  State<SendScreen> createState() => _SendScreenState();
}

class _SendScreenState extends State<SendScreen> {

  late Iterator<QrCode> _iterator;
  QrCode? _current;
  int _currentIndex = 0;
  late int _total;
  bool _hasNext = true;

  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    final sequencer = QrSenderSequencer.fromBytes(widget.fileData);
    _iterator = sequencer.getQrCodes().iterator;
    _total = sequencer.total + 1;
    _advance();
  }

  void _advance() {
    if (_iterator.moveNext()) {
      setState(() {
        _current = _iterator.current;
        _hasNext = _currentIndex < (_total - 1);
      });
    } else {
      setState(() => _hasNext = false);
    }
  }

  void _next() {
    if (_hasNext) {
      _currentIndex++;
      _advance();
    }
  }

  void _onQrDetected(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;

      try {
        final packet = QrDataConverter.fromQrString(raw);

        if (packet.packetType == PacketType.ack &&
            packet.sequenceNumber == _currentIndex) {
          _next();

          return;
        } else if (packet.packetType == PacketType.done) {
          setState(() {
            _currentIndex++;
            _isDone = true;
          });
        }
      } catch (ex) {
        print(ex);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = !_hasNext;

    return Scaffold(
      appBar: AppBar(
        title: Text("Sending", overflow: TextOverflow.ellipsis),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _currentIndex / _total,
            minHeight: 6,
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          SizedBox.shrink(
            child: MobileScanner(
              onDetect: _onQrDetected),
          ),
          Expanded(
            child: _isDone
                  ? _buildSuccessImage()
                  : (_current == null
                      ? const CircularProgressIndicator()
                      : QrImageView.withQr(
                          qr: _current!,
                          backgroundColor: Colors.white,
                        )),
          ),

          // ── Next / Done button ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: ElevatedButton.icon(
              // Disable the button with null if on the last slide and we're
              // handling "Done" separately below.
              onPressed: isLast ? _handleDone : _next,
              icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
              label: Text(isLast ? 'Done' : 'Next'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

   Widget _buildSuccessImage() {
    // Use any widget you like: Icon, Image.asset, etc.
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, size: 100, color: Colors.green),
          SizedBox(height: 16),
          Text('Transmission complete!', style: TextStyle(fontSize: 18)),
        ],
      ),
    );
  }

  void _handleDone() {
    Navigator.pop(context);
  }
}