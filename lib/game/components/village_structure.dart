import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

import '../game_assets.dart';
import 'falling_debris.dart';

/// Key village landmark types from the PRD.
enum StructureKind {
  church(
    label: 'Church',
    asset: GameAssets.church,
  ),
  mosque(
    label: 'Mosque',
    asset: GameAssets.mosque,
  ),
  bridge(
    label: 'Bridge',
    asset: GameAssets.bridge,
  ),
  hut(
    label: 'Hut',
    asset: GameAssets.hut,
  );

  const StructureKind({
    required this.label,
    required this.asset,
  });

  final String label;
  final String asset;
}

/// Destructible village structure with its own sprite, shake/flash animation,
/// and 0–100% overhead HP bar.
class VillageStructure extends PositionComponent
    with HasGameReference, CollisionCallbacks {
  VillageStructure({
    required this.kind,
    required super.position,
    required super.size,
    required this.onDamaged,
    this.maxHp = 100,
    this.showHealthBar = true,
  }) : _hp = maxHp,
       super(anchor: Anchor.bottomCenter);

  final StructureKind kind;
  final double maxHp;
  final bool showHealthBar;
  final void Function(VillageStructure structure) onDamaged;

  late final SpriteComponent _sprite;
  double _hp;
  double _shakeTimer = 0;
  double _flashTimer = 0;
  double _idleTime = 0;

  double get hp => _hp;
  double get hpRatio => (_hp / maxHp).clamp(0.0, 1.0);
  bool get isDestroyed => _hp <= 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final loaded = await game.loadSprite(kind.asset);
    _sprite = SpriteComponent(
      sprite: loaded,
      size: size.clone(),
      position: Vector2(size.x / 2, size.y),
      anchor: Anchor.bottomCenter,
    );
    add(_sprite);

    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.84, size.y * 0.72),
        position: Vector2(size.x * 0.08, size.y * 0.24),
      ),
    );
  }

  void applyDamage(double amount) {
    if (isDestroyed) return;
    _hp = math.max(0, _hp - amount);
    _shakeTimer = 0.28;
    _flashTimer = 0.16;
    onDamaged(this);
  }

  void restoreFull() {
    _hp = maxHp;
    _shakeTimer = 0;
    _flashTimer = 0;
    _sprite.opacity = 1.0;
    _sprite.angle = 0;
    _sprite.position.setValues(size.x / 2, size.y);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _idleTime += dt;

    if (isDestroyed) {
      _sprite.opacity = math.max(0.28, _sprite.opacity - dt * 1.6);
      _sprite.angle = kind == StructureKind.bridge ? 0 : 0.08;
      _sprite.position.setValues(size.x / 2, size.y + 8);
      return;
    }

    if (_shakeTimer > 0) {
      _shakeTimer = math.max(0, _shakeTimer - dt);
      final intensity = (_shakeTimer / 0.28) * 5.0;
      _sprite.position.setValues(
        size.x / 2 + math.sin(_idleTime * 68) * intensity,
        size.y,
      );
      _sprite.angle = math.sin(_idleTime * 54) * 0.03 * (_shakeTimer / 0.28);
    } else {
      _sprite.position.setValues(size.x / 2, size.y);
      _sprite.angle = 0;
    }

    if (_flashTimer > 0) {
      _flashTimer = math.max(0, _flashTimer - dt);
      _sprite.opacity = 0.65;
    } else {
      _sprite.opacity = 1.0;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (!showHealthBar) return;

    // Draw crisp overhead 0–100% health bar above the structure sprite.
    const barW = 74.0;
    const barH = 10.0;
    final barX = (size.x - barW) / 2;
    const barY = -16.0;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(barX, barY, barW, barH),
      const Radius.circular(4),
    );
    canvas.drawRRect(rrect, Paint()..color = const Color(0xCC1E242B));

    final fillColor = hpRatio > 0.55
        ? const Color(0xFF4CD964)
        : (hpRatio > 0.25 ? const Color(0xFFFFC107) : const Color(0xFFFF5252));
    if (hpRatio > 0) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(barX + 1.5, barY + 1.5, (barW - 3) * hpRatio, barH - 3),
        const Radius.circular(3),
      );
      canvas.drawRRect(fillRect, Paint()..color = fillColor);
    }

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFF11161C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final pct = '${(hpRatio * 100).round()}%';
    final textPainter = TextPainter(
      text: TextSpan(
        text: pct,
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          shadows: [Shadow(color: Color(0xFF000000), blurRadius: 2)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(barX + (barW - textPainter.width) / 2, barY - 0.5),
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (isDestroyed) return;
    if (other is FallingDebris && other.tryResolve()) {
      applyDamage(other.kind.damage);
      parent?.add(
        ShatterBurst(
          position: Vector2(other.position.x, other.position.y),
          color: other.kind.burstColor,
          count: 10,
        ),
      );
    }
  }
}
