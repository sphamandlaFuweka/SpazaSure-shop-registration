import 'package:spazasure/home/repository/map_repo.dart';
import 'package:spazasure/models/store.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final mapNotifierProvider = ChangeNotifierProvider((ref) => MapNotifier(ref));

final selectedStoreProvider = StateProvider<Store?>((ref) => null);

final storesStreamProvider = StreamProvider<List<Store>>((ref) {
  return ref.read(mapRepositoryProvider).watchAllStores();
});

class MapNotifier extends ChangeNotifier {
  final Ref ref;
  MapNotifier(this.ref);
  MapRepository get _mapRepository => ref.read(mapRepositoryProvider);

  List<Store> stores = [];

  List suggestions = [];

 void addAll(List<Store> newStores) {
  stores.addAll(newStores);
  notifyListeners();
}

  Future<List<Store>> fetchAllStores() async {
    var response = await _mapRepository.fetchAllStores();
    addAll(response);
    return response;
  }

  

  Future<List<String>> fetchAutocomplete(String query) async {
    var response = await _mapRepository.fetchAutocomplete(query);
    suggestions = response;
    return response;
  }
}
