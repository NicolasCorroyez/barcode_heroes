import 'character.dart';

class GameState {
  int playerLevel;
  int experience;
  int experienceToNext;
  int bossesDefeated;
  Set<String> scannedBarcodes;
  List<Character> characters;

  GameState({
    this.playerLevel = 1,
    this.experience = 0,
    this.experienceToNext = 100,
    this.bossesDefeated = 0,
    this.scannedBarcodes = const {},
    this.characters = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'playerLevel': playerLevel,
      'experience': experience,
      'experienceToNext': experienceToNext,
      'bossesDefeated': bossesDefeated,
      'scannedBarcodes': scannedBarcodes.toList(),
      'characters': characters.map((c) => c.toJson()).toList(),
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      playerLevel: json['playerLevel'] ?? 1,
      experience: json['experience'] ?? 0,
      experienceToNext: json['experienceToNext'] ?? 100,
      bossesDefeated: json['bossesDefeated'] ?? 0,
      scannedBarcodes: Set<String>.from(json['scannedBarcodes'] ?? []),
      characters:
          (json['characters'] as List<dynamic>?)
              ?.map((c) => Character.fromJson(c))
              .toList() ??
          [],
    );
  }
}
