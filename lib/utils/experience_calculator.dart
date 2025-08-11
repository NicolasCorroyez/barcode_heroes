import 'constants.dart';

class ExperienceCalculator {
  static int calculateExperienceGained(int playerLevel) {
    return GameConstants.baseExperienceReward + (playerLevel * 10);
  }

  static int calculateExperienceRequired(int level) {
    return GameConstants.baseExperienceRequired +
        (level * GameConstants.experienceMultiplier);
  }

  static Map<String, dynamic> processLevelUp(
    int currentLevel,
    int currentExp,
    int expToNext,
    int expGained,
  ) {
    var newLevel = currentLevel;
    var newExp = currentExp + expGained;
    var newExpToNext = expToNext;
    bool leveledUp = false;

    if (newExp >= newExpToNext) {
      leveledUp = true;
      newLevel++;
      newExp = newExp - newExpToNext;
      newExpToNext = calculateExperienceRequired(newLevel);
    }

    return {
      'level': newLevel,
      'experience': newExp,
      'experienceToNext': newExpToNext,
      'leveledUp': leveledUp,
    };
  }
}
