import 'package:spazasure/home/controller/scanner_notifier.dart';
import 'package:spazasure/home/view/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class MobileScannerScreen extends ConsumerStatefulWidget {
  const MobileScannerScreen({super.key});

  @override
  ConsumerState<MobileScannerScreen> createState() =>
      _MobileScannerScreenState();
}

class _MobileScannerScreenState extends ConsumerState<MobileScannerScreen> {
  bool _isLoading = false;
  Barcode? _barcode;
  bool _barcodeDetected = false;

  final MobileScannerController _controller =
      MobileScannerController(autoStart: false); // Manual start

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void Function(void Function())? _setModalState;

  void _showScannerModalSheet() {
    setState(() {
      _isLoading = true;
      _barcode = null;
      _barcodeDetected = false;
    });
    ref.read(scannedProductProvider.notifier).state = null;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            _setModalState = setModalState;
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding:
                      const EdgeInsets.only(left: 30, right: 30, bottom: 160),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      _barcodeDetected
                          ? _buildDetectedBarcodeView()
                          : Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: MobileScanner(
                                  controller: _controller,
                                  fit: BoxFit.cover,
                                  onDetect: _handleBarcode,
                                ),
                              ),
                            ),
                      const SizedBox(height: 17),
                      GestureDetector(
                        onTap: () async {
                          if (_barcodeDetected) {
                            setModalState(() {
                              _barcodeDetected = false;
                              _barcode = null;
                            });
                            ref.read(scannedProductProvider.notifier).state =
                                null;
                            await _controller.start();
                          } else {
                            await _controller.stop();
                            if (context.mounted) Navigator.of(context).pop();
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 370,
                            height: 70,
                            color: Colors.black,
                            child: const Center(
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    ).then((_) async {
      _setModalState = null;
      await _controller.stop();
      setState(() => _isLoading = false);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _controller.start();
    });
  }

  void _handleBarcode(BarcodeCapture barcodes) {
    final detected = barcodes.barcodes.firstOrNull;
    if (mounted && detected != null && detected.rawValue != _barcode?.rawValue) {
      _barcode = detected;
      _setModalState?.call(() => _barcodeDetected = true);
      ref
          .read(scannerNotifierProvider.notifier)
          .verifyBarcode(_barcode!.rawValue!)
          .then((_) => _setModalState?.call(() {})); // force modal to re-render after lookup
      _controller.stop();
    }
  }

  Widget _buildDetectedBarcodeView() {
    final product = ref.watch(scannedProductProvider);
    final isLookingUp = ref.watch(scannerNotifierProvider);

    Widget body;
    if (isLookingUp) {
      body = const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.black),
            SizedBox(height: 12),
            Text('Looking up productâ€¦',
                style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      );
    } else if (product?.productBarcode != null) {
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                height: 80,
                width: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: const Color(0xFFF0F0F0),
                  image: (product?.productImage.isNotEmpty ?? false)
                      ? DecorationImage(
                          image: NetworkImage(product!.productImage),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: (product?.productImage.isEmpty ?? true)
                    ? const Icon(Icons.inventory_2_outlined,
                        color: Colors.grey, size: 32)
                    : null,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.productName ?? '',
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product?.productBrand.isNotEmpty ?? false)
                      Text(
                        product!.productBrand,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              _controller.stop();
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: product!),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 180,
                height: 50,
                color: Colors.black,
                child: const Center(
                  child: Text(
                    "View Product",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      // Not found
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded,
                size: 34, color: Colors.red.shade400),
          ),
          const SizedBox(height: 12),
          const Text(
            'Product not found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'We couldn\'t find a match for this product.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return Container(
      width: 370,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          ref.watch(scannedProductProvider)?.productName ?? 'No product scanned',
        ),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                ),
                onPressed: _showScannerModalSheet,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.qr_code_scanner, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Scan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
