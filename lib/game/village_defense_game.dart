import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'components/bullet.dart';
import 'components/cargo_plane.dart';
import 'components/civilian.dart';
import 'components/falling_debris.dart';
import 'components/helicopter.dart';
import 'components/player_turret.dart';
import 'components/supply_drop.dart';
import 'components/ufo.dart';
import 'components/village_structure.dart';
import 'game_assets.dart';

/// Playable prototype modes matching the PRD.
enum GameStageMode {
  stage1Yei(
    title: 'STAGE 1 - YEI VILLAGE',
    savedTarget: 30,
    isAlienInvasion: false,
  ),
  stage4Alien(
    title: 'STAGE 4 - ALIEN INVASION',
    savedTarget: 30,
    isAlienInvasion: true,
  );

  const GameStageMode({
    required this.title,
    required this.savedTarget,
    required this.isAlienInvasion,
  });

  final String title;
  final int savedTarget;
  final bool isAlienInvasion;
}

enum GamePhase { playing, victory, defeat }

/// Immutable snapshot pushed to the Flutter HUD overlay.
class HudSnapshot {
  const HudSnapshot({
    required this.score,
    required this.saved,
    required this.savedTarget,
    required this.stageTitle,
    required this.isAlienInvasion,
    required this.phase,
    required this.structuresAlive,
    required this.speedBoostRemaining,
    required this.paused,
  });

  final int score;
  final int saved;
  final int savedTarget;
  final String stageTitle;
  final bool isAlienInvasion;
  final GamePhase phase;
  final int structuresAlive;
  final double speedBoostRemaining;
  final bool paused;

  HudSnapshot copyWith({
    int? score,
    int? saved,
    int? savedTarget,
    String? stageTitle,
    bool? isAlienInvasion,
    GamePhase? phase,
    int? structuresAlive,
    double? speedBoostRemaining,
    bool? paused,
  }) {
    return HudSnapshot(
      score: score ?? this.score,
      saved: saved ?? this.saved,
      savedTarget: savedTarget ?? this.savedTarget,
      stageTitle: stageTitle ?? this.stageTitle,
      isAlienInvasion: isAlienInvasion ?? this.isAlienInvasion,
      phase: phase ?? this.phase,
      structuresAlive: structuresAlive ?? this.structuresAlive,
      speedBoostRemaining: speedBoostRemaining ?? this.speedBoostRemaining,
      paused: paused ?? this.paused,
    );
  }
}

/// Core Flame game engine for the Village Defense prototype.
class VillageDefenseGame extends FlameGame with HasCollisionDetection {
  VillageDefenseGame({GameStageMode initialMode = GameStageMode.stage1Yei})
    : _mode = initialMode,
      super(
        camera: CameraComponent.withFixedResolution(
          width: worldWidth,
          height: worldHeight,
        ),
      );

  static const double worldWidth = 450;
  static const double worldHeight = 800;
  static const double groundTopY = 535;
  static const double railY = 720;

  GameStageMode _mode;
  GameStageMode get mode => _mode;

  late final ValueNotifier<HudSnapshot> hud = ValueNotifier(
    HudSnapshot(
      score: 0,
      saved: 0,
      savedTarget: _mode.savedTarget,
      stageTitle: _mode.title,
      isAlienInvasion: _mode.isAlienInvasion,
      phase: GamePhase.playing,
      structuresAlive: 3,
      speedBoostRemaining: 0,
      paused: false,
    ),
  );

  final math.Random _rng = math.Random();
  late final _SceneryBackdrop _backdrop;
  late final PlayerTurret _turret;
  final List<VillageStructure> _structures = [];

  int _score = 0;
  int _saved = 0;
  GamePhase _phase = GamePhase.playing;
  double _speedBoostTimer = 0;
  double _civilianSpawnTimer = 1.6;
  double _supplyPlaneTimer = 12.0;
  bool _isPaused = false;
  bool _isLoaded = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;

    // Preload all extracted transparent PNG sprites once.
    await images.loadAll(GameAssets.all);

    _backdrop = _SceneryBackdrop(isAlien: _mode.isAlienInvasion);
    world.add(_backdrop);

