import 'dart:io';

import 'package:spazasure/common/snackbar.dart';
import 'package:spazasure/home/repository/store_repo.dart';
import 'package:spazasure/models/store.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final storeNotifierProvider =
    ChangeNotifierProvider((ref) => StoreNotifier(ref));

final currentStoreProvider = FutureProvider<Store?>((ref) async {
  final uid = Supabase.instance.client.auth.currentUser?.id;
  if (uid == null) return null;
  return ref.read(storeRepositoryProvider).getStoreByUid(uid);
});

class StoreNotifier extends ChangeNotifier {
  final Ref ref;
  StoreNotifier(this.ref);

  StoreRepository get _repo => ref.read(storeRepositoryProvider);

  String businessName = '';
  String businessAddress = '';
  String businessRegNo = '';
  String businessEmail = '';
  String businessPhoneNo = '';
  String ownerName = '';
  String coordinates = '';
  String selectedPlaceName = '';
  File? bannerFile;
  bool isSaving = false;

  void setLocation(String placeName, double lng, double lat) {
    selectedPlaceName = placeName;
    coordinates = '$lng,$lat';
    notifyListeners();
  }

  void setBanner(File file) {
    bannerFile = file;
    notifyListeners();
  }

  Future<void> saveStore({required BuildContext context}) async {
    final uid = Supabase.instance.client.auth.currentUser?.id;
    if (uid == null) {
      showSnackBar(context, 'Not signed in');
      return;
    }
    if (businessName.isEmpty) {
      showSnackBar(context, 'Business name is required');
      return;
    }
    if (coordinates.isEmpty) {
      showSnackBar(context, 'Please search and select a store location');
      return;
    }

    isSaving = true;
    notifyListeners();

    // Upload banner if selected
    String bannerUrl = '';
    if (bannerFile != null) {
      try {
        bannerUrl = await _repo.uploadBanner(uid, bannerFile!.path);
      } catch (_) {
        if (context.mounted) {
          showSnackBar(context, 'Could not upload banner. Store will be saved without it.');
        }
      }
    }

    final store = Store(
      uid: uid,
      created_at: DateTime.now(),
      business_name: businessName,
      business_address: businessAddress,
      business_reg_no: businessRegNo,
      password: '',
      business_email: businessEmail,
      business_phone_no: businessPhoneNo,
      owner_name: ownerName,
      coordinates: coordinates,
      bannerUrl: bannerUrl,
    );

    final result = await _repo.writeStore(store);

    isSaving = false;
    notifyListeners();

    if (!context.mounted) return;
    result.fold(
      (l) => showSnackBar(context, l.message),
      (r) {
        showSnackBar(context, 'Store saved!');
        ref.invalidate(currentStoreProvider);
      },
    );
  }
}
