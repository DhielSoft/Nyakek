import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Shared asset keys for sprites stored under `assets/images/`.
abstract final class GameAssets {
  static const String helicopter = 'helicopter.png';
  static const String ufo = 'ufo.png';
  static const String cargoPlane = 'cargo_plane.png';
  static const String turretPlatform = 'turret_platform.png';
  static const String turretGun = 'turret_gun.png';
  static const String turretPlasma = 'turret_plasma.png';
  static const String soldier = 'soldier.png';
  static const String debrisBrick = 'debris_brick.png';
  static const String debrisStone = 'debris_stone.png';
  static const String debrisAlienRock = 'debris_alien_rock.png';
  static const String bullet = 'bullet.png';
  static const String plasmaBolt = 'plasma_bolt.png';
  static const String supplyDrop = 'supply_drop.png';
  static const String church = 'church.png';
  static const String mosque = 'mosque.png';
  static const String hut = 'hut.png';
  static const String bridge = 'bridge.png';
  static const String civilian = 'civilian.png';

  static const List<String> all = [
    helicopter,
    ufo,
    cargoPlane,
    turretPlatform,
    turretGun,
    turretPlasma,
    soldier,
    debrisBrick,
    debrisStone,
    debrisAlienRock,
    bullet,
    plasmaBolt,
    supplyDrop,
    church,
    mosque,
    hut,
    bridge,
    civilian,
  ];
}

/// Sprite orientation offsets (radians) so diagonal assets align cleanly
/// with straight-up (`-pi / 2`) flight or aiming.
abstract final class SpriteAngles {
  /// `bullet.png` points ~45° up-right; rotate CCW by 45° to face straight up.
  static const double bulletUp = -math.pi / 4;

  /// `plasma_bolt.png` points ~45° up-right; rotate CCW by 45° to face straight up.
  static const double plasmaBoltUp = -math.pi / 4;

  /// `turret_gun.png` barrels point ~45° up-right; rotate CCW to aim straight up.
  static const double turretGunUp = -0.82;

  /// `turret_plasma.png` barrel points ~42° up-right; rotate CCW to aim straight up.
  static const double turretPlasmaUp = -0.78;
}

/// Lightweight reusable particle burst when debris or crates shatter.
class ShatterBurst extends PositionComponent {
  ShatterBurst({
    required super.position,
    required this.color,
    this.count = 8,
  });

  final Color color;
  final int count;
  final math.Random _rng = math.Random();
  late final List<_BurstParticle> _particles;
  double _elapsed = 0;
  static const double _lifetime = 0.42;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _particles = List.generate(count, (i) {
      final angle = (math.pi * 2 / count) * i + (_rng.nextDouble() - 0.5) * 0.4;
      final speed = 45 + _rng.nextDouble() * 95;
      return _BurstParticle(
        velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
        radius: 2.5 + _rng.nextDouble() * 3.5,
      );
    });
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _lifetime) {
      removeFromParent();
      return;
    }
    for (final p in _particles) {
      p.offset += p.velocity * dt;
      p.velocity.y += 180 * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _lifetime).clamp(0.0, 1.0);
    final alpha = ((1.0 - t) * 255).round();
    final paint = Paint()..color = color.withAlpha(alpha);
    for (final p in _particles) {
      canvas.drawCircle(
        Offset(p.offset.x, p.offset.y),
        p.radius * (1.0 - t * 0.5),
        paint,
      );
    }
  }
}

class _BurstParticle {
  _BurstParticle({required this.velocity, required this.radius});

  final Vector2 velocity;
  final double radius;
  Vector2 offset = Vector2.zero();
}

/// Floating short-lived score/status text popup inside the world.
class FloatingLabel extends TextComponent {
  FloatingLabel({
    required super.text,
    required super.position,
    required Color color,
    double fontSize = 16,
  }) : super(
         anchor: Anchor.center,
         textRenderer: TextPaint(
           style: TextStyle(
             color: color,
             fontSize: fontSize,
             fontWeight: FontWeight.w900,
             shadows: const [
               Shadow(
                 color: Color(0xCC000000),
                 offset: Offset(1, 1.5),
                 blurRadius: 2,
               ),
             ],
           ),
         ),
       );

  double _elapsed = 0;
  static const double _lifetime = 0.75;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= 42 * dt;
    if (_elapsed >= _lifetime) {
      removeFromParent();
    }
  }
}
