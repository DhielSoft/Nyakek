import 'package:flame/components.dart';

/// Civilian villager moving along the ground who must be protected.
class Civilian extends PositionComponent {
  Civilian({super.position, super.size});

  // TODO: Add walk cycle animation, movement speed, and shelter-seeking AI.
  // TODO: Handle collision with falling debris and enemy hazards.
  // TODO: Notify game state when rescued or lost.
}
