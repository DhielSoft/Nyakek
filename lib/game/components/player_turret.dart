import 'dart:math' as math;

import 'package:flame/components.dart';

import '../game_assets.dart';

/// Composite player defense turret mounted on the bottom rail track.
///
/// Houses three independently animated sprite children:
/// - `turret_platform.png` (wheeled sandbagged base)
/// - `turret_gun.png` / `turret_plasma.png` (recoil-animated barrel)
/// - `soldier.png` (breathing/brace bob beside the gun)
class PlayerTurret extends PositionComponent with HasGameReference {
  PlayerTurret({
    required this.railMinX,
    required this.railMaxX,
    required this.onFire,
    super.position,
  }) : super(
         size: Vector2(118, 88),
         anchor: Anchor.bottomCenter,
       );

  final double railMinX;
  final double railMaxX;
  final void Function(Vector2 muzzleWorldPos, {required bool isPlasma}) onFire;

  late final SpriteComponent _platform;
  late final SpriteComponent _gun;
  late final SpriteComponent _plasmaGun;
  late final SpriteComponent _soldier;

  bool isFiring = false;
  bool usePlasma = false;
  double sensitivity = 1.0;

  double _fireCooldown = 0;
  double _recoil = 0;
  double _idleTime = 0;
  double _tilt = 0;
  double _baseX = 0;

  /// Seconds between shots (reduced while Speed Boost / plasma is active).
  double get fireInterval => usePlasma ? 0.13 : 0.22;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _baseX = position.x;

    final platformSprite = await game.loadSprite(GameAssets.turretPlatform);
    final gunSprite = await game.loadSprite(GameAssets.turretGun);
    final plasmaSprite = await game.loadSprite(GameAssets.turretPlasma);
    final soldierSprite = await game.loadSprite(GameAssets.soldier);

    // 1. Rail-mounted sandbagged platform
    _platform = SpriteComponent(
      sprite: platformSprite,
      size: Vector2(114, 46),
      position: Vector2(size.x / 2, size.y),
      anchor: Anchor.bottomCenter,
    );

    // 2. Twin-barrel machine gun (rotated to point straight up)
    _gun = SpriteComponent(
      sprite: gunSprite,
      size: Vector2(62, 64),
      position: Vector2(size.x / 2 + 6, size.y - 38),
      anchor: Anchor.center,
      angle: SpriteAngles.turretGunUp,
    );

    // 3. Plasma cannon (swapped in during Speed Boost / Alien stage)
    _plasmaGun = SpriteComponent(
      sprite: plasmaSprite,
      size: Vector2(60, 64),
      position: Vector2(size.x / 2 + 6, size.y - 40),
      anchor: Anchor.center,
      angle: SpriteAngles.turretPlasmaUp,
    );
    _plasmaGun.opacity = 0;

    // 4. Operator soldier standing on the left side of the platform
    _soldier = SpriteComponent(
      sprite: soldierSprite,
      size: Vector2(36, 50),
      position: Vector2(size.x / 2 - 24, size.y - 30),
      anchor: Anchor.bottomCenter,
    );

    add(_gun);
    add(_plasmaGun);
    add(_soldier);
    add(_platform);
  }

  /// Moves the turret horizontally along the bottom rail track.
  void moveBy(double deltaX) {
    final targetX = (position.x + deltaX * sensitivity).clamp(railMinX, railMaxX);
    final actualDx = targetX - position.x;
    position.x = targetX;
    // Slight momentum tilt while sliding fast
    _tilt = (_tilt + actualDx * 0.008).clamp(-0.08, 0.08);
  }

  /// Moves the turret immediately toward a target world X coordinate.
  void moveToward(double targetWorldX, double dt) {
    final clamped = targetWorldX.clamp(railMinX, railMaxX);
    final diff = (clamped - position.x) * sensitivity;
    final maxStep = 900 * dt;
    final step = diff.clamp(-maxStep, maxStep);
    position.x = (position.x + step).clamp(railMinX, railMaxX);
    _tilt = (step * 0.006).clamp(-0.08, 0.08);
  }

  /// World position of the barrel tip where projectiles spawn.
  Vector2 get muzzleWorldPosition => Vector2(
    position.x + 2,
    position.y - size.y - 4 + _recoil * 6,
  );

  void resetPosition(double x) {
    position.x = x.clamp(railMinX, railMaxX);
    _baseX = position.x;
    _fireCooldown = 0;
    _recoil = 0;
    _tilt = 0;
    isFiring = false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _idleTime += dt;

    // Smoothly toggle visibility between standard gun and plasma cannon.
    _gun.opacity = usePlasma ? 0 : 1;
    _plasmaGun.opacity = usePlasma ? 1 : 0;

    // Decay recoil & sliding tilt.
    _recoil = math.max(0, _recoil - dt * 8.0);
    _tilt *= math.pow(0.05, dt).toDouble();
    final activeGun = usePlasma ? _plasmaGun : _gun;
    final baseAngle = usePlasma
        ? SpriteAngles.turretPlasmaUp
        : SpriteAngles.turretGunUp;
    final baseGunY = usePlasma ? size.y - 40 : size.y - 38;

    // Independent child animations:
    // - gun kicks down & compresses slightly on every shot
    activeGun.position.y = baseGunY + _recoil * 7;
    activeGun.scale.setValues(1.0 + _recoil * 0.06, 1.0 - _recoil * 0.08);
    activeGun.angle = baseAngle + _tilt * 0.45;

    // - soldier gently breathes and absorbs slight shot recoil
    _soldier.position.y =
        (size.y - 30) + math.sin(_idleTime * 4.5) * 1.4 + _recoil * 2.5;
    _soldier.angle = _tilt * 0.6;

    // - platform subtle suspension bounce when moving horizontally
    final moved = (position.x - _baseX).abs();
    _baseX = position.x;
    _platform.position.y =
        size.y + (moved > 0.2 ? math.sin(_idleTime * 28) * 1.2 : 0);

    // Auto-fire on hold
    if (_fireCooldown > 0) {
      _fireCooldown -= dt;
    }
    if (isFiring && _fireCooldown <= 0) {
      _fireCooldown = fireInterval;
      _recoil = 1.0;
      onFire(muzzleWorldPosition, isPlasma: usePlasma);
    }
  }
}
