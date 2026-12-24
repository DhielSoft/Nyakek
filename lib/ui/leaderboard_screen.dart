import 'package:material_ui/material_ui.dart';

/// Placeholder leaderboard screen displaying top scores.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Load and display local/global high scores and wave records.
    // TODO: Add filter tabs (All-Time, Weekly, Friends) if supported.
    return const Scaffold(
      body: Center(
        child: Text('Leaderboard'),
      ),
    );
  }
}
