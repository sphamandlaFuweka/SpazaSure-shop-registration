import 'package:spazasure/home/repository/scanner_repo.dart';
import 'package:spazasure/models/product.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final scannedProductProvider = StateProvider<ProductModel?>((ref) => null);

final scannerNotifierProvider = StateNotifierProvider<ScannerNotifier, bool>(
  (ref) => ScannerNotifier(
    scannerRepository: ref.watch(scannerRepositoryProvider),
    ref: ref,
  ),
);

class ScannerNotifier extends StateNotifier<bool> {
  final ScannerRepository _scannerRepository;
  final Ref _ref;
  ScannerNotifier({
    required ScannerRepository scannerRepository,
    required Ref ref,
  }) : _scannerRepository = scannerRepository,
       _ref = ref,
       super(false);

  final barcodeResponse = '';

  Future<void> verifyBarcode(String barcode) async {
    state = true;
    // Clear previous product and productNotFound before scanning
    final response = await _scannerRepository.verifyBarcode(barcode);
    state = false;

    response.fold(
      (l) {},
      (productModel) {
        _ref
            .read(scannedProductProvider.notifier)
            .update((state) => productModel);
      },
    );
  }
}
