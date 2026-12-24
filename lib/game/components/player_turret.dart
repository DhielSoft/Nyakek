import 'package:flame/components.dart';

/// Player-controlled defense turret positioned to protect the village.
class PlayerTurret extends PositionComponent {
  PlayerTurret({super.position, super.size});

  // TODO: Load turret sprite/barrel geometry and attach collision hitbox.
  // TODO: Handle touch/drag aiming and fire cooldown logic.
  // TODO: Spawn [Bullet] components toward the aimed angle.
}
