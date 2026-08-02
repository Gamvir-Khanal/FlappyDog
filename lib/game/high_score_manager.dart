import 'package:shared_preferences/shared_preferences.dart';

class HighScoreManager {
  HighScoreManager._();
  static final HighScoreManager instance = HighScoreManager._();

  static const _key = 'high_score';

  int highScore = 0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt(_key) ?? 0;
  }

  Future<void> updateIfHigher(int score) async {
    if (score > highScore) {
      highScore = score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, highScore);
    }
  }
}
