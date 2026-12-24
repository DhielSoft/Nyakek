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
      // TODO: Wire up LoadingScreen, MenuScreen, and navigation flow.
      home: const _GamePlaceholderPage(),
    );
  }
}

class _GamePlaceholderPage extends StatelessWidget {
  const _GamePlaceholderPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<VillageDefenseGame>.controlled(
        gameFactory: VillageDefenseGame.new,
      ),
    );
  }
}
