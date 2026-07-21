import 'dart:io';


import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/common/snackbar.dart';
import 'package:spazasure/core/providers/storage_repo.dart';
import 'package:spazasure/home/repository/addproductRepository.dart';
import 'package:spazasure/models/product.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:routemaster/routemaster.dart';

final addProductProvider =
    ChangeNotifierProvider((ref) => AddMealChangeNotifier(ref));

final getProductsProvider = FutureProvider.family((ref, String UID) {
  final postController = ref.watch(addProductProvider.notifier);
  return postController.getUserPosts(UID);
});

class AddMealChangeNotifier extends ChangeNotifier {
  final Ref ref;
  AddMealChangeNotifier(this.ref);

  ProductModel? _initial;

  ProductModel get initial => _initial ?? ProductModel.empty().copyWith();

  set initial(ProductModel initial) {
    _initial = initial;
    // Reset all overrides so the new product's values show correctly
    _productName = null;
    _productBrand = null;
    _productIngredients = null;
    _productBarcode = null;
    _productSize = null;
    _productExpiryDate = null;
    _productPrice = null;
    _storeUID = null;
    _category = null;
    _productID = null;
    _file = null;
    _file_2 = null;
    _file_3 = null;
    files.clear();
    notifyListeners();
  }

  bool get edit => initial.productID.isNotEmpty;

  String? get productImage =>
      initial.productImage.isEmpty ? null : initial.productImage;

  String? _productID;
  String get productID => _productID ?? initial.productID;
  set productID(String productID) {
    _productID = productID;
    notifyListeners();
  }

  String? _productName;
  String get productName => _productName ?? initial.productName;
  set productName(String productName) {
    _productName = productName;
    notifyListeners();
  }

  String? _productBrand;
  String get productBrand => _productBrand ?? initial.productBrand;
  set productBrand(String productBrand) {
    _productBrand = productBrand;
    notifyListeners();
  }

  String? _productIngredients;
  String get productIngredients =>
      _productIngredients ?? initial.productIngredients;
  set productIngredients(String productIngredients) {
    _productIngredients = productIngredients;
    notifyListeners();
  }

  String? _productBarcode;
  String get productBarcode =>
      (_productBarcode ?? initial.productBarcode).trim();
  set productBarcode(String productBarcode) {
    _productBarcode = productBarcode;
    notifyListeners();
  }

  String? _productSize;
  String get productSize => _productSize ?? initial.productSize;
  set productSize(String productSize) {
    _productSize = productSize;
    notifyListeners();
  }

  String? _productExpiryDate;
  String get productExpiryDate =>
      _productExpiryDate ?? initial.productExpiryDate;
  set productExpiryDate(String productExpiryDate) {
    _productExpiryDate = productExpiryDate;
    notifyListeners();
  }

  String? _productPrice;
  String get productPrice => _productPrice ?? initial.productPrice;
  set productPrice(String productPrice) {
    _productPrice = productPrice;
    notifyListeners();
  }

  String? _storeUID;
  String get storeUID => _storeUID ?? initial.storeUID;
  set storeUID(String storeUID) {
    _storeUID = storeUID;
    notifyListeners();
  }

  String? _category;
  String get category => _category ?? initial.category;
  set category(String category) {
    _category = category;
    notifyListeners();
  }

  File? _file;
  File? get file => _file;
  set file(File? file) {
    _file = file;
    notifyListeners();
  }

  File? _file_2;
  File? get file_2 => _file_2;
  set file_2(File? file_2) {
    _file_2 = file_2;
    notifyListeners();
  }

  File? _file_3;
  File? get file_3 => _file_3;
  set file_3(File? file_3) {
    _file_3 = file_3;
    notifyListeners();
  }

  File? _file_4;
  File? get file_4 => _file_4;
  set file_4(File? file_4) {
    _file_4 = file_4;
    notifyListeners();
  }

