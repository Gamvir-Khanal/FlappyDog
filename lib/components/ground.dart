import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flap_shishimaru/game/configuration.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';

import '../game/assets.dart';

class Ground extends PositionComponent
    with HasGameReference<FlappyShishimaruGame> {
  Ground();

  late SpriteComponent _first;
  late SpriteComponent _second;

  static const double _overlap = 7.0;

  @override
  Future<void> onLoad() async {
    anchor = Anchor.topLeft;

    final image = await Flame.images.load(Assets.ground);
    final srcPosition = Vector2(11, 167);
    final srcSize = Vector2(490, 178);
    final sprite = Sprite(image, srcPosition: srcPosition, srcSize: srcSize);
    final scale = game.size.x / srcSize.x;
    final tileSize = Vector2(game.size.x, srcSize.y * scale);
    position = Vector2(0, 40 + game.size.y - tileSize.y);
    size = tileSize;

    _first = SpriteComponent(
      sprite: sprite,
      size: tileSize,
      position: Vector2(0, 0),
      anchor: Anchor.topLeft,
    );
    _second = SpriteComponent(
      sprite: sprite,
      size: tileSize,
      position: Vector2(tileSize.x - _overlap, 0),
      anchor: Anchor.topLeft,
    );
    addAll([_first, _second]);

    add(RectangleHitbox(size: tileSize, position: Vector2.zero()));
  }

  @override
  void update(double dt) {
    super.update(dt);
    final dx = Config.gameSpeed * dt;
    _first.position.x -= dx;
    _second.position.x -= dx;
    if (_first.position.x <= -_first.size.x) {
      _first.position.x = _second.position.x + _second.size.x - _overlap;
    }
    if (_second.position.x <= -_second.size.x) {
      _second.position.x = _first.position.x + _first.size.x - _overlap;
    }
  }
}
