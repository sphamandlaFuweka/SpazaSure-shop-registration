import 'dart:io';

import 'package:spazasure/home/controller/addProductNotifier.dart';
import 'package:spazasure/home/view/addProduct/widgets/barcode_scanner_modal.dart';
import 'package:spazasure/home/view/addProduct/widgets/ocr_scanner_modal.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

const _fieldFill = Color(0xFFF0F0F0);
const _fieldRadius = 12.0;

InputDecoration _fieldDecoration({String? hint, String? label}) => InputDecoration(
      hintText: hint,
      labelText: label,
      filled: true,
      fillColor: _fieldFill,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

class EditProductsPage extends ConsumerStatefulWidget {
  const EditProductsPage({Key? key, required this.productID}) : super(key: key);
  final String productID;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _EditProductsPageState();
}

class _EditProductsPageState extends ConsumerState<EditProductsPage> {
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final model = ref.read(addProductProvider);
      // If ProductCard already set the correct product, skip the DB fetch
      if (model.initial.productID == widget.productID) return;
      final product = await model.getProductById(widget.productID);
      model.initial = product;
    });
  }

  Future<void> _openIngredientsModal(AddMealChangeNotifier model) async {
    final result = await showIngredientsModal(context,
        defaultValue: model.productIngredients);
    if (result != null) model.productIngredients = result;
  }

  Future<void> _scanBarcode(AddMealChangeNotifier model) async {
    final result = await showBarcodeScannerModal(context,
        defaultValue: model.productBarcode);
    if (result != null) model.productBarcode = result;
  }

  Future<void> _pickImages(AddMealChangeNotifier model) async {
    final picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        for (final xf in picked) {
          model.files.add(File(xf.path));
        }
        if (model.files.isNotEmpty) {
          model.file = model.files.first;
        }
      });
    }
  }

  void _removeImage(AddMealChangeNotifier model, int index) {
    setState(() {
      model.files.removeAt(index);
      model.file = model.files.isNotEmpty ? model.files.first : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final model = ref.watch(addProductProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Edit Product",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            padding: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: model.isSaving ? null : () => model.editProduct(context: context),
          child: model.isSaving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text(
                  "Save Changes",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // â”€â”€ Product Images â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.fromLTRB(15, 16, 15, 8),
            child: Text(
              "Product Images",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
            ),
          ),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: model.files.length + 1,
              itemBuilder: (ctx, i) {
                if (i == model.files.length) {
                  // Show existing network image as placeholder if no new files picked
                  if (model.files.isEmpty && model.productImage != null) {
                    return Stack(
                      children: [
                        Container(
                          width: 120,
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                              image: NetworkImage(model.productImage!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text("Current",
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => _pickImages(model),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit,
                                  size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  // Add button
                  return GestureDetector(
                    onTap: () => _pickImages(model),
                    child: Container(
                      width: 120,
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _fieldFill,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.blueGrey.shade200, width: 1.5),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined,
                              size: 32, color: Colors.blueGrey),
                          SizedBox(height: 6),
                          Text("Add Images",
                              style: TextStyle(
                                  fontSize: 12, color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                  );
                }
                // Image thumbnail
                return Stack(
                  children: [
                    Container(
                      width: 120,
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: DecorationImage(
                          image: FileImage(model.files[i] as File),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => _removeImage(model, i),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close,
                              size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                    if (i == 0)
                      Positioned(
                        bottom: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text("Main",
                              style: TextStyle(
                                  color: Colors.white, fontSize: 10)),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // â”€â”€ Product Name â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Product Name",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextFormField(
              key: ValueKey(model.initial.productName),
              textInputAction: TextInputAction.next,
              initialValue: model.productName,
              maxLines: 1,
              decoration: _fieldDecoration(hint: 'Enter product name'),
              onChanged: (v) => model.productName = v,
            ),
          ),
          const SizedBox(height: 20),

          // â”€â”€ Price â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Price",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextFormField(
              key: ValueKey(model.initial.productPrice),
              textInputAction: TextInputAction.next,
              initialValue: model.productPrice,
              maxLines: 1,
              keyboardType: TextInputType.number,
              decoration: _fieldDecoration(hint: 'Enter price'),
              onChanged: (v) => model.productPrice = v,
            ),
          ),
          const SizedBox(height: 20),

          // â”€â”€ Category â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Category",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: TextFormField(
              key: ValueKey(model.initial.category),
              textInputAction: TextInputAction.next,
              initialValue: model.category,
              maxLines: 1,
              maxLength: 150,
              decoration: _fieldDecoration(hint: 'Enter category'),
              onChanged: (v) => model.category = v,
            ),
          ),
          const SizedBox(height: 20),

          // â”€â”€ Product Size â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Product Size",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          SizedBox(
            width: 220,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: TextFormField(
                key: ValueKey(model.initial.productSize),
                textInputAction: TextInputAction.done,
                maxLines: 1,
                initialValue: model.productSize,
                decoration: _fieldDecoration(hint: 'e.g. 250ml'),
                onChanged: (v) => model.productSize = v,
              ),
            ),
          ),
          const SizedBox(height: 28),

          // â”€â”€ Ingredients â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Ingredients",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          GestureDetector(
            onTap: () => _openIngredientsModal(model),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _fieldFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: model.productIngredients.isNotEmpty
                    ? Row(
                        children: [
                          const Icon(Icons.check_circle_outline,
                              color: Colors.green, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              model.productIngredients,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const Icon(Icons.edit_outlined,
                              color: Colors.grey, size: 16),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.document_scanner_outlined,
                              size: 22, color: Colors.blueGrey),
                          SizedBox(width: 10),
                          Text('Tap to scan ingredients',
                              style: TextStyle(
                                  color: Colors.blueGrey, fontSize: 13)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // â”€â”€ Product Barcode â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Padding(
            padding: EdgeInsets.only(left: 15, bottom: 8),
            child: Text("Product Barcode",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          ),
          GestureDetector(
            onTap: () => _scanBarcode(model),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _fieldFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: model.productBarcode.isNotEmpty
                    ? Row(
                        children: [
                          const Icon(Icons.check_circle_outline,
                              color: Colors.green, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              model.productBarcode,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const Icon(Icons.edit_outlined,
                              color: Colors.grey, size: 16),
                        ],
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.qr_code_scanner,
                              size: 22, color: Colors.blueGrey),
                          SizedBox(width: 10),
                          Text('Tap to scan barcode',
                              style: TextStyle(
                                  color: Colors.blueGrey, fontSize: 13)),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
