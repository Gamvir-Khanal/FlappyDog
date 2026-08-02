import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';
import 'package:flap_shishimaru/game/pipe_position.dart';

import '../game/assets.dart';

class Pipe extends SpriteComponent with HasGameReference<FlappyShishimaruGame> {
  Pipe({required this.pipePosition, required this.height});

  final double height;
  final PipePosition pipePosition;

  @override
  Future<void> onLoad() async {
    final pipe = await Flame.images.load(Assets.pipe);
    final pipeRotated = await Flame.images.load(Assets.pipeRotated);
    size = Vector2(150, height);

    switch (pipePosition) {
      case PipePosition.top:
        position.y = -1;
        sprite = Sprite(pipe);
        break;
      case PipePosition.bottom:
        position.y = game.size.y - size.y - 70;
        sprite = Sprite(pipeRotated);
        break;
    }
    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.15, size.y * 0.90),
        position: Vector2(size.x * 0.425, size.y * 0.05),
      ),
    );
  }
}