    // Decorative background huts behind the main village landmarks.
    world.add(
      VillageStructure(
        kind: StructureKind.hut,
        position: Vector2(215, 580),
        size: Vector2(58, 60),
        showHealthBar: false,
        onDamaged: (_) {},
      )..priority = 2,
    );
    world.add(
      VillageStructure(
        kind: StructureKind.hut,
        position: Vector2(278, 574),
        size: Vector2(46, 48),
        showHealthBar: false,
        onDamaged: (_) {},
      )..priority = 2,
    );

    // Key destructible village landmarks (Church, Mosque, Bridge) with HP bars.
    final church = VillageStructure(
      kind: StructureKind.church,
      position: Vector2(82, 604),
      size: Vector2(116, 108),
      onDamaged: (_) => _onStructureDamaged(),
    )..priority = 5;

    final mosque = VillageStructure(
      kind: StructureKind.mosque,
      position: Vector2(368, 602),
      size: Vector2(102, 114),
      onDamaged: (_) => _onStructureDamaged(),
    )..priority = 5;

    final bridge = VillageStructure(
      kind: StructureKind.bridge,
      position: Vector2(225, 650),
      size: Vector2(138, 72),
      onDamaged: (_) => _onStructureDamaged(),
    )..priority = 4;

    _structures.addAll([church, mosque, bridge]);
    for (final structure in _structures) {
      world.add(structure);
    }

    // Rail-mounted composite turret (platform + gun/plasma + soldier).
    _turret = PlayerTurret(
      position: Vector2(worldWidth / 2, railY + 12),
      railMinX: 56,
      railMaxX: worldWidth - 56,
      onFire: _spawnBullet,
    )..priority = 20;
    world.add(_turret);

