import 'package:flame/components.dart';

/// Projectile fired by the player turret.
class Bullet extends PositionComponent {
  Bullet({super.position, super.size});

  // TODO: Add velocity vector, damage value, and CircleHitbox/RectangleHitbox.
  // TODO: Advance position in update(dt) and remove when off-screen.
  // TODO: Handle collision callbacks against enemy aircraft and supply drops.
}
