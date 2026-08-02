import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';
import 'package:flutter/material.dart';

import '../game/assets.dart';
import '../game/high_score_manager.dart';

class MainMenuScreen extends StatelessWidget {
  final FlappyShishimaruGame game;
  static const String id = 'mainMenu';
  const MainMenuScreen({Key? key, required this.game}) : super(key: key);

  static const List<Shadow> _textShadows = [
    Shadow(color: Colors.black, blurRadius: 6),
    Shadow(color: Colors.black, offset: Offset(2, 2)),
  ];

  @override
  Widget build(BuildContext context) {
    game.pauseEngine();
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          game.overlays.remove('mainMenu');
          game.resumeEngine();
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(Assets.menu),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 218.0),
                child: Image.asset(Assets.message),
              ),
              Positioned(
                top: 630,
                left: 0,
                right: 0,
                child: Center(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Best: ',
                          style: TextStyle(
                            fontSize: 32,
                            color: Colors.lightBlue,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Ninja',
                            shadows: _textShadows,
                          ),
                        ),
                        TextSpan(
                          // Ninja has no digit glyphs, so the number uses
                          // the default system font instead.
                          text: '${HighScoreManager.instance.highScore}',
                          style: const TextStyle(
                            fontSize: 32,
                            color: Colors.lightBlue,
                            fontWeight: FontWeight.bold,
                            shadows: _textShadows,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
