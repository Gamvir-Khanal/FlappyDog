import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';

import '../game/assets.dart';

class Background extends SpriteComponent with HasGameRef<FlappyShishimaruGame> {
  Background();
  @override
  Future<void> onLoad() async {
    final background = await Flame.images.load(Assets.background);
    size = gameRef.size;
    sprite = Sprite(background);
  }
}
