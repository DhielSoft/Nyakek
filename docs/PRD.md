# Product Requirements Document (PRD) — Village Defense

> **Status:** Ready for Phase 1 (MVP) Implementation  
> **Version:** 1.0  
> **Date:** December 24, 2026

## 1. Overview
- **Title:** Village Defense
- **Genre:** 2D Portrait Arcade Defense / Casual Shooter
- **Platform:** Android & iOS (Flutter + Flame 2D Game Engine)
- **Orientation:** Portrait (`DeviceOrientation.portraitUp`)
- **Vision:** A bright, accessible 2D arcade defense game set across villages in South Sudan. Players command a rail-mounted turret platform at the bottom of the screen, sliding left and right while auto-firing straight up to shatter falling debris (and alien rocks in later stages), rescue fleeing civilians, and protect key community landmarks.

## 2. Core Gameplay Loop
- **Controls (One-Handed):**
  - **Rail Movement:** Touching and dragging horizontally anywhere on the screen smoothly slides the turret platform left and right along a bottom rail track (clamped within screen bounds).
  - **Auto-Fire on Touch:** Holding touch automatically fires projectiles straight upward at a steady fire rate. Releasing touch stops firing.
- **Core Loop:**
  1. Enemy helicopters (or UFOs in Alien Invasion stages) patrol horizontally across the upper sky.
  2. Enemies drop projectiles downward toward the village.
  3. Player slides into alignment and shoots falling projectiles in mid-air to shatter them.
  4. Unblocked debris damages either **Village Structures** or **Civilians**.
  5. Friendly cargo planes periodically fly overhead and parachute **Supply Drop** crates with temporary boosts.
- **Scoring & Economy:**
  - Shattering standard bricks/stones: **+10 Score** (+ coins).
  - Shattering alien rocks: **+15 Score** (+ coins).
  - Civilians safely crossing the screen increment the **Saved** counter (`SAVED: X / 30`).
- **Win Condition:** Save the target number of civilians (e.g., 30) and survive all waves with at least one structure intact.
- **Lose Condition:** All village structures reach 0% HP.

## 3. Entities & Systems
- **Player Turret (`player_turret.dart`):** Sandbagged turret platform with wheels/tracks mounted on a horizontal rail track near the bottom of the screen. Supports drag sensitivity scaling from Settings.
- **Bullets (`bullet.dart`):** Projectiles traveling straight upward from the turret barrel. Supports upgrades such as Rapid Fire and Airburst Ammo.
- **Enemies (`helicopter.dart`):**
  - *Standard Stages:* 2–3 green helicopters patrolling horizontally and reversing direction.
  - *Alien Invasion Stages (Stage 4+):* UFOs hovering and dropping glowing projectiles.
- **Falling Debris (`falling_debris.dart`):**
  - *Standard:* Red-brown rectangular bricks and irregular grey stones.
  - *Alien:* Glowing green and purple alien rocks.
- **Village Structures (`village_structure.dart`):**
  - **Church (Left):** Brick church with tin roof; overhead HP bar (0–100%).
  - **Mosque (Right):** White domed mosque with minaret; overhead HP bar (0–100%).
  - **Bridge (Center-Bottom):** Wooden river crossing; overhead HP bar (0–100%).
- **Civilians (`civilian.dart`):** Running villagers crossing near the bridge. Hit by debris reduces/damages rescue progress; reaching the opposite edge increments `SAVED`.
- **Supply Drops (`supply_drop.dart`):** Cargo plane flyovers dropping parachuting crates (`SUPPLY DROP`) that grant temporary in-game power-ups (e.g., **Speed Boost**).

## 4. Progression, Stages & Powers
- **Stage Map (South Sudan Villages):** Vertical scrolling map with up to 3 stars per stage:
  1. **Stage 1 — Yei Village** (Onboarding / Unlocked)
  2. **Stage 2 — Torit Settlement** (Helicopter brick & stone raids)
  3. **Stage 3 — Bor River Crossing** (Mission: Defend the Bridge & Mosque; Normal difficulty)
  4. **Stage 4 — Malakal Outpost / Alien Invasion** (Introduces UFOs and glowing alien rocks)
  5. **Stage 5 — Bentiu Wetlands** (Locked)
  6. **Stage 6 — Renkl Citadel** (Final boss / challenge stage)
