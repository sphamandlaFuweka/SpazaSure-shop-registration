class ProductModel {
  String productID;
  String productName;
  String productBrand;
  String productSize;
  String productExpiryDate;
  String productPrice;
  String productImage;
  String productIngredients;
  String productBarcode;
  String storeUID;
  String category;

  ProductModel({
    required this.productID,
    required this.productName,
    required this.productBrand,
    required this.productSize,
    required this.productExpiryDate,
    required this.productPrice,
    required this.productImage,
    required this.productIngredients,
    required this.productBarcode,
    required this.storeUID,
    required this.category,
  });

  // Create object from Supabase/JSON data
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productID: json['productID'] ?? '',
      productName: json['productName'] ?? '',
      productBrand: json['productBrand'] ?? '',
      productSize: json['productSize'] ?? '',
      productExpiryDate: json['productExpiryDate'] ?? '',
      productIngredients: json['productIngredients'] ?? '',
      productPrice: json['productPrice'] ?? '',
      productImage: json['productImage'] ?? '',
      productBarcode: json['productBarcode'] ?? '',
      storeUID: json['storeUID'] ?? '',
      category: json['category'] ?? '',
    );
  }

 Map<String, dynamic> toMap() => {
  "product_id": productID,
  "product_name": productName,
  "product_brand": productBrand,
  "product_size": productSize,
  "product_expiry_date": productExpiryDate,
  "product_ingredients": productIngredients,
  "product_price": productPrice,
  "product_image": productImage,
  "product_barcode": productBarcode,
  "store_uid": storeUID,
  "category": category,
};


  factory ProductModel.fromMap(Map<String, dynamic> map) {
  return ProductModel(
    productID: map['product_id'] ?? '',
    productName: map['product_name'] ?? '',
    productBrand: map['product_brand'] ?? '',
    productSize: map['product_size'] ?? '',
    productExpiryDate: map['product_expiry_date'] ?? '',
    productIngredients: map['product_ingredients'] ?? '',
    productPrice: map['product_price'] ?? '',
    productImage: map['product_image'] ?? '',
    productBarcode: map['product_barcode'] ?? '',
    storeUID: map['store_uid'] ?? '',
    category: map['category'] ?? '',
  );
}

  ProductModel copyWith({
    String? productID,
    String? productName,
    String? productBrand,
    String? productSize,
    String? productExpiryDate,
    String? productIngredients,
    String? productPrice,
    String? productImage,
    String? productBarcode,
    String? storeUID,
    String? category,
  }) {
    return ProductModel(
      productID: productID ?? this.productID,
      productName: productName ?? this.productName,
      productBrand: productBrand ?? this.productBrand,
      productSize: productSize ?? this.productSize,
      productExpiryDate: productExpiryDate ?? this.productExpiryDate,
      productIngredients: productIngredients ?? this.productIngredients,
      productPrice: productPrice ?? this.productPrice,
      productImage: productImage ?? this.productImage,
      productBarcode: productBarcode ?? this.productBarcode,
      storeUID: storeUID ?? this.storeUID,
      category: category ?? this.category,
    );
  }

  factory ProductModel.empty() => ProductModel(
        productID: '',
        productName: '',
        productBrand: '',
        productSize: '',
        productIngredients: '',
        productExpiryDate: '',
        productPrice: '',
        productImage: '',
        productBarcode: '',
        storeUID: '',
        category: '',
      );


      @override
String toString() {
  return 'ProductModel('
      'productID: $productID, '
      'productName: $productName, '
      'productBrand: $productBrand, '
      'productSize: $productSize, '
      'productExpiryDate: $productExpiryDate, '
      'productPrice: $productPrice, '
      'productImage: $productImage, '
      'productIngredients: $productIngredients, '
      'productBarcode: $productBarcode, '
      'storeUID: $storeUID, '
      'category: $category'
      ')';
}

}
