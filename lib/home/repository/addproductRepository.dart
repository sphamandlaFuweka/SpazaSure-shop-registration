import 'dart:convert';


import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/models/product.dart';
import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final productRepositoryProvider = Provider((ref) => ProductRepository());

class ProductRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  FutureEither<ProductModel> writeProduct(ProductModel productModel) async {
    try {
      await _supabase.from('products').insert({
        'product_name': productModel.productName,
        'product_brand': productModel.productBrand,
        'product_ingredients': productModel.productIngredients,
        'product_barcode': productModel.productBarcode,
        'product_image': productModel.productImage,
        'product_size': productModel.productSize,
        'product_expiry_date': productModel.productExpiryDate,
        'product_price': productModel.productPrice,
        'store_uid': productModel.storeUID,
        'category': productModel.category,
        'product_id': productModel.productID,
      });

      return right(productModel);
    } catch (e) {
      debugPrint(e.toString());
      return left(Failure(e.toString()));
    }
  }

  Future<List<ProductModel>> getUserPosts(String UID) async {
  try {
    final response = await _supabase
        .from('products')
        .select()
        .eq('store_uid', UID)
        .order('created_at', ascending: false) as List;

    // Map each record to your camelCase ProductModel
    final products = response.map((item) {
      return ProductModel(
        productID: item['product_id'] as String,
        productName: item['product_name'] as String,
        productBrand: item['product_brand'] as String,
        productIngredients: item['product_ingredients'] as String,
        productBarcode: item['product_barcode'] as String,
        productImage: item['product_image'] as String,
        productSize: item['product_size'] as String,
        productExpiryDate: item['product_expiry_date'] as String,
        productPrice: item['product_price'] as String,
        storeUID: item['store_uid'] as String,
        category: item['category'] as String,
      );
    }).toList();

    return products;
  } catch (e) {
    debugPrint('Error fetching user posts: $e');
    return [];
  }
}


  FutureEither<ProductModel> updateProduct(ProductModel productModel) async {
    try {
      await _supabase.from('products').update({
        'product_name': productModel.productName,
        'product_brand': productModel.productBrand,
        'product_ingredients': productModel.productIngredients,
        'product_barcode': productModel.productBarcode,
        'product_image': productModel.productImage,
        'product_size': productModel.productSize,
        'product_expiry_date': productModel.productExpiryDate,
        'product_price': productModel.productPrice,
        'category': productModel.category,
      }).eq('product_id', productModel.productID);

      return right(productModel);
    } catch (e) {
      debugPrint(e.toString());
      return left(Failure(e.toString()));
    }
  }

  Future<ProductModel> getProductById(String productId) async {
    try {
      final response = await _supabase
          .from('products')
          .select()
          .eq('product_id', productId)
          .single(); // Ensure we get only one item

      return ProductModel.fromMap(response);
    } catch (e) {
      debugPrint('Error fetching product by ID: $e');
      throw Failure('Failed to fetch product: $e');
    }
  }
}
