import 'package:flame/components.dart';

/// Parachuting supply crate delivering power-ups, repairs, or bonuses.
class SupplyDrop extends PositionComponent {
  SupplyDrop({super.position, super.size});

  // TODO: Define supply drop types (ammo, repair, shield, score bonus).
  // TODO: Add descent physics, sway animation, and hitbox.
  // TODO: Grant reward when intercepted/collected and expire safely on miss.
}
