import 'dart:math';
import '../models/character.dart';
import '../models/rarity.dart';

class CharacterGeneratorService {
  static const List<String> colors = [
    'red',
    'blue',
    'green',
    'purple',
    'orange',
    'pink',
    'cyan',
    'yellow',
  ];

  static const List<String> types = [
    'warrior',
    'mage',
    'archer',
    'paladin',
    'rogue',
    'beast',
    'dragon',
    'elemental',
  ];

  static const List<String> elements = [
    'fire',
    'water',
    'earth',
    'air',
    'light',
    'dark',
  ];

  static const List<String> prefixes = [
    'Brave',
    'Dark',
    'Swift',
    'Mighty',
    'Wise',
    'Ancient',
    'Noble',
    'Wild',
    'Frost',
    'Storm',
    'Shadow',
    'Light',
    'Iron',
    'Golden',
    'Silver',
    'Crystal',
  ];

  static const List<String> suffixes = [
    'blade',
    'heart',
    'wing',
    'fist',
    'mind',
    'soul',
    'storm',
    'flame',
    'shield',
    'bow',
    'staff',
    'claw',
    'horn',
    'eye',
    'stone',
    'crown',
  ];

  static const Map<Rarity, int> rarityWeights = {
    Rarity.common: 60,
    Rarity.rare: 30,
    Rarity.epic: 9,
    Rarity.legendary: 1,
  };

  static const Map<Rarity, double> rarityMultipliers = {
    Rarity.common: 1.0,
    Rarity.rare: 1.2,
    Rarity.epic: 1.5,
    Rarity.legendary: 2.0,
  };

  static Character generateFromBarcode(String barcode, int playerLevel) {
    final combinedString = '$barcode-level$playerLevel';
    final hash = _simpleHash(combinedString);
    final rarity = _generateRarity(hash);

    final stats = _generateStats(hash, playerLevel, rarity);
    final appearance = _generateAppearance(hash);
    final name = _generateName(hash);

    return Character(
      id: '${_simpleHash(barcode)}-$playerLevel',
      name: name,
      rarity: rarity,
      maxHp: stats['hp']!,
      currentHp: stats['hp']!,
      attack: stats['attack']!,
      defense: stats['defense']!,
      color: appearance['color']!,
      type: appearance['type']!,
      element: appearance['element']!,
      barcode: barcode,
      requiredLevel: 1,
      maxActionPoints: _calculateActionPoints(rarity),
    );
  }

  static int _simpleHash(String str) {
    int hash = 0;
    for (int i = 0; i < str.length; i++) {
      final char = str.codeUnitAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & 0xFFFFFFFF;
    }
    return hash.abs();
  }

  static Rarity _generateRarity(int hash) {
    final random = (hash % 100) + 1;
    if (random <= rarityWeights[Rarity.legendary]!) return Rarity.legendary;
    if (random <=
        rarityWeights[Rarity.legendary]! + rarityWeights[Rarity.epic]!)
      return Rarity.epic;
    if (random <=
        rarityWeights[Rarity.legendary]! +
            rarityWeights[Rarity.epic]! +
            rarityWeights[Rarity.rare]!)
      return Rarity.rare;
    return Rarity.common;
  }

  static Map<String, int> _generateStats(
    int hash,
    int playerLevel,
    Rarity rarity,
  ) {
    final multiplier = rarityMultipliers[rarity]!;
    final baseHp = ((20 + (playerLevel * 5)) * multiplier).floor();
    final baseAttack = ((10 + (playerLevel * 2)) * multiplier).floor();
    final baseDefense = ((5 + playerLevel) * multiplier).floor();
    final variation = (hash % 21) - 10;

    return {
      'hp': max(1, baseHp + variation),
      'attack': max(1, baseAttack + (variation / 2).floor()),
      'defense': max(1, baseDefense + (variation / 3).floor()),
    };
  }

  static Map<String, String> _generateAppearance(int hash) {
    return {
      'color': colors[hash % colors.length],
      'type': types[(hash >> 3) % types.length],
      'element': elements[(hash >> 6) % elements.length],
    };
  }

  static String _generateName(int hash) {
    final prefix = prefixes[hash % prefixes.length];
    final suffix = suffixes[(hash >> 4) % suffixes.length];
    return '$prefix$suffix';
  }

  static int _calculateActionPoints(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return 2;
      case Rarity.rare:
        return 3;
      case Rarity.epic:
        return 3;
      case Rarity.legendary:
        return 4;
    }
  }
}
