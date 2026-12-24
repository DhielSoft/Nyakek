import 'package:flame/components.dart';

/// Falling wreckage or debris spawned from destroyed aerial threats.
class FallingDebris extends PositionComponent {
  FallingDebris({super.position, super.size});

  // TODO: Apply gravity, rotation speed, and hitbox.
  // TODO: Damage village structures or civilians on impact.
  // TODO: Play impact particle/audio effects and remove after settling.
}
