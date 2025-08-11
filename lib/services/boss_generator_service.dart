import '../models/boss.dart';

class BossGeneratorService {
  static Boss generateBoss(int playerLevel) {
    final multiplier = 1.5 + (playerLevel * 0.1);
    return Boss(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Boss Niveau $playerLevel',
      maxHp: (100 * multiplier).floor(),
      currentHp: (100 * multiplier).floor(),
      attack: (25 * multiplier).floor(),
      defense: (10 * multiplier).floor(),
      level: playerLevel,
    );
  }
}
