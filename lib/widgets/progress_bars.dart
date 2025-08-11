import 'package:flutter/material.dart';

class GameProgressBars extends StatelessWidget {
  final int experience;
  final int experienceToNext;
  final int bossesDefeated;
  final Animation<double> animation;

  const GameProgressBars({
    super.key,
    required this.experience,
    required this.experienceToNext,
    required this.bossesDefeated,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Column(
          children: [
            // Barre de progression EXP
            Row(
              children: [
                const Icon(Icons.trending_up, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                const Text(
                  'EXP:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (experience / experienceToNext) * animation.value,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Barre de progression Boss
            Row(
              children: [
                const Icon(
                  Icons.sports_martial_arts,
                  size: 16,
                  color: Colors.red,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Boss:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgressIndicator(
                    value: (bossesDefeated / 10) * animation.value,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
