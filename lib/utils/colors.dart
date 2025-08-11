import 'package:flutter/material.dart';
import '../models/rarity.dart';

class GameColors {
  static Color getRarityColor(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return Colors.grey[600]!;
      case Rarity.rare:
        return Colors.blue[600]!;
      case Rarity.epic:
        return Colors.purple[600]!;
      case Rarity.legendary:
        return Colors.amber[600]!;
    }
  }

  static Color getRarityColorLight(Rarity rarity) {
    switch (rarity) {
      case Rarity.common:
        return Colors.grey;
      case Rarity.rare:
        return Colors.blue;
      case Rarity.epic:
        return Colors.purple;
      case Rarity.legendary:
        return Colors.amber;
    }
  }
}
