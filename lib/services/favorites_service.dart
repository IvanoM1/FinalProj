import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorite_games';

  Future<List<int>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? [];
    return ids.map((id) => int.parse(id)).toList();
  }

  Future<bool> isFavorite(int gameId) async {
    final ids = await getFavoriteIds();
    return ids.contains(gameId);
  }

  Future<void> addFavorite(int gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? [];
    if (!ids.contains(gameId.toString())) {
      ids.add(gameId.toString());
      await prefs.setStringList(_favoritesKey, ids);
    }
  }

  Future<void> removeFavorite(int gameId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favoritesKey) ?? [];
    ids.remove(gameId.toString());
    await prefs.setStringList(_favoritesKey, ids);
  }

  Future<void> toggleFavorite(int gameId) async {
    if (await isFavorite(gameId)) {
      await removeFavorite(gameId);
    } else {
      await addFavorite(gameId);
    }
  }

  // Store full game data for offline favorites display
  Future<void> saveFavoriteGame(Game game) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'game_${game.id}';
    await prefs.setString(key, json.encode(game.toJson()));
    await addFavorite(game.id);
  }

  Future<void> removeFavoriteGame(int gameId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('game_$gameId');
    await removeFavorite(gameId);
  }

  Future<List<Game>> getFavoriteGames() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getFavoriteIds();
    final games = <Game>[];

    for (final id in ids) {
      final data = prefs.getString('game_$id');
      if (data != null) {
        try {
          games.add(Game.fromJson(json.decode(data)));
        } catch (_) {}
      }
    }

    return games;
  }

  Future<void> clearAllFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = await getFavoriteIds();
    for (final id in ids) {
      await prefs.remove('game_$id');
    }
    await prefs.remove(_favoritesKey);
  }
}
