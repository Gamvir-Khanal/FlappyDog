import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';
import 'package:flap_shishimaru/game/pipe_position.dart';

import '../game/assets.dart';
import '../game/configuration.dart';
import 'pipe.dart';

class PipeGroup extends PositionComponent
    with HasGameReference<FlappyShishimaruGame> {
  PipeGroup();
  final _random = Random();
  @override
  Future<void> onLoad() async {
    position.x = game.size.x;
    final heightMinusGround = game.size.y - Config.groundHeight;
    final spacing = 0;
    final centerY =
        spacing + _random.nextDouble() * (heightMinusGround - spacing);
    addAll([
      Pipe(pipePosition: PipePosition.top, height: centerY - spacing / 2),
      Pipe(
        pipePosition: PipePosition.bottom,
        height: heightMinusGround - (centerY + spacing / 2),
      ),
    ]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.x -= Config.gameSpeed * dt;

    if (position.x < -40) {
      removeFromParent();
      updateScore();
    }
    if (game.isHit) {
      removeFromParent();
    }
  }

  void updateScore() {
    game.shishimaru.score += 1;
    FlameAudio.play(Assets.point);
  }
}
