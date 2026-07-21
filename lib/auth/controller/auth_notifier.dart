
import 'package:spazasure/auth/repository/auth_repo.dart';
import 'package:spazasure/common/snackbar.dart';
import 'package:spazasure/models/user.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final userProvider = StateProvider<UserModel?>((ref) => null);

final authControllerProvider = StateNotifierProvider<AuthController, bool>(
  (ref) => AuthController(
    authRepository: ref.watch(authRepositoryProvider),
    ref: ref,
  ),
);

final authStateChangeProvider = StreamProvider((ref) {
  final authController = ref.watch(authControllerProvider.notifier);
  return authController.authStateChanges();
});


class AuthController extends StateNotifier<bool> {
  final AuthRepository _authRepository;
  final Ref _ref;
  AuthController({required AuthRepository authRepository, 
  required Ref ref})
      : _authRepository = authRepository,
        _ref = ref,
        super(false); // loading

  void authStore({
  required String fullName,
  required String email,
  required String cellNo,
  required String address,
  required String password,
  required BuildContext context,
}) async {
  state = true;
  final profile = await _authRepository.authUser(
    fullName,
    email,
    cellNo,
    address,
    password,
  );
  state = false;

  profile.fold(
    (l) {
      if (context.mounted) {
        showSnackBar(context, l.message);
      }
    },
    (userModel) => _ref.read(userProvider.notifier).update((state) => userModel),
  );
}

  void signIn({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    state = true;
    final result = await _authRepository.signIn(email, password);
    state = false;
    result.fold(
      (l) { if (context.mounted) showSnackBar(context, l.message); },
      (userModel) => _ref.read(userProvider.notifier).update((_) => userModel),
    );
  }

  void signInWithGoogle({required BuildContext context}) async {
    state = true;
    final result = await _authRepository.signInWithGoogle();
    state = false;
    result.fold(
      (l) { if (context.mounted) showSnackBar(context, l.message); },
      (userModel) => _ref.read(userProvider.notifier).update((_) => userModel),
    );
  }

  Future<void> resetPassword({
    required String email,
    required BuildContext context,
  }) async {
    try {
      await _authRepository.resetPassword(email);
      if (context.mounted) {
        showSnackBar(context, 'Password reset email sent to $email');
      }
    } on Exception catch (e) {
      if (context.mounted) {
        // Strip the "Exception: " prefix added by auth_repo
        final msg = e.toString().replaceFirst('Exception: ', '');
        showSnackBar(context, msg);
      }
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String cellNo,
    required String address,
    String? localAvatarPath,
    required BuildContext context,
  }) async {
    state = true;
    try {
      String? avatarUrl;
      if (localAvatarPath != null) {
        avatarUrl = await _authRepository.uploadAvatar(uid, localAvatarPath);
      }
      await _authRepository.updateProfile(
        uid: uid,
        fullName: fullName,
        cellNo: cellNo,
        address: address,
        avatarUrl: avatarUrl,
      );
      final current = _ref.read(userProvider);
      if (current != null) {
        _ref.read(userProvider.notifier).update((_) => current.copyWith(
              fullName: fullName,
              cellNo: cellNo,
              address: address,
              avatarUrl: avatarUrl ?? current.avatarUrl,
            ));
      }
      if (context.mounted) showSnackBar(context, 'Profile updated!');
    } on Exception catch (e) {
      if (context.mounted) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        showSnackBar(context, msg);
      }
    } finally {
      state = false;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  Stream<User?> authStateChanges() {
    return _authRepository.authStateChange;
  }

  Stream<UserModel> getUser(String uid) {
    return _authRepository.getUser(uid);
  }
}