- **Economy & Upgrades (Powers Page):** Players spend earned **Coins** on permanent upgrades:

| Power / Upgrade | Effect | Base Upgrade Cost |
| :--- | :--- | :--- |
| **Rapid Fire** | Increases shooting speed by 25% per level | 800 Coins |
| **Defense Shield** | Protects buildings from 3 direct hits | 1,200 Coins |
| **Airburst Ammo** | Shatters bricks/rocks in a wide blast radius | 1,500 Coins |
| **Bridge Repair** | Restores bridge & building HP over time | 2,000 Coins |

## 5. UI / UX & Screens
- **Loading Screen (`loading_screen.dart`):** "Village Defense" logo, village artwork with hero and civilians, progress bar (`LOADING VILLAGE... X%`) with a mini sliding turret indicator, and a rotating **Game Tip** card.
- **Main Menu (`menu_screen.dart`):** Peaceful village background with hovering helicopters, centered logo, primary **PLAY** button, **STAGES** button, and bottom icon buttons for **SOUND**, **SETTINGS**, and **HIGH SCORE**.
- **Stage Select / Village Map (`stage_map_screen.dart`):** Top bar showing Coins and total Stars (`X/18`), scrollable village nodes, current level callout, **FIGHT TO DEFEND** button, and bottom shortcuts for **POWERS** and **SHOP**.
- **In-Game HUD:**
  - Top-left: `SAVED: X / 30`
  - Top-center: `STAGE X - [STAGE NAME]`
  - Top-right: `SCORE: X`
  - Overhead HP bars on Church, Mosque, and Bridge.
  - Bottom hint: `TOUCH TO SHOOT • DRAG TO MOVE LEFT/RIGHT`.
- **Powers & Upgrades (`powers_screen.dart`):** Coin balance header, scrollable upgrade cards with star levels, green **UPGRADE** buttons, and **BACK TO MENU**.
- **Leaderboard (`leaderboard_screen.dart`):** **ALL TIME** and **WEEKLY** tabs, ranked player rows with avatars, South Sudan flags, scores, highlighted **YOU** row, and **BACK TO MENU**.
- **Settings (`settings_screen.dart`):** Toggles for **Sound Effects** and **Music**, **Drag Sensitivity** slider, **Language** dropdown (default: English), **How to Play** and **Credits** buttons, and **Save & Close**.

## 6. Audio, Art & Performance Requirements
- **Visual Style:** Clean, friendly 2D cartoon vector style with bold outlines and warm earthy savanna tones (sky blue daytime upper half, orange/tan ground, blue river). Alien Invasion stages shift to a purple/teal starry night sky.
- **Asset Pipeline:**
  - *Phase 1 (MVP):* Procedural Canvas/vector placeholder shapes so the game runs immediately with zero external image dependencies.
  - *Phase 2+:* Swap placeholders for PNG sprites in `assets/images/` and audio clips in `assets/audio/`.
- **Audio Plan:** Light upbeat percussion background music, punchy turret fire SFX, brick/rock shatter pops, civilian rescue cheer, and supply plane flyover cue.
- **Performance Targets:** Smooth 60 FPS on mid-range Android and iOS devices in portrait mode; lightweight object pooling/cleanup for off-screen bullets and debris.

## 7. Milestones & Success Metrics
- **Phase 1 — MVP (Playable Core):**
  - Draggable rail turret with auto-fire on touch.
  - Helicopter patrol + falling bricks/stones.
  - Collisions, `+10` scoring, Church/Mosque/Bridge HP bars, civilian rescue counter, and Stage 1 HUD with Win/Lose + Play Again overlay.
  - *Metric:* Passes `flutter analyze` and runs cleanly at 60 FPS with complete playable loop.
- **Phase 2 — Art & UI Polish:**
  - Main Menu, Loading Screen, Settings, and Stage Select Map wired to `GameWidget`.
  - Swap vector placeholders for 2D cartoon sprites.
- **Phase 3 — Progression & Meta:**
  - Coins, Powers & Upgrades persistence, Supply Drop planes, and Leaderboard.
- **Phase 4 — Content Expansion:**
  - Alien Invasion stages (UFOs & glowing rocks), full SFX/music, and remaining South Sudan village stages.
