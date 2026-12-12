import 'package:flutter/foundation.dart';

import '../models/meal.dart';

/// Keeps the favorite meals in memory and notifies listeners on change.
class FavoritesService {
  FavoritesService._();
  static final FavoritesService instance = FavoritesService._();

  final ValueNotifier<List<Meal>> favorites = ValueNotifier<List<Meal>>([]);

  bool isFavorite(String id) => favorites.value.any((m) => m.id == id);

  /// Returns true if the meal was added, false if it was removed.
  bool toggle(Meal meal) {
    final list = List<Meal>.from(favorites.value);
    final index = list.indexWhere((m) => m.id == meal.id);
    final added = index == -1;
    if (added) {
      list.add(meal);
    } else {
      list.removeAt(index);
    }
    favorites.value = list;
    return added;
  }

  void clear() => favorites.value = [];
}
