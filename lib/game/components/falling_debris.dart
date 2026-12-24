import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game_assets.dart';
import 'bullet.dart';

/// Visual & scoring type for falling aerial projectiles.
enum DebrisKind {
  brick(
    asset: GameAssets.debrisBrick,
    points: 10,
    damage: 14,
    burstColor: Color(0xFFD16A47),
  ),
  stone(
    asset: GameAssets.debrisStone,
    points: 10,
    damage: 16,
    burstColor: Color(0xFF9EA4AA),
  ),
  alienRock(
    asset: GameAssets.debrisAlienRock,
    points: 15,
    damage: 22,
    burstColor: Color(0xFF9B6BFF),
  );

  const DebrisKind({
    required this.asset,
    required this.points,
    required this.damage,
    required this.burstColor,
  });

  final String asset;
  final int points;
  final double damage;
  final Color burstColor;
}

/// Falling brick, stone, or alien rock dropped from aerial enemies.
class FallingDebris extends SpriteComponent
    with HasGameReference, CollisionCallbacks {
  FallingDebris({
    required super.position,
    required this.kind,
    required this.onShattered,
    required this.worldHeight,
    double initialSpeedY = 85,
  }) : _vy = initialSpeedY,
       super(
         size: kind == DebrisKind.alienRock
             ? Vector2(40, 44)
             : Vector2(36, 30),
         anchor: Anchor.center,
       );

  final DebrisKind kind;
  final double worldHeight;
  final void Function(FallingDebris debris) onShattered;

  final math.Random _rng = math.Random();
  double _vy;
  late final double _spinSpeed;
  bool _resolved = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite(kind.asset);
    _spinSpeed = (_rng.nextBool() ? 1 : -1) * (1.4 + _rng.nextDouble() * 2.2);
    add(
      CircleHitbox(
        radius: kind == DebrisKind.alienRock ? 16 : 14,
        anchor: Anchor.center,
        position: size / 2,
      ),
    );
  }

  /// Marks this debris resolved so it cannot trigger double score/damage.
  bool tryResolve() {
    if (_resolved) return false;
    _resolved = true;
    removeFromParent();
    return true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Gentle gravity acceleration + spinning tumble animation.
    _vy = math.min(_vy + 115 * dt, 340);
    position.y += _vy * dt;
    angle += _spinSpeed * dt;

    if (position.y > worldHeight + 40) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Bullet && !_resolved) {
      other.removeFromParent();
      if (tryResolve()) {
        onShattered(this);
      }
    }
  }
}
