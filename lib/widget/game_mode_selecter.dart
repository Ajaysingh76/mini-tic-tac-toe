import 'package:flutter/material.dart';
import 'package:tic_tac/model/gamemode.dart';

class GameModeSelector extends StatelessWidget {
  final Function(GameMode) onSelectMode;

  const GameModeSelector({super.key, required this.onSelectMode});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Choose Your Game Mode',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            icon: const Icon(Icons.people),
            label: const Text('Two Player', style: TextStyle()),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              textStyle: const TextStyle(fontSize: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () => onSelectMode(GameMode.twoPlayer),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            icon: const Icon(Icons.computer),
            label: const Text('Vs. Computer', style: TextStyle()),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              textStyle: const TextStyle(fontSize: 18),
            ),
            onPressed: () => onSelectMode(GameMode.vsCPU),
          ),
        ],
      ),
    );
  }
}