  File? _file_5;
  File? get file_5 => _file_5;
  set file_5(File? file_5) {
    _file_5 = file_5;
    notifyListeners();
  }

  File? _file_6;
  File? get file_6 => _file_6;
  set file_6(File? file_6) {
    _file_6 = file_6;
    notifyListeners();
  }

  List<File?> files = [];

  bool isSaving = false;

  bool get enabled =>
      productName.isNotEmpty &&
      productPrice.isNotEmpty &&
      productExpiryDate.isNotEmpty &&
      (productImage != null || file != null);

  ProductRepository get _repository => ref.read(productRepositoryProvider);

  StorageRepository get _storageRepository =>
      ref.watch(storageRepositoryProvider);

  //repo handles relationship between app and database

  writeProduct({
    required BuildContext context,
  }) async {
    final selectedFile = file;
    if (selectedFile == null) {
      showSnackBar(context, 'Please select an image');
      return;
    }
    if (productBarcode.isEmpty) {
      showSnackBar(context, 'Please scan the product barcode');
      return;
    }
    isSaving = true;
    notifyListeners();
    final user = ref.read(userProvider);
    String id = const Uuid().v1();

    final imageRes = await _storageRepository.storeFileToSupabase(
      bucketName: 'products',
      file: selectedFile,
      uid: user!.uid,
      productId: id,
    );
    final user_id = Supabase.instance.client.auth.currentUser!.id;

    imageRes.fold((l) {
      isSaving = false;
      notifyListeners();
      showSnackBar(context, l.message);
    }, (productImage) async {
      final productModel = initial.copyWith(
        productID: id,
        productImage: productImage,
        productName: productName,
        productPrice: productPrice,
        productSize: productSize,
        productBrand: productBrand,
        productExpiryDate: productExpiryDate,
        productIngredients: productIngredients,
        productBarcode: productBarcode,
        category: category,
        storeUID: user_id,
      );

      final res = await _repository.writeProduct(productModel);

      res.fold(
        (l) {
          isSaving = false;
          notifyListeners();
          showSnackBar(context, l.message);
        },
        (r) {
          isSaving = false;
          notifyListeners();
          showSnackBar(context, 'Posted successfully!');
          Routemaster.of(context).pop();
        },
      );
    });
  }

  editProduct({required BuildContext context}) async {
    isSaving = true;
    notifyListeners();
    final user = ref.read(userProvider);

    String imageUrl = initial.productImage;

    if (file != null) {
      final imageRes = await _storageRepository.storeFileToSupabase(
        bucketName: 'products',
        file: file!,
        uid: user!.uid,
        productId: initial.productID,
      );
      imageRes.fold(
        (l) => showSnackBar(context, l.message),
        (url) => imageUrl = url,
      );
    }

    final productModel = initial.copyWith(
      productImage: imageUrl,
      productName: productName,
      productPrice: productPrice,
      productSize: productSize,
      productBrand: productBrand,
      productExpiryDate: productExpiryDate,
      productIngredients: productIngredients,
      productBarcode: productBarcode,
      category: category,
    );

    final res = await _repository.updateProduct(productModel);
    isSaving = false;
    notifyListeners();
    if (!context.mounted) return;
    res.fold(
      (l) => showSnackBar(context, l.message),
      (r) {
        showSnackBar(context, 'Product updated!');
        Routemaster.of(context).replace('/store-home');
      },
    );
  }

  Future<List<ProductModel>> getUserPosts(String UID) async {
    return await _repository.getUserPosts(UID);
  }

  Future<void> processIngredientsImage(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText =
        await textRecognizer.processImage(inputImage);
    final extractedText = recognizedText.text;
    productIngredients = extractedText;
  }

  Future<void> processBarcodeImage(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText =
        await textRecognizer.processImage(inputImage);
    final extractedText = recognizedText.text;
    productBarcode = extractedText;
  }

  Future<ProductModel> getProductById(String productId) async {
    return await _repository.getProductById(productId);
  }
}
