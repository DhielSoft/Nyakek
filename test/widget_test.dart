import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:village_defense/game/components/falling_debris.dart';
import 'package:village_defense/game/components/village_structure.dart';
import 'package:village_defense/game/game_assets.dart';
import 'package:village_defense/game/village_defense_game.dart';
import 'package:village_defense/main.dart';

void main() {
  test('All declared sprite assets exist in assets/images/', () {
    expect(GameAssets.all.length, 18);
    for (final file in GameAssets.all) {
      expect(
        File('assets/images/$file').existsSync(),
        isTrue,
        reason: 'Missing sprite asset: assets/images/$file',
      );
    }
  });

  test('DebrisKind point values match PRD', () {
    expect(DebrisKind.brick.points, 10);
    expect(DebrisKind.stone.points, 10);
    expect(DebrisKind.alienRock.points, 15);
  });

  test('VillageStructure damage clamps at zero and marks destroyed', () {
    var damagedCount = 0;
    final structure = VillageStructure(
      kind: StructureKind.church,
      position: Vector2.zero(),
      size: Vector2(100, 100),
      maxHp: 50,
      onDamaged: (_) => damagedCount += 1,
    );

    structure.applyDamage(20);
    expect(structure.hp, 30);
    expect(structure.isDestroyed, isFalse);

    structure.applyDamage(100);
    expect(structure.hp, 0);
    expect(structure.isDestroyed, isTrue);
    expect(damagedCount, 2);
  });

  testWidgets('VillageDefenseApp mounts GameWidget and PRD HUD overlay', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VillageDefenseApp());
    expect(find.byType(GameWidget<VillageDefenseGame>), findsOneWidget);
    expect(find.text('SAVED: 0 / 30'), findsOneWidget);
    expect(find.text('STAGE 1 - YEI VILLAGE'), findsOneWidget);
    expect(find.text('SCORE: 0'), findsOneWidget);
    expect(
      find.text('TOUCH TO SHOOT • DRAG TO MOVE LEFT/RIGHT'),
      findsOneWidget,
    );
  });
}