    _isLoaded = true;
    _spawnWaveEnemies();
    _emitHud();
  }

  void _spawnWaveEnemies() {
    // Clear existing aerial enemies.
    world.children.whereType<Helicopter>().toList().forEach(
      (h) => h.removeFromParent(),
    );
    world.children.whereType<Ufo>().toList().forEach(
      (u) => u.removeFromParent(),
    );

    if (_mode.isAlienInvasion) {
      world.add(
        Ufo(
          position: Vector2(120, 128),
          speed: 78,
          minX: 56,
          maxX: worldWidth - 56,
          dropInterval: 2.0,
          onDropAlienRock: (pos) => _spawnDebris(pos, DebrisKind.alienRock),
        )..priority = 12,
      );
      world.add(
        Ufo(
          position: Vector2(320, 198),
          speed: 96,
          minX: 56,
          maxX: worldWidth - 56,
          dropInterval: 2.3,
          onDropAlienRock: (pos) => _spawnDebris(pos, DebrisKind.alienRock),
        )..priority = 12,
      );
      world.add(
        Ufo(
          position: Vector2(220, 260),
          speed: 68,
          minX: 56,
          maxX: worldWidth - 56,
          dropInterval: 2.6,
          onDropAlienRock: (pos) => _spawnDebris(pos, DebrisKind.alienRock),
        )..priority = 12,
      );
    } else {
      world.add(
        Helicopter(
          position: Vector2(110, 128),
          speed: 72,
          minX: 56,
          maxX: worldWidth - 56,
          dropInterval: 2.5,
          initialDirection: 1,
          onDropDebris: (pos) => _spawnDebris(
            pos,
            _rng.nextBool() ? DebrisKind.brick : DebrisKind.stone,
          ),
        )..priority = 12,
      );
      world.add(
        Helicopter(
          position: Vector2(340, 200),
          speed: 88,
          minX: 56,
          maxX: worldWidth - 56,
          dropInterval: 2.8,
          initialDirection: -1,
          onDropDebris: (pos) => _spawnDebris(
            pos,
            _rng.nextBool() ? DebrisKind.brick : DebrisKind.stone,
          ),
        )..priority = 12,
      );
    }
  }

  void _spawnBullet(Vector2 muzzleWorldPos, {required bool isPlasma}) {
    if (_phase != GamePhase.playing || _isPaused) return;
    world.add(
      Bullet(position: muzzleWorldPos, isPlasma: isPlasma)..priority = 15,
    );
  }

  void _spawnDebris(Vector2 pos, DebrisKind kind) {
    if (_phase != GamePhase.playing || _isPaused) return;
    world.add(
      FallingDebris(
        position: pos,
        kind: kind,
        worldHeight: worldHeight,
        initialSpeedY: _mode.isAlienInvasion ? 96 : 82,
        onShattered: _onDebrisShattered,
      )..priority = 11,
    );
  }

  void _onDebrisShattered(FallingDebris debris) {
    _score += debris.kind.points;
    world.add(
      ShatterBurst(
        position: debris.position.clone(),
        color: debris.kind.burstColor,
      )..priority = 16,
    );
    world.add(
      FloatingLabel(
        text: '+${debris.kind.points}',
        position: debris.position.clone(),
        color: debris.kind == DebrisKind.alienRock
            ? const Color(0xFFB388FF)
            : const Color(0xFFFFE066),
      )..priority = 18,
    );
    _emitHud();
  }

  void _onStructureDamaged() {
    final alive = _structures.where((s) => !s.isDestroyed).length;
    if (alive == 0 && _phase == GamePhase.playing) {
      _phase = GamePhase.defeat;
      _turret.isFiring = false;
    }
    _emitHud();
  }

  void _spawnCivilian() {
    world.add(
      Civilian(
        startX: -18,
        y: 632,
        targetX: worldWidth + 18,
        speed: 58 + _rng.nextDouble() * 18,
        onSaved: (civ) {
          if (_phase != GamePhase.playing) return;
          _saved += 1;
          world.add(
            FloatingLabel(
              text: 'SAVED!',
              position: Vector2(worldWidth - 52, 592),
              color: const Color(0xFF69F0AE),
              fontSize: 13,
            )..priority = 18,
          );
          if (_saved >= _mode.savedTarget) {
            _phase = GamePhase.victory;
            _turret.isFiring = false;
          }
          _emitHud();
        },
        onHit: (civ) {
          world.add(
            ShatterBurst(
              position: Vector2(civ.position.x, civ.position.y - 20),
              color: const Color(0xFFFF8A65),
              count: 6,
            )..priority = 16,
          );
        },
      )..priority = 8,
    );
  }

  void _spawnSupplyPlane() {
    final fromLeft = _rng.nextBool();
    world.add(
      CargoPlane(
        startX: fromLeft ? -70 : worldWidth + 70,
        endX: fromLeft ? worldWidth + 80 : -80,
        y: 84,
        dropX: 90 + _rng.nextDouble() * (worldWidth - 180),
        onDropCrate: (pos) {
          if (_phase != GamePhase.playing) return;
          world.add(
            SupplyDrop(
              position: pos,
              worldHeight: worldHeight,
              onCollected: (drop) {
                _speedBoostTimer = 7.0;
                _score += 25;
                _turret.usePlasma = true;
                world.add(
                  ShatterBurst(
                    position: drop.position.clone(),
                    color: const Color(0xFFFFD54F),
                    count: 12,
                  )..priority = 16,
                );
                world.add(
                  FloatingLabel(
                    text: 'SPEED BOOST!',
                    position: drop.position.clone(),
                    color: const Color(0xFFFFEB3B),
                    fontSize: 15,
                  )..priority = 18,
                );
                _emitHud();
              },
            )..priority = 13,
          );
        },
      )..priority = 14,
    );
  }

  void _emitHud() {
    hud.value = hud.value.copyWith(
      score: _score,
      saved: _saved,
      savedTarget: _mode.savedTarget,
      stageTitle: _mode.title,
      isAlienInvasion: _mode.isAlienInvasion,
      phase: _phase,
      structuresAlive: _structures.where((s) => !s.isDestroyed).length,
      speedBoostRemaining: _speedBoostTimer,
      paused: _isPaused,
    );
  }

  // --- Pointer controls called from Flutter Listener ---

  void handlePointerDown(Offset localPosition, Size viewSize) {
    if (!_isLoaded || _phase != GamePhase.playing || _isPaused) return;
    _turret.isFiring = true;
    final worldX = _viewToWorldX(localPosition.dx, viewSize.width);
    _turret.position.x = worldX.clamp(_turret.railMinX, _turret.railMaxX);
  }

  void handlePointerMove(Offset localDelta, Size viewSize) {
    if (!_isLoaded || _phase != GamePhase.playing || _isPaused) return;
    final scaleX = viewSize.width > 0 ? worldWidth / viewSize.width : 1.0;
    _turret.moveBy(localDelta.dx * scaleX);
  }

  void handlePointerUp() {
    if (!_isLoaded) return;
    _turret.isFiring = false;
  }

  double _viewToWorldX(double viewX, double viewWidth) {
    if (viewWidth <= 0) return worldWidth / 2;
    return (viewX / viewWidth) * worldWidth;
  }

  void togglePause() {
    if (_phase != GamePhase.playing) return;
    _isPaused = !_isPaused;
    if (_isPaused) {
      _turret.isFiring = false;
    }
    _emitHud();
  }

  void restartStage({GameStageMode? mode}) {
    if (mode != null) {
      _mode = mode;
    }
    _score = 0;
    _saved = 0;
    _phase = GamePhase.playing;
    _isPaused = false;
    _speedBoostTimer = 0;
    _civilianSpawnTimer = 1.2;
    _supplyPlaneTimer = 10.0;

    if (!_isLoaded) {
      _emitHud();
      return;
    }

    _backdrop.isAlien = _mode.isAlienInvasion;
    _turret.usePlasma = _mode.isAlienInvasion;
    _turret.resetPosition(worldWidth / 2);

    for (final structure in _structures) {
      structure.restoreFull();
    }

    // Clear active dynamic entities.
    for (final c in world.children.toList()) {
      if (c is Bullet ||
          c is FallingDebris ||
          c is Civilian ||
          c is CargoPlane ||
          c is SupplyDrop ||
          c is ShatterBurst ||
          c is FloatingLabel) {
        c.removeFromParent();
      }
    }

    _spawnWaveEnemies();
    _emitHud();
  }

  @override
  void update(double dt) {
    if (_isPaused) return;
    super.update(dt);
    if (!_isLoaded || _phase != GamePhase.playing) return;

    // Speed Boost timer & turret plasma swap.
    if (_speedBoostTimer > 0) {
      _speedBoostTimer = math.max(0, _speedBoostTimer - dt);
      _turret.usePlasma = true;
      if (_speedBoostTimer == 0 && !_mode.isAlienInvasion) {
        _turret.usePlasma = false;
      }
      _emitHud();
    } else if (_mode.isAlienInvasion && !_turret.usePlasma) {
      _turret.usePlasma = true;
    }

    // Periodic fleeing civilians crossing the bridge.
    _civilianSpawnTimer -= dt;
    if (_civilianSpawnTimer <= 0) {
      _civilianSpawnTimer = 2.0 + _rng.nextDouble() * 1.4;
      _spawnCivilian();
    }

    // Periodic friendly cargo plane dropping a supply crate.
    _supplyPlaneTimer -= dt;
    if (_supplyPlaneTimer <= 0) {
      _supplyPlaneTimer = 14.0 + _rng.nextDouble() * 6.0;
      _spawnSupplyPlane();
    }
  }

  @override
  void onRemove() {
    hud.dispose();
    super.onRemove();
  }
}

