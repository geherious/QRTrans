import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'send_screen.dart';

/// The Send screen — lets the user pick a file then start the slideshow.
///
/// Still a [StatefulWidget] because we track which file has been picked
/// ([_pickedFile]) and whether a pick is in progress ([_isPicking]).
class PrepareSendScreen extends StatefulWidget {
  const PrepareSendScreen({super.key});

  @override
  State<PrepareSendScreen> createState() => _PrepareSendScreenState();
}

class _PrepareSendScreenState extends State<PrepareSendScreen> {
  PlatformFile? _pickedFile;
  Uint8List? _pickedFileData;

  bool _isPicking = false;

  Future<void> _pickFile() async {
    setState(() => _isPicking = true);

    try {
      FilePickerResult? result = await FilePicker.pickFiles(withData: true);

      if (!mounted) return;

      if (result != null && result.files.isNotEmpty) {
        var file = result.files.first;

        _pickedFileData = file.bytes;

        if (_pickedFileData != null) {
          setState(() => _pickedFile = result.files.first);
        }
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _handleStart() {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file first.')),
      );
      return;
    }

    if (_pickedFileData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't get file dat")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SendScreen(fileData: _pickedFileData!),
      ),
    );
  }

  /// Formats raw bytes into a human-readable string (e.g. "1.4 MB").
  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send'),
        backgroundColor: colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Home',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            // ── File picker area ──────────────────────────────────────────
            // A tappable card that either shows the "choose file" prompt or
            // the details of the already-picked file.
            InkWell(
              onTap: _isPicking ? null : _pickFile,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _pickedFile != null
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _pickedFile != null
                      ? colorScheme.primaryContainer
                      : colorScheme.surfaceContainerLow,
                ),
                child: _isPicking
                    // ── Picking in progress ─────────────────────────────
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Opening file picker…'),
                          ],
                        ),
                      )
                    : _pickedFile == null
                        // ── No file chosen yet ──────────────────────────
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.upload_file,
                                size: 56,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Tap to choose a file',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Any file type accepted',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          )
                        // ── File chosen — show details ──────────────────
                        : Row(
                            children: [
                              // File-type icon
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.insert_drive_file,
                                  color: colorScheme.onPrimaryContainer,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Filename + size
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _pickedFile!.name,
                                      style: theme.textTheme.titleSmall,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 2,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatSize(_pickedFile!.size),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Tap-to-replace hint
                              Icon(
                                Icons.swap_horiz,
                                color: colorScheme.primary,
                              ),
                            ],
                          ),
              ),
            ),

            // ── "Change file" text link shown only when a file is picked ──
            if (_pickedFile != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Choose a different file'),
                ),
              ),
            ],

            const Spacer(),

            // ── Start Button ──────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: _isPicking ? null : _handleStart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}