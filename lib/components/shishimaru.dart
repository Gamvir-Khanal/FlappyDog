import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flap_shishimaru/game/flappy_shishimaru_game.dart';
import 'package:flap_shishimaru/game/shishimaru_movement.dart';
import 'package:flutter/cupertino.dart';

import '../game/ad_manager.dart';
import '../game/assets.dart';
import '../game/configuration.dart';
import '../game/high_score_manager.dart';

class Shishimaru extends SpriteGroupComponent<ShishimaruMovement>
    with HasGameReference<FlappyShishimaruGame>, CollisionCallbacks {
  Shishimaru();
  int score = 0;
  dynamic _collisionPlayer;
  @override
  Future<void> onLoad() async {
    final shishimaruMidFlap = await game.loadSprite(Assets.shishimaruMidFlap);
    final shishimaruUpFlap = await game.loadSprite(Assets.shishimaruUpFlap);
    final shishimaruDownFlap = await game.loadSprite(Assets.shishimaruDownFlap);
    sprites = {
      ShishimaruMovement.middle: shishimaruMidFlap,
      ShishimaruMovement.up: shishimaruUpFlap,
      ShishimaruMovement.down: shishimaruDownFlap,
    };
    anchor = Anchor.topCenter;
    size = Vector2(52, 52);
    position = Vector2(100, game.size.y / 2 - size.y / 2);
    current = ShishimaruMovement.middle;
    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.7, size.y * 0.7),
        position: Vector2(size.x * 0.15, size.y * 0.15),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += Config.fallSpeed * dt;
    if (position.y < 1) {
      gameOver();
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    gameOver();
  }

  void reset() {
    _collisionPlayer?.stop();
    removeAll(children.whereType<MoveByEffect>());
    position = Vector2(100, game.size.y / 2 - size.y / 2);
    current = ShishimaruMovement.middle;
    score = 0;
  }

  void revive() {
    _collisionPlayer?.stop();
    removeAll(children.whereType<MoveByEffect>());
    position = Vector2(100, game.size.y / 2 - size.y / 2);
    current = ShishimaruMovement.middle;
  }

  void fly() {
    add(
      MoveByEffect(
        Vector2(0, Config.flapStrength),
        EffectController(duration: 0.2, curve: Curves.decelerate),
        onComplete: () => current = ShishimaruMovement.down,
      ),
    );
    current = ShishimaruMovement.up;
  }

  void gameOver() {
    FlameAudio.play(
      Assets.collision,
    ).then((player) => _collisionPlayer = player);
    HighScoreManager.instance.updateIfHigher(score);
    RewardedAdManager.instance.loadAd();
    game.overlays.add('gameOver');
    game.pauseEngine();
    game.isHit = true;
  }
}
