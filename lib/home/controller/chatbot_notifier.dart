import 'dart:io';

import 'package:spazasure/common/snackbar.dart';
import 'package:spazasure/core/providers/storage_repo.dart';
import 'package:spazasure/home/repository/chatbot_repo.dart';
import 'package:spazasure/models/chatbot_email.dart';
import 'package:spazasure/models/user_activity.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

final complaintFormProvider =
    ChangeNotifierProvider((ref) => ComplaintFormNotifier(ref));

final myActivityProvider =
    FutureProvider.autoDispose<List<UserActivity>>((ref) async {
  final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
  final repo = ref.read(chatbotRepositoryProvider);

  final results = await Future.wait([
    repo.fetchQueriesByUid(uid),
    repo.fetchStoreReportsByUid(uid),
  ]);

  final complaints = (results[0] as List<BotQuery>).map((q) {
    return UserActivity(
      id: q.id ?? '',
      type: ActivityType.complaint,
      title: q.typeOfQuery,
      description: q.descriptionOfProblem,
      location: q.locationOfProblem,
      progress: q.progress,
      followUp: q.followUp,
      createdAt: q.createdAt,
    );
  }).toList();

  final storeReports = (results[1] as List<Map<String, dynamic>>)
      .map(UserActivity.fromStoreReport)
      .toList();

  final all = [...complaints, ...storeReports];
  all.sort((a, b) {
    if (a.createdAt == null && b.createdAt == null) return 0;
    if (a.createdAt == null) return 1;
    if (b.createdAt == null) return -1;
    return b.createdAt!.compareTo(a.createdAt!);
  });
  return all;
});

// â”€â”€ SharedPreferences keys â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const _kStep = 'cf_step';
const _kType = 'cf_type';
const _kDesc = 'cf_desc';
const _kLocation = 'cf_location';
const _kFollowUp = 'cf_followUp';
const _kRefund = 'cf_refund';
// imageFile is not persisted â€” it's a temp path that may be invalid after restart

class ComplaintFormNotifier extends ChangeNotifier {
  final Ref ref;
  ComplaintFormNotifier(this.ref) {
    _restore();
  }

  int currentStep = 0;
  String typeOfQuery = '';
  File? imageFile;
  String description = '';
  String locationOfProblem = '';
  String followUp = '';
  String refund = '';
  bool isSubmitting = false;

  // â”€â”€ Persistence â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStep = prefs.getInt(_kStep);
    // Only restore if there's actually a complaint in progress
    if (savedStep == null) return;
    currentStep = savedStep;
    typeOfQuery = prefs.getString(_kType) ?? '';
    description = prefs.getString(_kDesc) ?? '';
    locationOfProblem = prefs.getString(_kLocation) ?? '';
    followUp = prefs.getString(_kFollowUp) ?? '';
    refund = prefs.getString(_kRefund) ?? '';
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kStep, currentStep);
    await prefs.setString(_kType, typeOfQuery);
    await prefs.setString(_kDesc, description);
    await prefs.setString(_kLocation, locationOfProblem);
    await prefs.setString(_kFollowUp, followUp);
    await prefs.setString(_kRefund, refund);
  }

  Future<void> _clearSaved() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kStep);
    await prefs.remove(_kType);
    await prefs.remove(_kDesc);
    await prefs.remove(_kLocation);
    await prefs.remove(_kFollowUp);
    await prefs.remove(_kRefund);
  }

  // â”€â”€ Mutators â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  void nextStep() {
    currentStep++;
    notifyListeners();
    _save();
  }

  void prevStep() {
    currentStep--;
    notifyListeners();
    _save();
  }

  void setType(String type) {
    typeOfQuery = type;
    notifyListeners();
    _save();
  }

  void setImage(File? file) {
    imageFile = file;
    notifyListeners();
    // imageFile intentionally not persisted
  }

  void setDescription(String val) {
    description = val;
    notifyListeners();
    _save();
  }

  void setLocation(String val) {
    locationOfProblem = val;
    notifyListeners();
    _save();
  }

  void setFollowUp(String val) {
    followUp = val;
    notifyListeners();
    _save();
  }

  void setRefund(String val) {
    refund = val;
    notifyListeners();
    _save();
  }

  void reset() {
    currentStep = 0;
    typeOfQuery = '';
    imageFile = null;
    description = '';
    locationOfProblem = '';
    followUp = '';
    refund = '';
    isSubmitting = false;
    notifyListeners();
    _clearSaved();
  }

  // â”€â”€ Submit â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Future<bool> submit({
    required BuildContext context,
    required String uid,
  }) async {
    isSubmitting = true;
    notifyListeners();

    String imageUrl = '';

    if (imageFile != null) {
      final imageRes = await ref
          .read(storageRepositoryProvider)
          .storeFileToSupabase(
            bucketName: 'complaint_images',
            file: imageFile!,
            uid: uid,
            productId: const Uuid().v4(),
          );
      imageRes.fold(
        (l) => showSnackBar(context, l.message),
        (r) => imageUrl = r,
      );
    }

    final result = await ref.read(chatbotRepositoryProvider).writeBotQuery(
          typeOfQuery,
          imageUrl,
          locationOfProblem,
          description,
          followUp,
          refund,
          uid,
        );

    isSubmitting = false;
    notifyListeners();

    if (result.isRight()) {
      await _clearSaved();
    }

    return result.isRight();
  }
}
