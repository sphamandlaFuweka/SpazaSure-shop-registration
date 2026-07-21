import 'package:spazasure/models/store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:uuid/uuid.dart';


final mapRepositoryProvider = Provider((ref) => MapRepository());

class MapRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Store>> searchByName(String query) async {
    try {
      final response = await _supabase
          .from('stores')
          .select()
          .ilike('business_name', '%$query%')
          .limit(5);
      return response
          .map((json) => Store.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Store>> fetchAllStores() async {
    try {
      final response = await _supabase.from('stores').select();
      return response.map((json) => Store.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Stream<List<Store>> watchAllStores() {
    return _supabase
        .from('stores')
        .stream(primaryKey: ['uid'])
        .map((rows) => rows.map((json) => Store.fromJson(json)).toList());
  }


Future<List<String>> fetchAutocomplete(String query) async {
  final accessToken = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

  // Session token groups requests in one search session
  final sessionToken = const Uuid().v4();

  final url =
      'https://api.mapbox.com/search/searchbox/v1/suggest?q=$query&access_token=$accessToken&session_token=$sessionToken';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    // Suggestions array
    final suggestions = data['suggestions'] as List;

    // Extract "name" or fallback to "place_formatted"
    return suggestions
        .map((s) => s['name'] ?? s['place_formatted'] ?? '')
        .where((s) => s.isNotEmpty)
        .cast<String>()
        .toList();
  } else {
    debugPrint('Failed to fetch autocomplete suggestions: ${response.statusCode}');
    return [];
  }
}

}
