import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../game_assets.dart';
import 'bullet.dart';

/// Parachuting supply drop crate granting a temporary Speed Boost when shot.
class SupplyDrop extends SpriteComponent
    with HasGameReference, CollisionCallbacks {
  SupplyDrop({
    required super.position,
    required this.worldHeight,
    required this.onCollected,
    this.descentSpeed = 58,
  }) : super(
         size: Vector2(64, 88),
         anchor: Anchor.center,
       );

  final double worldHeight;
  final double descentSpeed;
  final void Function(SupplyDrop drop) onCollected;

  late final double _originX;
  double _elapsed = 0;
  bool _collected = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _originX = position.x;
    sprite = await game.loadSprite(GameAssets.supplyDrop);
    add(
      CircleHitbox(
        radius: 26,
        anchor: Anchor.center,
        position: Vector2(size.x / 2, size.y * 0.65),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    // Gentle parachute drift & pendulum sway animation.
    position.y += descentSpeed * dt;
    position.x = _originX + math.sin(_elapsed * 2.1) * 18;
    angle = math.sin(_elapsed * 2.1) * 0.14;

    if (position.y > worldHeight + 60) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_collected) return;
    if (other is Bullet) {
      _collected = true;
      other.removeFromParent();
      removeFromParent();
      onCollected(this);
    }
  }
}
