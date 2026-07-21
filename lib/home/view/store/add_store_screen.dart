import 'dart:io';

import 'package:spazasure/home/controller/store_notifier.dart';
import 'package:spazasure/home/widgets/styled_place_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

const _fieldFill = Color(0xFFF0F0F0);
const _fieldRadius = 12.0;

InputDecoration _fieldDecoration({String? hint}) => InputDecoration(
      hintText: hint,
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
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

class AddStoreScreen extends ConsumerWidget {
  const AddStoreScreen({super.key});

  Future<void> _pickBanner(StoreNotifier model) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) model.setBanner(File(picked.path));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(storeNotifierProvider);
    final mapboxToken = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          'Store Setup',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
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
          onPressed: model.isSaving ? null : () => model.saveStore(context: context),
          child: model.isSaving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Save Store',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 20, 15, 24),
        children: [
          // â”€â”€ Store Banner â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Store Banner',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _pickBanner(model),
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                color: _fieldFill,
                borderRadius: BorderRadius.circular(_fieldRadius),
                image: model.bannerFile != null
                    ? DecorationImage(
                        image: FileImage(model.bannerFile!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: model.bannerFile == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_photo_alternate_outlined,
                            size: 36, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('Tap to add store banner',
                            style: TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    )
                  : Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.black54,
                          child: const Icon(Icons.edit,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // â”€â”€ Store Location â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Store Location',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          StyledPlaceSearchField(
            accessToken: mapboxToken,
            hintText: 'Search your store address',
            maxResults: 5,
            onPlaceSelected: (place) {
              final coords = place.center;
              if (coords.length >= 2) {
                model.setLocation(
                  place.placeName,
                  coords[0].toDouble(),
                  coords[1].toDouble(),
                );
              }
            },
          ),
          if (model.selectedPlaceName.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    model.selectedPlaceName,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),

          // â”€â”€ Business Name â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Business Name',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            decoration: _fieldDecoration(hint: 'Enter business name'),
            textInputAction: TextInputAction.next,
            onChanged: (v) => model.businessName = v,
          ),
          const SizedBox(height: 20),

          // â”€â”€ Owner Name â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Owner Name',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            decoration: _fieldDecoration(hint: 'Enter owner name'),
            textInputAction: TextInputAction.next,
            onChanged: (v) => model.ownerName = v,
          ),
          const SizedBox(height: 20),

          // â”€â”€ Business Email â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Business Email',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            decoration: _fieldDecoration(hint: 'Enter business email'),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (v) => model.businessEmail = v,
          ),
          const SizedBox(height: 20),

          // â”€â”€ Phone Number â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Phone Number',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            decoration: _fieldDecoration(hint: 'Enter business phone number'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (v) => model.businessPhoneNo = v,
          ),
          const SizedBox(height: 20),

          // â”€â”€ Registration Number â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          const Text('Registration Number',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          TextFormField(
            decoration: _fieldDecoration(hint: 'Enter business reg. number'),
            textInputAction: TextInputAction.done,
            onChanged: (v) => model.businessRegNo = v,
          ),
        ],
      ),
    );
  }
}
