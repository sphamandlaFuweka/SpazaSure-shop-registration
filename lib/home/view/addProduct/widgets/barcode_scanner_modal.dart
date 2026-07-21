import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Opens a barcode scanner modal.
/// Returns the scanned barcode string, or null if cancelled.
/// [defaultValue] pre-fills the result (used on edit screen).
Future<String?> showBarcodeScannerModal(
  BuildContext context, {
  String defaultValue = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BarcodeScannerModal(defaultValue: defaultValue),
  );
}

enum _ScanState { live, result }

class _BarcodeScannerModal extends StatefulWidget {
  final String defaultValue;
  const _BarcodeScannerModal({required this.defaultValue});

  @override
  State<_BarcodeScannerModal> createState() => _BarcodeScannerModalState();
}

class _BarcodeScannerModalState extends State<_BarcodeScannerModal> {
  late final MobileScannerController _controller;
  _ScanState _state = _ScanState.live;
  String _result = '';

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(autoStart: true);
    if (widget.defaultValue.isNotEmpty) {
      _result = widget.defaultValue;
      _state = _ScanState.result;
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _rescan() {
    setState(() {
      _result = '';
      _state = _ScanState.live;
    });
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.65,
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
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _state == _ScanState.result ? 'Scan Result' : 'Scan Barcode',
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
          ),

          // ── Main area ────────────────────────────────────────────────
          Expanded(
            child: _state == _ScanState.live
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: MobileScanner(
                        controller: _controller,
                        fit: BoxFit.cover,
                        onDetect: (capture) {
                          final barcode = capture.barcodes.firstOrNull;
                          if (barcode?.rawValue != null) {
                            _controller.stop();
                            setState(() {
                              _result = barcode!.rawValue!;
                              _state = _ScanState.result;
                            });
                          }
                        },
                      ),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code,
                            size: 48, color: Colors.black38),
                        const SizedBox(height: 16),
                        Text(
                          _result,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                              letterSpacing: 1.2),
                        ),
                      ],
                    ),
                  ),
          ),

          // ── Buttons ───────────────────────────────────────────────────
          const SizedBox(height: 16),
          if (_state == _ScanState.live)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const Text(
                    'Align barcode within the frame',
                    style: TextStyle(color: Colors.black45, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        _controller.stop();
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Colors.black12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.black54)),
                    ),
                  ),
                ],
              ),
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
}
