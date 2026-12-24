import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/village_defense_game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock gameplay to portrait orientation.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const VillageDefenseApp());
}

/// Root widget for the Village Defense application.
class VillageDefenseApp extends StatelessWidget {
  const VillageDefenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Village Defense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      // Prototype launches straight into the playable GameWidget with HUD overlays.
      home: const VillageDefensePage(),
    );
  }
}

/// Hosts the Flame [GameWidget] wrapped in a responsive one-handed [Listener]
/// plus lightweight Flutter HUD and win/lose overlays.
class VillageDefensePage extends StatefulWidget {
  const VillageDefensePage({super.key});

  @override
  State<VillageDefensePage> createState() => _VillageDefensePageState();
}

class _VillageDefensePageState extends State<VillageDefensePage> {
  late final VillageDefenseGame _game;
  int? _activePointerId;

  @override
  void initState() {
    super.initState();
    _game = VillageDefenseGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2430),
      body: SafeArea(
        child: Center(
          child: AspectRatio(
            aspectRatio:
                VillageDefenseGame.worldWidth / VillageDefenseGame.worldHeight,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (event) {
                        if (_activePointerId != null) return;
                        _activePointerId = event.pointer;
                        _game.handlePointerDown(event.localPosition, viewSize);
                      },
                      onPointerMove: (event) {
                        if (event.pointer != _activePointerId) return;
                        _game.handlePointerMove(event.delta, viewSize);
                      },
                      onPointerUp: (event) {
                        if (event.pointer != _activePointerId) return;
                        _activePointerId = null;
                        _game.handlePointerUp();
                      },
                      onPointerCancel: (event) {
                        if (event.pointer != _activePointerId) return;
                        _activePointerId = null;
                        _game.handlePointerUp();
                      },
                      child: GameWidget<VillageDefenseGame>(game: _game),
                    ),
                    _HudOverlay(game: _game),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HudOverlay extends StatelessWidget {
  const _HudOverlay({required this.game});

  final VillageDefenseGame game;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<HudSnapshot>(
      valueListenable: game.hud,
      builder: (context, snap, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Top bar HUD matching PRD layout
            Positioned(
              top: 8,
              left: 8,
              right: 8,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HudPill(
                        label: 'SAVED: ${snap.saved} / ${snap.savedTarget}',
                        color: const Color(0xFF2E7D32),
                      ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            snap.stageTitle,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              shadows: [
                                Shadow(
                                  color: Colors.black87,
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      _HudPill(
                        label: 'SCORE: ${snap.score}',
                        color: const Color(0xFFEF6C00),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MiniButton(
                        label: snap.isAlienInvasion
                            ? 'SWITCH: STAGE 1'
                            : 'TRY: ALIEN UFOs',
                        onTap: () => game.restartStage(
                          mode: snap.isAlienInvasion
                              ? GameStageMode.stage1Yei
                              : GameStageMode.stage4Alien,
                        ),
                      ),
                      if (snap.speedBoostRemaining > 0)
                        _HudPill(
                          label:
                              '⚡ BOOST ${snap.speedBoostRemaining.ceil()}s',
                          color: const Color(0xFFF9A825),
                        ),
                      _MiniButton(
                        label: snap.paused ? 'RESUME' : 'PAUSE',
                        onTap: game.togglePause,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Bottom control hint matching PRD
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xAA101720),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'TOUCH TO SHOOT • DRAG TO MOVE LEFT/RIGHT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Pause or Victory / Defeat overlay
            if (snap.paused && snap.phase == GamePhase.playing)
              _ModalCard(
                title: 'PAUSED',
                subtitle: 'Take a breather, commander.',
                primaryLabel: 'RESUME',
                onPrimary: game.togglePause,
                secondaryLabel: 'RESTART',
                onSecondary: () => game.restartStage(),
              )
            else if (snap.phase == GamePhase.victory)
              _ModalCard(
                title: 'VILLAGE SAVED!',
                subtitle:
                    'Saved: ${snap.saved}  •  Score: ${snap.score}\nStructures standing: ${snap.structuresAlive} / 3',
                primaryLabel: 'PLAY AGAIN',
                onPrimary: () => game.restartStage(),
                secondaryLabel: snap.isAlienInvasion
                    ? 'PLAY STAGE 1'
                    : 'TRY ALIEN STAGE',
                onSecondary: () => game.restartStage(
                  mode: snap.isAlienInvasion
                      ? GameStageMode.stage1Yei
                      : GameStageMode.stage4Alien,
                ),
              )
            else if (snap.phase == GamePhase.defeat)
              _ModalCard(
                title: 'VILLAGE FALLEN',
                subtitle:
                    'Saved: ${snap.saved} / ${snap.savedTarget}  •  Score: ${snap.score}',
                primaryLabel: 'TRY AGAIN',
                onPrimary: () => game.restartStage(),
                secondaryLabel: snap.isAlienInvasion
                    ? 'SWITCH TO STAGE 1'
                    : 'TRY ALIEN STAGE',
                onSecondary: () => game.restartStage(
                  mode: snap.isAlienInvasion
                      ? GameStageMode.stage1Yei
                      : GameStageMode.stage4Alien,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(235),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black54, width: 1.5),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xBB1C2430),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white38),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ModalCard extends StatelessWidget {
  const _ModalCard({
    required this.title,
    required this.subtitle,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final String title;
  final String subtitle;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xAA0C1118),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 28),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF202A36),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFD54F), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF43A047),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    primaryLabel,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFE082),
                    side: const BorderSide(color: Color(0xFFFFE082)),
                  ),
                  child: Text(
                    secondaryLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