/// Procedural daytime savanna / starry alien-night sky, river, hills, and rail track.
class _SceneryBackdrop extends Component {
  _SceneryBackdrop({required this.isAlien}) : super(priority: 0);

  bool isAlien;
  double _time = 0;

  static final List<Offset> _stars = List.generate(
    36,
    (i) => Offset(
      ((i * 97 + 23) % 440) + 5.0,
      ((i * 61 + 17) % 470) + 12.0,
    ),
  );

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    const w = VillageDefenseGame.worldWidth;
    const h = VillageDefenseGame.worldHeight;
    const gTop = VillageDefenseGame.groundTopY;

    // 1. Sky gradient (daytime savanna blue vs alien invasion starry night)
    final skyRect = const Rect.fromLTWH(0, 0, w, gTop + 30);
    final skyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isAlien
          ? const [Color(0xFF17133A), Color(0xFF28205C), Color(0xFF1F5366)]
          : const [Color(0xFF4FB3E8), Color(0xFF8CD3F5), Color(0xFFDDF3FC)],
    );
    canvas.drawRect(skyRect, Paint()..shader = skyGradient.createShader(skyRect));

    if (isAlien) {
      // Twinkling stars
      for (var i = 0; i < _stars.length; i++) {
        final twinkle = 0.45 + 0.55 * math.sin(_time * 2.4 + i * 1.3).abs();
        canvas.drawCircle(
          _stars[i],
          i.isEven ? 1.8 : 1.1,
          Paint()..color = const Color(0xFFFFFFFF).withAlpha((twinkle * 255).round()),
        );
      }
      // Subtle glowing crescent moon
      canvas.drawCircle(
        const Offset(365, 92),
        24,
        Paint()..color = const Color(0xFFD7FFEC),
      );
      canvas.drawCircle(
        const Offset(356, 86),
        21,
        Paint()..color = const Color(0xFF1E1A4B),
      );
    } else {
      // Warm sun + drifting clouds
      canvas.drawCircle(
        const Offset(365, 92),
        34,
        Paint()..color = const Color(0x55FFF176),
      );
      canvas.drawCircle(
        const Offset(365, 92),
        24,
        Paint()..color = const Color(0xFFFFEB7A),
      );

      final cloudPaint = Paint()..color = const Color(0xCCFFFFFF);
      final drift = (_time * 10) % (w + 160);
      _drawCloud(canvas, (drift - 80) % (w + 140) - 70, 118, 1.0, cloudPaint);
      _drawCloud(canvas, (drift * 0.7 + 210) % (w + 140) - 70, 180, 0.8, cloudPaint);
    }

    // 2. Distant rolling hills
    final farHill = Path()
      ..moveTo(0, gTop + 20)
      ..quadraticBezierTo(100, gTop - 44, 215, gTop - 8)
      ..quadraticBezierTo(335, gTop - 52, w, gTop - 10)
      ..lineTo(w, gTop + 40)
      ..lineTo(0, gTop + 40)
      ..close();
    canvas.drawPath(
      farHill,
      Paint()
        ..color = isAlien ? const Color(0xFF2B414D) : const Color(0xFF9AC96B),
    );

    // 3. Warm earthy savanna ground
    const groundRect = Rect.fromLTWH(0, gTop, w, h - gTop);
    final groundGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isAlien
          ? const [Color(0xFF5D5340), Color(0xFF3E352B)]
          : const [Color(0xFFE4A95E), Color(0xFFC98744)],
    );
    canvas.drawRect(
      groundRect,
      Paint()..shader = groundGrad.createShader(groundRect),
    );

    // 4. River channel passing beneath the wooden bridge
    final riverPath = Path()
      ..moveTo(186, gTop + 18)
      ..quadraticBezierTo(212, 608, 178, 668)
      ..quadraticBezierTo(160, 710, 182, h)
      ..lineTo(278, h)
      ..quadraticBezierTo(256, 705, 272, 666)
      ..quadraticBezierTo(298, 608, 250, gTop + 18)
      ..close();
    canvas.drawPath(
      riverPath,
      Paint()
        ..color = isAlien ? const Color(0xFF1F6F8B) : const Color(0xFF3BA6D9),
    );

    // 5. Horizontal metal rail track for the player turret
    const ry = VillageDefenseGame.railY;
    canvas.drawRect(
      const Rect.fromLTWH(16, ry - 4, w - 32, 18),
      Paint()..color = const Color(0xFF4A4E54),
    );
    // Wooden sleepers
    final sleeperPaint = Paint()..color = const Color(0xFF6B4C35);
    for (double x = 22; x < w - 22; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, ry + 2, 10, 10), sleeperPaint);
    }
    // Steel rails
    final railPaint = Paint()
      ..color = const Color(0xFFD0D5DB)
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(16, ry), const Offset(w - 16, ry), railPaint);
    canvas.drawLine(
      const Offset(16, ry + 11),
      const Offset(w - 16, ry + 11),
      railPaint,
    );
  }

  void _drawCloud(Canvas canvas, double x, double y, double scale, Paint paint) {
    canvas.drawCircle(Offset(x, y), 18 * scale, paint);
    canvas.drawCircle(Offset(x + 20 * scale, y - 6 * scale), 22 * scale, paint);
    canvas.drawCircle(Offset(x + 42 * scale, y), 17 * scale, paint);
  }
}
