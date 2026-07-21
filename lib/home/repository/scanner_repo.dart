import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/home/repository/scanned_prod_db.dart';
import 'package:spazasure/models/product.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final scannerRepositoryProvider = Provider((ref) => ScannerRepository());

class ScannerRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  FutureEither verifyBarcode(String barcode) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('product_barcode', barcode);

      if (response.isEmpty) return left(Failure('Product not found'));
      final data = response[0];

      final productModel = ProductModel(
        productName: data['product_name'],
        productBrand: data['product_brand'],
        productSize: data['product_size'],
        productExpiryDate: data['product_expiry_date'],
        productPrice: data['product_price'],
        productImage: data['product_image'],
        productIngredients: data['product_ingredients'],
        productBarcode: data['product_barcode'].toString(),
        category: data['category'],
        storeUID: data['store_uid'],
        productID: data['product_id'],
      );

      try {
        final exists = await LocalDatabase.productExists(
          productModel.productBarcode,
        );
        if (!exists) {
          await LocalDatabase.insertProduct(productModel);
        }
      } catch (_) {
        // SQLite cache failure is non-fatal
      }

      return right(productModel);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
