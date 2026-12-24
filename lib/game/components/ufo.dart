import 'dart:math' as math;

import 'package:flame/components.dart';

import '../game_assets.dart';

/// Alien saucer enemy used in Alien Invasion stages (Stage 4+).
class Ufo extends SpriteComponent with HasGameReference {
  Ufo({
    required super.position,
    required this.speed,
    required this.minX,
    required this.maxX,
    required this.onDropAlienRock,
    this.dropInterval = 2.2,
  }) : super(
         size: Vector2(92, 77),
         anchor: Anchor.center,
       );

  final double speed;
  final double minX;
  final double maxX;
  final double dropInterval;
  final void Function(Vector2 dropPosition) onDropAlienRock;

  final math.Random _rng = math.Random();
  late final double _baseY;
  int _direction = 1;
  double _elapsed = 0;
  double _dropTimer = 1.0;
  double _pulseBoost = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _baseY = position.y;
    _direction = _rng.nextBool() ? 1 : -1;
    _dropTimer = 0.7 + _rng.nextDouble() * dropInterval;
    sprite = await game.loadSprite(GameAssets.ufo);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    position.x += speed * _direction * dt;
    if (position.x >= maxX) {
      position.x = maxX;
      _direction = -1;
    } else if (position.x <= minX) {
      position.x = minX;
      _direction = 1;
    }

    // Smooth hovering wobble and subtle energy-beam pulse.
    _pulseBoost = math.max(0, _pulseBoost - dt * 4.0);
    position.y = _baseY + math.sin(_elapsed * 2.8) * 8.0;
    angle = math.sin(_elapsed * 2.2) * 0.08;
    final s = 1.0 + math.sin(_elapsed * 5.0) * 0.03 + _pulseBoost * 0.07;
    scale.setValues(s, s);

    _dropTimer -= dt;
    if (_dropTimer <= 0 && position.x > minX + 20 && position.x < maxX - 20) {
      _dropTimer = dropInterval * (0.75 + _rng.nextDouble() * 0.5);
      _pulseBoost = 1.0;
      onDropAlienRock(Vector2(position.x, position.y + size.y * 0.42));
    }
  }
}
