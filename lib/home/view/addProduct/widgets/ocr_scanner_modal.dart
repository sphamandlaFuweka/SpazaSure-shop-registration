import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Opens a scanner-style modal for OCR ingredient capture.
/// Returns the recognised text, or null if cancelled.
/// [defaultValue] pre-fills the result (used on edit screen).
Future<String?> showIngredientsModal(
  BuildContext context, {
  String defaultValue = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _OcrScannerModal(defaultValue: defaultValue),
  );
}

enum _ScanState { ready, processing, result }

class _OcrScannerModal extends StatefulWidget {
  final String defaultValue;
  const _OcrScannerModal({required this.defaultValue});

  @override
  State<_OcrScannerModal> createState() => _OcrScannerModalState();
}

class _OcrScannerModalState extends State<_OcrScannerModal> {
  _ScanState _state = _ScanState.ready;
  String _result = '';

  @override
  void initState() {
    super.initState();
    if (widget.defaultValue.isNotEmpty) {
      _result = widget.defaultValue;
      _state = _ScanState.result;
    }
  }

  Future<void> _capture() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() => _state = _ScanState.processing);

    try {
      final recognizer = TextRecognizer();
      final recognized =
          await recognizer.processImage(InputImage.fromFilePath(picked.path));
      await recognizer.close();

      try {
        await File(picked.path).delete();
      } catch (_) {}

      final text = recognized.text.trim();
      setState(() {
        _result = text.isEmpty ? 'No text detected — try again' : text;
        _state = _ScanState.result;
      });
    } catch (e) {
      setState(() {
        _result = 'Could not read text — try again';
        _state = _ScanState.result;
      });
    }
  }

  void _rescan() {
    setState(() {
      _result = '';
      _state = _ScanState.ready;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // title
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              _state == _ScanState.result ? 'Scan Result' : 'Scan Ingredients',
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
          ),

          // ── Main area ────────────────────────────────────────────────
          Expanded(
            child: _state == _ScanState.ready
                ? _buildReadyView()
                : _state == _ScanState.processing
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.black54),
                            SizedBox(height: 16),
                            Text('Reading ingredients…',
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 14)),
                          ],
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            _result,
                            style: const TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: Colors.black87),
                          ),
                        ),
                      ),
          ),

          // ── Buttons ───────────────────────────────────────────────────
          const SizedBox(height: 16),
          if (_state == _ScanState.ready)
            Column(
              children: [
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black12, width: 4),
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 28),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: Colors.black45)),
                ),
              ],
            ),
          if (_state == _ScanState.result)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _rescan,
                          icon: const Icon(Icons.refresh,
                              size: 16, color: Colors.black54),
                          label: const Text('Scan Again',
                              style: TextStyle(color: Colors.black54)),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.black12),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _result),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding:
                                const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Use This',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(color: Colors.black45)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildReadyView() {
    return GestureDetector(
      onTap: _capture,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.document_scanner_outlined,
                size: 64, color: Colors.black26),
            SizedBox(height: 16),
            Text(
              'Point camera at ingredients label',
              style: TextStyle(color: Colors.black45, fontSize: 14),
            ),
            SizedBox(height: 8),
            Text(
              'Tap the button below to capture',
              style: TextStyle(color: Colors.black26, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
