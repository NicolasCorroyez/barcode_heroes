import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_state.dart';

class GameDataService {
  static const String _gameStateKey = 'gameState';
  static GameState? _cachedGameState;

  static Future<GameState> loadGameState() async {
    if (_cachedGameState != null) return _cachedGameState!;

    final prefs = await SharedPreferences.getInstance();
    final gameStateJson = prefs.getString(_gameStateKey);

    if (gameStateJson != null) {
      final Map<String, dynamic> json = jsonDecode(gameStateJson);
      _cachedGameState = GameState.fromJson(json);
    } else {
      _cachedGameState = GameState();
    }

    return _cachedGameState!;
  }

  static Future<void> saveGameState(GameState gameState) async {
    final prefs = await SharedPreferences.getInstance();
    final gameStateJson = jsonEncode(gameState.toJson());
    await prefs.setString(_gameStateKey, gameStateJson);
    _cachedGameState = gameState;
  }
}
