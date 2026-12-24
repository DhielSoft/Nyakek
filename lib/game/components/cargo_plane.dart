import 'dart:math' as math;

import 'package:flame/components.dart';

import '../game_assets.dart';

/// Friendly cargo plane flying overhead and parachuting a SupplyDrop crate.
class CargoPlane extends SpriteComponent with HasGameReference {
  CargoPlane({
    required this.startX,
    required this.endX,
    required double y,
    required this.dropX,
    required this.onDropCrate,
    this.speed = 115,
  }) : _baseY = y,
       _direction = endX >= startX ? 1 : -1,
       super(
         position: Vector2(startX, y),
         size: Vector2(118, 63),
         anchor: Anchor.center,
       );

  final double startX;
  final double endX;
  final double dropX;
  final double speed;
  final void Function(Vector2 dropPosition) onDropCrate;

  final double _baseY;
  final int _direction;
  bool _hasDropped = false;
  double _elapsed = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    sprite = await game.loadSprite(GameAssets.cargoPlane);
    if (_direction < 0) {
      flipHorizontally();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    position.x += speed * _direction * dt;
    // Gentle cruising bob & roll.
    position.y = _baseY + math.sin(_elapsed * 4.0) * 3.0;
    angle = _direction * math.sin(_elapsed * 2.5) * 0.03;

    if (!_hasDropped &&
        ((_direction > 0 && position.x >= dropX) ||
            (_direction < 0 && position.x <= dropX))) {
      _hasDropped = true;
      onDropCrate(Vector2(position.x, position.y + size.y * 0.35));
    }

    if ((_direction > 0 && position.x > endX) ||
        (_direction < 0 && position.x < endX)) {
      removeFromParent();
    }
  }
}
