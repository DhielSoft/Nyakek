import 'package:material_ui/material_ui.dart';

/// Placeholder loading screen shown while assets and game state initialize.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Show game logo, progress bar, and preload Flame assets/audio.
    // TODO: Navigate to MenuScreen once initialization finishes.
    return const Scaffold(
      body: Center(
        child: Text('Loading Village Defense...'),
      ),
    );
  }
}
