import 'package:flame/game.dart';
import 'package:flap_shishimaru/screens/game_over_screen.dart';
import 'package:flap_shishimaru/screens/main_menu_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'game/ad_manager.dart';
import 'game/flappy_shishimaru_game.dart';
import 'game/high_score_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HighScoreManager.instance.load();
  await MobileAds.instance.initialize();
  RewardedAdManager.instance.loadAd();

  final game = FlappyShishimaruGame();
  runApp(
    GameWidget(
      game: game,
      initialActiveOverlays: const [MainMenuScreen.id],
      overlayBuilderMap: {
        'mainMenu': (context, _) => MainMenuScreen(game: game),
        'gameOver': (context, _) => GameOverScreen(game: game),
      },
    ),
  );
}
