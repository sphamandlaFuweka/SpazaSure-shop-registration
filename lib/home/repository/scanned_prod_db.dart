import 'package:spazasure/models/product.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'products.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scanned_products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_name TEXT,
            product_brand TEXT,
            product_size TEXT,
            product_expiry_date TEXT,
            product_price TEXT,
            product_image TEXT,
            product_ingredients TEXT,
            product_barcode TEXT,
            category TEXT,
            store_uid TEXT,
            product_id TEXT
          )
        ''');
      },
    );
  }

  static Future<void> insertProduct(ProductModel product) async {
    final db = await database;
    await db.insert(
      'scanned_products',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<ProductModel>> getAllScannedProducts() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'scanned_products',
      );
      return maps.map((map) => ProductModel.fromMap(map)).toList();
    } catch (e) {
      // You can log the error or handle it as needed
      debugPrint('Error fetching scanned products: $e');
      return []; // Return an empty list on error
    }
  }


  static Future<bool> productExists(String barcode) async {
  final db = await database;
  final result = await db.query(
    'scanned_products',
    where: 'product_barcode = ?',
    whereArgs: [barcode],
  );
  return result.isNotEmpty;
}

}
