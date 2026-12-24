import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:village_defense/game/village_defense_game.dart';
import 'package:village_defense/main.dart';

void main() {
  testWidgets('VillageDefenseApp mounts GameWidget smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const VillageDefenseApp());
    expect(find.byType(GameWidget<VillageDefenseGame>), findsOneWidget);
  });
}
