import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flame/text.dart';
import 'package:flap_shishimaru/components/background.dart';
import 'package:flap_shishimaru/components/ground.dart';
import 'package:flap_shishimaru/components/pipe_group.dart';
import 'package:flap_shishimaru/components/rope.dart';

import '../components/shishimaru.dart';
import 'configuration.dart';
import 'high_score_manager.dart';

class FlappyShishimaruGame extends FlameGame
    with TapDetector, HasCollisionDetection {
  late Shishimaru shishimaru;
  late TextComponent score;
  Timer interval = Timer(Config.pipeInterval, repeat: true);
  bool isHit = false;

  bool continueAvailable = false;
  bool continueUsed = false;

  @override
  Future<void> onLoad() async {
    addAll([
      Background()..priority = 0,
      Ground()..priority = 2,
      Rope()..priority = 2,
      shishimaru = Shishimaru()..priority = 3,
      score = buildScore()..priority = 3,
      PipeGroup()..priority = 1,
    ]);
    interval.onTick = () => add(PipeGroup()..priority = 1);
  }

  TextComponent buildScore() {
    return TextComponent(
      text: 'Score: 0',
      position: Vector2(size.x / 2, size.y / 2 * 0.2),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
          color: Color(0xFFFFFFFF),
          shadows: [
            Shadow(
              color: Color(0xFF000000),
              offset: Offset(0, 0),
              blurRadius: 6,
            ),
            Shadow(
              color: Color(0xFF000000),
              offset: Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void onTap() {
    super.onTap();
    if (!isHit) {
      shishimaru.fly();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    interval.update(dt);
    score.text = 'Score: ${shishimaru.score}';
  }

  void gameOver() {
    if (isHit) return;
    isHit = true;
    HighScoreManager.instance.updateIfHigher(shishimaru.score);
    pauseEngine();
    overlays.add('gameOver');
  }

  void reset() {
    children.whereType<PipeGroup>().forEach((pipeGroup) {
      pipeGroup.removeFromParent();
    });
    isHit = false;

    shishimaru.reset();

    continueAvailable = true;
    continueUsed = false;

    interval.stop();
    interval.start();

    overlays.remove('gameOver');
    resumeEngine();
  }

  void continueGame() {
    if (!isHit) return;
    if (continueUsed) return;

    continueUsed = true;
    continueAvailable = false;

    children.whereType<PipeGroup>().forEach((pipeGroup) {
      pipeGroup.removeFromParent();
    });
    isHit = false;

    shishimaru.revive();

    interval.stop();
    interval.start();

    overlays.remove('gameOver');
    resumeEngine();
  }
}
