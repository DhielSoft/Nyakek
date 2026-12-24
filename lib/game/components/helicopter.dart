import 'dart:math' as math;

import 'package:flame/components.dart';

import '../game_assets.dart';

/// Patrol helicopter crossing the upper sky and dropping bricks or stones.
class Helicopter extends SpriteComponent with HasGameReference {
  Helicopter({
    required super.position,
    required this.speed,
    required this.minX,
    required this.maxX,
    required this.onDropDebris,
    this.dropInterval = 2.6,
    int initialDirection = 1,
  }) : _direction = initialDirection >= 0 ? 1 : -1,
       super(
         size: Vector2(96, 54),
         anchor: Anchor.center,
       );

  final double speed;
  final double minX;
  final double maxX;
  final double dropInterval;
  final void Function(Vector2 dropPosition) onDropDebris;

  final math.Random _rng = math.Random();
  late final double _baseY;
  int _direction;
  double _elapsed = 0;
  double _dropTimer = 1.2;
  double _dropBounce = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _baseY = position.y;
    _dropTimer = 0.8 + _rng.nextDouble() * dropInterval;
    sprite = await game.loadSprite(GameAssets.helicopter);
    _applyFacing();
  }

  void _applyFacing() {
    // Source sprite faces right.
    if (_direction < 0 && !isFlippedHorizontally) {
      flipHorizontally();
    } else if (_direction > 0 && isFlippedHorizontally) {
      flipHorizontally();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    // Horizontal patrol with edge reversal.
    position.x += speed * _direction * dt;
    if (position.x >= maxX) {
      position.x = maxX;
      _direction = -1;
      _applyFacing();
    } else if (position.x <= minX) {
      position.x = minX;
      _direction = 1;
      _applyFacing();
    }

    // Independent hover bob + forward banking tilt + drop recoil.
    _dropBounce = math.max(0, _dropBounce - dt * 5.0);
    position.y = _baseY + math.sin(_elapsed * 3.4) * 5.5 - _dropBounce * 4.5;
    angle = _direction * (0.04 + math.sin(_elapsed * 6.5) * 0.025);
    scale.setValues(1.0 + _dropBounce * 0.06, 1.0 - _dropBounce * 0.06);

    // Debris drop timing (only while comfortably inside playfield).
    _dropTimer -= dt;
    if (_dropTimer <= 0 && position.x > minX + 20 && position.x < maxX - 20) {
      _dropTimer = dropInterval * (0.75 + _rng.nextDouble() * 0.5);
      _dropBounce = 1.0;
      onDropDebris(Vector2(position.x, position.y + size.y * 0.4));
    }
  }
}
