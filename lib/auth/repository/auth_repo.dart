import 'dart:io';

import 'package:spazasure/common/auth_error_mapper.dart';
import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/models/user.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  late final _googleSignIn = GoogleSignIn(
    serverClientId: (dotenv.isInitialized &&
            (dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '').isNotEmpty)
        ? dotenv.env['GOOGLE_WEB_CLIENT_ID']
        : null,
  );

  Stream<User?> get authStateChange => Supabase
      .instance
      .client
      .auth
      .onAuthStateChange
      .map((data) => data.session?.user);


  FutureEither<UserModel> authUser(
    String fullName,
    String email,
    String cellNo,
    String address,
    String password,
  ) async {
    try {
      final response = await _supabase.auth.signUp(email: email, password: password);
      final User? user = response.user;

      final userModel = UserModel(
        fullName: fullName,
        email: email,
        cellNo: cellNo,
        address: address,
        uid: user!.id,
      );

      await writeUser(userModel);

      return right(userModel);
    } catch (e) {
      return left(Failure(friendlyAuthError(e)));
    }
  }

  Future<void> writeUser(UserModel userModel) async {
    try {
      await _supabase.from('users').insert({
        'uid': userModel.uid,
        'full_name': userModel.fullName,
        'email': userModel.email,
        'cell_no': userModel.cellNo,
        'address': userModel.address,
      });
    } on PostgrestException catch (e) {
      throw Exception(friendlyAuthError(e));
    } catch (e) {
      throw Exception(friendlyAuthError(e));
    }
  }

  FutureEither<UserModel> signIn(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user!;
      final data = await _supabase
          .from('users')
          .select()
          .eq('uid', user.id)
          .single();
      return right(UserModel(
        uid: data['uid'] as String,
        fullName: data['full_name'] as String,
        email: data['email'] as String,
        cellNo: data['cell_no'] as String,
        address: data['address'] as String,
        displayPreference: data['display_preference'] as String? ?? 'name',
        avatarUrl: data['avatar_url'] as String? ?? '',
      ));
    } catch (e) {
      return left(Failure(friendlyAuthError(e)));
    }
  }

  FutureEither<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return left(Failure('Google sign-in cancelled'));
      final googleAuth = await googleUser.authentication;
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );
      final user = response.user!;
      final existing = await _supabase
          .from('users')
          .select()
          .eq('uid', user.id)
          .maybeSingle();
      if (existing == null) {
        final userModel = UserModel(
          uid: user.id,
          fullName: googleUser.displayName ?? '',
          email: googleUser.email,
          cellNo: '',
          address: '',
        );
        await writeUser(userModel);
        return right(userModel);
      }
      return right(UserModel(
        uid: existing['uid'] as String,
        fullName: existing['full_name'] as String,
        email: existing['email'] as String,
        cellNo: existing['cell_no'] as String,
        address: existing['address'] as String,
        displayPreference: existing['display_preference'] as String? ?? 'name',
        avatarUrl: existing['avatar_url'] as String? ?? '',
      ));
    } catch (e) {
      return left(Failure(friendlyAuthError(e)));
    }
  }

  Future<String> uploadAvatar(String uid, String filePath) async {
    try {
      final ext = filePath.split('.').last;
      final path = 'avatars/$uid.$ext';
      await _supabase.storage.from('profile_avatars').upload(
            path,
            File(filePath),
            fileOptions: const FileOptions(upsert: true),
          );
      return _supabase.storage.from('profile_avatars').getPublicUrl(path);
    } catch (e) {
      throw Exception('Could not upload profile picture. Please try again.');
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String cellNo,
    required String address,
    String? avatarUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        'full_name': fullName,
        'cell_no': cellNo,
        'address': address,
      };
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      await _supabase.from('users').update(updates).eq('uid', uid);
    } catch (e) {
      throw Exception(friendlyAuthError(e));
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception(friendlyAuthError(e));
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<void> updateDisplayPreference(String uid, String preference) async {
    await _supabase
        .from('users')
        .update({'display_preference': preference})
        .eq('uid', uid);
  }

  Stream<UserModel> getUser(String uid) {
    return _supabase
        .from('users')
        .stream(primaryKey: ['uid'])
        .eq('uid', uid)
        .map((event) {
          final data = event.first;
          return UserModel(
            uid: data['uid'] as String,
            fullName: data['full_name'] as String,
            email: data['email'] as String,
            cellNo: data['cell_no'] as String,
            address: data['address'] as String,
            displayPreference: data['display_preference'] as String? ?? 'name',
            avatarUrl: data['avatar_url'] as String? ?? '',
          );
        });
  }
}
