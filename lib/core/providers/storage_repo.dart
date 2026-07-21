import 'dart:io';
import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final storageRepositoryProvider = Provider((ref) => StorageRepository());

class StorageRepository {
  FutureEither<String> storeFileToSupabase({
    required String bucketName,
    required String uid,
    required File file,
    required String productId,
  }) async {
    try {
      final user = Supabase.instance.client.auth.currentUser!.id;

      //final imagePath = '$user/product/';

      final fileBytes = await file.readAsBytes();
      final imageExt = file.path.split('.').last.toLowerCase();
      final imagePath = '$user/product/$productId.$imageExt'; // Full file path
      // Upload the file
      await Supabase.instance.client.storage
          .from(bucketName)
          .upload(imagePath, file, fileOptions: FileOptions(upsert: true));

      // Get the public URL
      final publicUrl = Supabase.instance.client.storage
          .from(bucketName)
          .getPublicUrl(imagePath);

      return right(publicUrl);
    } catch (e) {
      debugPrint('Supabase upload failed: $e');
      return left(Failure('Image upload failed. Please try again.'));
    }
  }
}
