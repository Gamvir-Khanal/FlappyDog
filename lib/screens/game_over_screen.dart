import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';
import 'package:flutter/material.dart';

import '../game/ad_manager.dart';
import '../game/assets.dart';
import '../game/high_score_manager.dart';

class GameOverScreen extends StatefulWidget {
  final FlappyShishimaruGame game;
  static const String id = 'gameOver';
  const GameOverScreen({super.key, required this.game});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  bool _isShowingAd = false;
  String? _statusMessage;
  bool _didEarnReward = false;

  static const List<Shadow> _textShadows = [
    Shadow(color: Colors.black, blurRadius: 6),
    Shadow(color: Colors.black, offset: Offset(2, 2)),
  ];

  FlappyShishimaruGame get game => widget.game;

  @override
  Widget build(BuildContext context) {
    final continueEnabled =
        !(_isShowingAd) && game.continueAvailable && !game.continueUsed;

    return Material(
      color: Colors.black38,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Score: ',
                      style: TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Ninja',
                        shadows: _textShadows,
                      ),
                    ),
                    TextSpan(
                      text: '${game.shishimaru.score}',
                      style: const TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        shadows: _textShadows,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Best: ',
                      style: TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Ninja',
                        shadows: _textShadows,
                      ),
                    ),
                    TextSpan(
                      text: '${HighScoreManager.instance.highScore}',
                      style: const TextStyle(
                        fontSize: 60,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        shadows: _textShadows,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 1),
              Image.asset(Assets.gameOver, height: 250, fit: BoxFit.contain),
              const SizedBox(height: 5),
              ElevatedButton(
                onPressed: onRestart,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                child: const Text(
                  'Restart',
                  style: TextStyle(fontSize: 20, fontFamily: 'Ninja'),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: continueEnabled ? onContinue : null,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                icon: const Icon(Icons.play_circle_fill, size: 20),
                label: Text(
                  _isShowingAd
                      ? 'Loading...'
                      : (game.continueUsed
                            ? 'Continue used'
                            : (!game.continueAvailable
                                  ? 'Unavailable'
                                  : 'Continue (Watch Ad)')),
                  style: const TextStyle(fontSize: 20, fontFamily: 'Ninja'),
                ),
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 6),
                Text(
                  _statusMessage!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    shadows: _textShadows,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void onRestart() {
    game.reset();
    if (mounted) setState(() {});
  }

  void onContinue() {
    if (!game.continueAvailable || game.continueUsed) {
      setState(() {
        _statusMessage =
            'Continue is not available. Press Restart to start a new run.';
      });
      return;
    }

    setState(() {
      _isShowingAd = true;
      _statusMessage = null;
      _didEarnReward = false;
    });

    RewardedAdManager.instance.showAd(
      onUserEarnedReward: () {
        _didEarnReward = true;
      },
      onAdClosed: () {
        if (!mounted) return;

        if (_didEarnReward) {
          setState(() {
            _isShowingAd = false;
            _statusMessage = null;
            _didEarnReward = false;
          });
          game.continueGame();
        } else {
          setState(() {
            _isShowingAd = false;
            _statusMessage =
                'Ad finished but reward was not granted. Try again after restarting.';
          });
        }
      },
      onAdUnavailable: () {
        if (mounted) {
          setState(() {
            _isShowingAd = false;
            _statusMessage = 'Ad not ready yet, try again in a moment.';
          });
        }
      },
    );
  }
}
