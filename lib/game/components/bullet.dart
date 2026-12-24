import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../game_assets.dart';

/// Projectile fired straight upward by the player turret.
///
/// Supports both standard brass bullets (`bullet.png`) and boosted energy bolts
/// (`plasma_bolt.png`) with independent pulse/flight animation.
class Bullet extends SpriteComponent
    with HasGameReference, CollisionCallbacks {
  Bullet({
    required super.position,
    this.isPlasma = false,
    double? speed,
  }) : speed = speed ?? (isPlasma ? 700 : 590),
       super(
         size: isPlasma ? Vector2(36, 36) : Vector2(28, 32),
         anchor: Anchor.center,
         angle: isPlasma ? SpriteAngles.plasmaBoltUp : SpriteAngles.bulletUp,
       );

  final bool isPlasma;
  final double speed;
  double _age = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite(
      isPlasma ? GameAssets.plasmaBolt : GameAssets.bullet,
    );
    add(
      CircleHitbox(
        radius: isPlasma ? 13 : 9,
        anchor: Anchor.center,
        position: size / 2,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    position.y -= speed * dt;

    // Independent energy pulse animation on plasma bolts; crisp stretch on bullets.
    if (isPlasma) {
      final pulse = 1.0 + math.sin(_age * 36) * 0.14;
      scale.setValues(pulse, pulse);
    } else {
      scale.setValues(1.0, 1.0 + math.sin(_age * 24) * 0.05);
    }

    if (position.y < -40) {
      removeFromParent();
    }
  }
}
