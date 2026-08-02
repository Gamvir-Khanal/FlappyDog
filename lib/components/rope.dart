import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flap_shishimaru/game/configuration.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';

import '../game/assets.dart';

class Rope extends PositionComponent
    with HasGameReference<FlappyShishimaruGame> {
  Rope();

  late SpriteComponent _first;
  late SpriteComponent _second;

  @override
  Future<void> onLoad() async {
    anchor = Anchor.topLeft;
    position = Vector2(0, -45);

    final image = await Flame.images.load(Assets.rope);

    final srcPosition = Vector2(11, 194);
    final srcSize = Vector2(489, 123);
    final sprite = Sprite(image, srcPosition: srcPosition, srcSize: srcSize);

    final scale = game.size.x / srcSize.x;
    final tileSize = Vector2(game.size.x, srcSize.y * scale);

    _first = SpriteComponent(
      sprite: sprite,
      size: tileSize,
      position: Vector2(0, 0),
      anchor: Anchor.topLeft,
    );
    _second = SpriteComponent(
      sprite: sprite,
      size: tileSize,
      position: Vector2(tileSize.x, 0),
      anchor: Anchor.topLeft,
    );
    addAll([_first, _second]);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final dx = Config.gameSpeed * dt;
    _first.position.x -= dx;
    _second.position.x -= dx;

    if (_first.position.x <= -_first.size.x) {
      _first.position.x = _second.position.x + _second.size.x;
    }
    if (_second.position.x <= -_second.size.x) {
      _second.position.x = _first.position.x + _first.size.x;
    }
  }
}
