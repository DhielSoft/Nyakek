import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../game_assets.dart';
import 'falling_debris.dart';

/// Running villager crossing the village bridge path toward safety.
class Civilian extends SpriteComponent
    with HasGameReference, CollisionCallbacks {
  Civilian({
    required double startX,
    required double y,
    required this.targetX,
    required this.onSaved,
    required this.onHit,
    this.speed = 62,
  }) : _baseY = y,
       super(
         position: Vector2(startX, y),
         size: Vector2(30, 44),
         anchor: Anchor.bottomCenter,
       );

  final double targetX;
  final double speed;
  final void Function(Civilian civilian) onSaved;
  final void Function(Civilian civilian) onHit;

  final double _baseY;
  double _elapsed = 0;
  bool _resolved = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite(GameAssets.civilian);
    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.65, size.y * 0.8),
        position: Vector2(size.x * 0.175, size.y * 0.15),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_resolved) return;

    _elapsed += dt;
    position.x += speed * dt;

    // Lively running stride bob + gentle forward lean wobble.
    final stride = math.sin(_elapsed * 14).abs();
    position.y = _baseY - stride * 5.0;
    angle = 0.06 + math.sin(_elapsed * 14) * 0.08;

    if (position.x >= targetX) {
      _resolved = true;
      removeFromParent();
      onSaved(this);
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_resolved) return;
    if (other is FallingDebris && other.tryResolve()) {
      _resolved = true;
      removeFromParent();
      onHit(this);
    }
  }
}
