import 'dart:convert';

import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/models/chatbot_email.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

final chatbotRepositoryProvider = Provider((ref) => ChatbotRepository());

class ChatbotRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  FutureEither<BotQuery> writeBotQuery(
    String typeOfQuery,
    String imageUrl,
    String locationOfProblem,
    String descriptionOfProblem,
    String followUp,
    String refund,
    String uid,
  ) async {
    // Always resolve uid from the live auth session — never trust a passed-in
    // empty string, which would fail the uuid column type check.
    final resolvedUid = _supabase.auth.currentUser?.id ?? uid;

    try {
      // Write to bot_queries (existing activity feed)
      await _supabase.from('bot_queries').insert({
        'type_of_query': typeOfQuery,
        'image': imageUrl,
        'location_of_problem': locationOfProblem,
        'description_of_problem': descriptionOfProblem,
        'follow_up': followUp,
        'refund': refund,
        'uid': resolvedUid,
        'progress': 'pending',
      });

      // Write to store_reports so complaints appear under store reports
      final reportRes = await _supabase.from('store_reports').insert({
        'user_uid': resolvedUid.isNotEmpty ? resolvedUid : null,
        'category': typeOfQuery,
        'comment': descriptionOfProblem,
        'image_url': imageUrl,
        'location_of_problem': locationOfProblem,
        'follow_up': followUp,
        'refund': refund,
        'progress': 'pending',
      }).select().single();

      // Trigger email notification
      await sendEmailWithBot(
        typeOfQuery,
        imageUrl,
        locationOfProblem,
        descriptionOfProblem,
        followUp,
        refund,
        uid,
      );

      return right(BotQuery.fromJson(reportRes));
    } catch (e) {
      debugPrint('writeBotQuery failed: $e');
      return left(Failure('Failed to submit complaint. Please try again.'));
    }
  }

  Future<void> sendEmailWithBot(
    String typeOfQuery,
    String imageUrl,
    String locationOfProblem,
    String descriptionOfProblem,
    String followUp,
    String refund,
    String uid,
  ) async {
    // Calls the Supabase Edge Function — credentials stay server-side.
    final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    final functionUrl = '$supabaseUrl/functions/v1/send-complaint-email';
    final accessToken = _supabase.auth.currentSession?.accessToken ?? '';

    final Map<String, dynamic> body = {
      'typeOfQuery': typeOfQuery,
      'imageUrl': imageUrl,
      'locationOfProblem': locationOfProblem,
      'descriptionOfProblem': descriptionOfProblem,
      'followUp': followUp,
      'refund': refund,
    };

    try {
      final response = await http.post(
        Uri.parse(functionUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        debugPrint('Complaint email sent via Edge Function');
      } else {
        debugPrint(
            'Edge Function error: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Error calling Edge Function: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchStoreReportsByUid(String uid) async {
    try {
      final response = await _supabase
          .from('store_reports')
          .select()
          .eq('user_uid', uid)
          .order('created_at', ascending: false);
      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error fetching store reports: $e');
      return [];
    }
  }

  Future<List<BotQuery>> fetchQueriesByUid(String uid) async {
    try {
      final response = await _supabase
          .from('bot_queries')
          .select()
          .eq('uid', uid)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => BotQuery.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching queries: $e');
      return [];
    }
  }
}
