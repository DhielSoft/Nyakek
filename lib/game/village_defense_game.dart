import 'package:flame/game.dart';

/// Core Flame game instance for Village Defense.
class VillageDefenseGame extends FlameGame with HasCollisionDetection {
  // TODO: Configure camera/viewport scaling for portrait mobile screens.
  // TODO: Add village ground, sky background, and initial world components.
  // TODO: Implement wave spawning, scoring, pause/resume, and game-over state.

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // TODO: Preload sprite/audio assets and add initial components.
  }
}
