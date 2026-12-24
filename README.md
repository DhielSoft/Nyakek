# Village Defense

A 2D portrait arcade defense game built with **Flutter** and **Flame**.

Protect the village, its structures, and civilians from incoming aerial threats using your turret, timed supply drops, and unlockable powers.

## Getting Started

### Prerequisites
- Flutter SDK (`stable` channel)
- Android Studio / Xcode (for running on an emulator, simulator, or device)

### Setup & Run
```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run tests
flutter test

# Launch on a connected device or emulator (portrait orientation)
flutter run
```

## Project Structure

```text
assets/
  audio/                  # Sound effects and music (placeholder)
  images/                 # Sprites, backgrounds, and UI art (placeholder)
docs/
  PRD.md                  # Product Requirements Document
lib/
  main.dart               # Entry point (portrait lock, MaterialApp, GameWidget host)
  game/
    village_defense_game.dart
    components/           # Flame gameplay components (turret, bullets, enemies, etc.)
  ui/                     # Flutter overlay & navigation screens
test/
  widget_test.dart        # Smoke test
```

## Phased Roadmap

1. **Phase 1 — Foundation & Core Loop** *(in progress)*
   - Project scaffold, CI, documentation, and modular component/screen stubs.
   - Core turret aiming/firing, basic helicopter waves, projectiles, and collision handling.
2. **Phase 2 — Village Systems & Game Feel**
   - Destructible village structures, civilian movement/rescue, falling debris, and supply drops.
   - Sprites, animations, audio effects, particles, and HUD polish.
3. **Phase 3 — Progression & Meta Screens**
   - Stage map progression, unlockable powers/upgrades, settings persistence, and leaderboards.
4. **Phase 4 — Release Readiness**
   - Performance tuning, balancing, accessibility checks, and Android/iOS store builds.
