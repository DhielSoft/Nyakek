import 'package:flame/components.dart';

/// Destructible building or landmark inside the village.
class VillageStructure extends PositionComponent {
  VillageStructure({super.position, super.size});

  // TODO: Track structure durability/integrity and damage states.
  // TODO: Attach hitbox to detect falling debris and enemy attacks.
  // TODO: Trigger repair logic and visual feedback when restored.
}
