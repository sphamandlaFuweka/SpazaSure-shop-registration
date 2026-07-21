import 'dart:io';

import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/models/store.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final storeRepositoryProvider = Provider((ref) => StoreRepository());

class StoreRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> uploadBanner(String uid, String filePath) async {
    final ext = filePath.split('.').last;
    final path = '$uid.$ext';
    await _supabase.storage.from('store_banners').upload(
          path,
          File(filePath),
          fileOptions: const FileOptions(upsert: true),
        );
    return _supabase.storage.from('store_banners').getPublicUrl(path);
  }

  FutureEither<Store> writeStore(Store store) async {
    try {
      await _supabase.from('stores').upsert({
        'uid': store.uid,
        'business_name': store.business_name,
        'business_address': store.business_address,
        'business_reg_no': store.business_reg_no,
        'password': store.password,
        'business_email': store.business_email,
        'business_phone_no': store.business_phone_no,
        'owner_name': store.owner_name,
        'coordinates': store.coordinates,
        'banner_url': store.bannerUrl,
      });
      return right(store);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  Future<Store?> getStoreByUid(String uid) async {
    try {
      final response = await _supabase
          .from('stores')
          .select()
          .eq('uid', uid)
          .maybeSingle();
      if (response == null) return null;
      return Store.fromJson(response);
    } catch (e) {
      return null;
    }
  }
}
