// lib/services/pixel_art_generator.dart
import 'package:flutter/material.dart';
import 'dart:math';
import '../models/character.dart';
import '../models/rarity.dart';

class PixelCharacterGenerator {
  static const int spriteSize = 24; // 24x24 pixels pour plus de détail
  static const double pixelSize = 2.0; // Taille de chaque pixel à l'affichage

  // Templates de base pour différents types de personnages
  static Map<String, List<List<int>>> characterTemplates = {
    'warrior': [
      // Ligne 0-5: Tête et cheveux
      [0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 2, 2, 1, 1, 1, 1, 1, 1, 2, 2, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 3, 3, 1, 1, 3, 3, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 6-8: Visage
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 4, 4, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 9-11: Épaules et armure
      [0, 0, 0, 0, 0, 0, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 0, 0, 0, 0],
      // Ligne 12-15: Corps et bras
      [0, 0, 0, 0, 5, 5, 5, 1, 1, 5, 5, 5, 5, 5, 5, 1, 1, 5, 5, 5, 0, 0, 0, 0],
      [0, 0, 0, 0, 5, 5, 1, 1, 1, 5, 5, 5, 5, 5, 5, 1, 1, 1, 5, 5, 0, 0, 0, 0],
      [0, 0, 0, 0, 5, 5, 1, 1, 1, 5, 5, 5, 5, 5, 5, 1, 1, 1, 5, 5, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 1, 1, 1, 1, 5, 5, 5, 5, 5, 5, 1, 1, 1, 1, 0, 0, 0, 0, 0],
      // Ligne 16-19: Jambes
      [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 6, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 6, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 20-23: Pieds
      [0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 0, 0],
    ],
    'mage': [
      // Ligne 0-5: Chapeau pointu et tête
      [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 8, 8, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 8, 8, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 8, 8, 1, 1, 1, 1, 1, 1, 1, 8, 8, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 6-8: Visage
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 3, 3, 1, 1, 3, 3, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 4, 4, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 9-15: Robe
      [0, 0, 0, 0, 0, 0, 0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 9, 9, 9, 1, 1, 9, 9, 9, 9, 9, 9, 1, 1, 9, 9, 9, 0, 0, 0, 0],
      [0, 0, 0, 9, 9, 9, 1, 1, 1, 9, 9, 9, 9, 9, 9, 1, 1, 1, 9, 9, 9, 0, 0, 0],
      [0, 0, 0, 9, 9, 9, 1, 1, 1, 9, 9, 9, 9, 9, 9, 1, 1, 1, 9, 9, 9, 0, 0, 0],
      [0, 0, 9, 9, 9, 9, 1, 1, 1, 9, 9, 9, 9, 9, 9, 1, 1, 1, 9, 9, 9, 9, 0, 0],
      // Ligne 16-19: Bas de robe
      [0, 0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0, 0],
      [0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0],
      [0, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 0],
      [9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9],
      // Ligne 20-23: Pieds
      [0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 7, 7, 7, 7, 0, 0, 0, 0, 0, 0],
    ],
    'archer': [
      // Ligne 0-5: Capuche et tête
      [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
        0,
      ],
      [0, 0, 0, 0, 0, 0, 10, 10, 1, 1, 1, 1, 1, 1, 1, 1, 10, 10, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 10, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 10, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 3, 3, 1, 1, 3, 3, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 6-8: Visage
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 4, 4, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 9-15: Tunique et bras
      [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        10,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        10,
        10,
        10,
        1,
        1,
        10,
        10,
        10,
        10,
        10,
        10,
        1,
        1,
        10,
        10,
        10,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        10,
        10,
        1,
        1,
        1,
        10,
        10,
        10,
        10,
        10,
        10,
        1,
        1,
        1,
        10,
        10,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        10,
        10,
        1,
        1,
        1,
        10,
        10,
        10,
        10,
        10,
        10,
        1,
        1,
        1,
        10,
        10,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        1,
        1,
        1,
        1,
        10,
        10,
        10,
        10,
        10,
        10,
        1,
        1,
        1,
        1,
        0,
        0,
        0,
        0,
        0,
      ],
      // Ligne 16-19: Jambes
      [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 6, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 6, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0],
      [0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0],
      // Ligne 20-23: Bottes
      [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
      [
        0,
        0,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        11,
        11,
        11,
        11,
        0,
        0,
        0,
        0,
        0,
        0,
      ],
    ],
  };

  // Palettes de couleurs par rareté et type
  static Map<Rarity, Map<int, List<Color>>> colorPalettes = {
    Rarity.common: {
      1: [Color(0xFFFFDBB4), Color(0xFFE8B886), Color(0xFFD4985A)], // Peau
      2: [Color(0xFF8B4513), Color(0xFF654321), Color(0xFF3E2723)], // Cheveux
      3: [Color(0xFF000000)], // Yeux
      4: [Color(0xFFD32F2F), Color(0xFFE91E63)], // Bouche
      5: [Color(0xFF757575), Color(0xFF616161)], // Armure commune
      6: [Color(0xFF5D4037), Color(0xFF4E342E)], // Pantalon
      7: [Color(0xFF3E2723), Color(0xFF4E342E)], // Bottes
      8: [Color(0xFF1976D2), Color(0xFF1565C0)], // Chapeau mage
      9: [Color(0xFF1976D2), Color(0xFF0D47A1)], // Robe mage
      10: [Color(0xFF2E7D32), Color(0xFF1B5E20)], // Tunique archer
      11: [Color(0xFF3E2723), Color(0xFF5D4037)], // Bottes archer
    },
    Rarity.rare: {
      1: [Color(0xFFFFDBB4), Color(0xFFE8B886), Color(0xFFD4985A)], // Peau
      2: [
        Color(0xFF1565C0),
        Color(0xFF7B1FA2),
        Color(0xFF00796B),
      ], // Cheveux colorés
      3: [Color(0xFF1976D2), Color(0xFF00796B)], // Yeux colorés
      4: [Color(0xFFD32F2F), Color(0xFFE91E63)], // Bouche
      5: [Color(0xFF1976D2), Color(0xFF0D47A1)], // Armure bleue
      6: [Color(0xFF37474F), Color(0xFF263238)], // Pantalon
      7: [Color(0xFF263238), Color(0xFF37474F)], // Bottes
      8: [Color(0xFF7B1FA2), Color(0xFF4A148C)], // Chapeau mage violet
      9: [Color(0xFF6A1B9A), Color(0xFF4A148C)], // Robe mage violette
      10: [Color(0xFF00796B), Color(0xFF004D40)], // Tunique archer verte
      11: [Color(0xFF263238), Color(0xFF455A64)], // Bottes archer
    },
    Rarity.epic: {
      1: [Color(0xFFFFDBB4), Color(0xFFE8B886), Color(0xFFD4985A)], // Peau
      2: [
        Color(0xFFFFD700),
        Color(0xFFFF6B35),
        Color(0xFFE91E63),
      ], // Cheveux dorés
      3: [Color(0xFFE91E63), Color(0xFFFF6B35)], // Yeux brillants
      4: [Color(0xFFD32F2F), Color(0xFFE91E63)], // Bouche
      5: [Color(0xFF6A1B9A), Color(0xFF4A148C)], // Armure violette
      6: [Color(0xFF1A237E), Color(0xFF0D47A1)], // Pantalon
      7: [Color(0xFF4A148C), Color(0xFF6A1B9A)], // Bottes
      8: [Color(0xFFFF6F00), Color(0xFFE65100)], // Chapeau mage orange
      9: [Color(0xFFFF6F00), Color(0xFFEF6C00)], // Robe mage orange
      10: [Color(0xFF6A1B9A), Color(0xFF4A148C)], // Tunique archer violette
      11: [Color(0xFF4A148C), Color(0xFF6A1B9A)], // Bottes archer
    },
    Rarity.legendary: {
      1: [
        Color(0xFFFFDBB4),
        Color(0xFFFFE0B2),
        Color(0xFFFFF3E0),
      ], // Peau lumineuse
      2: [
        Color(0xFFFFD700),
        Color(0xFFFFC107),
        Color(0xFFFFEB3B),
      ], // Cheveux dorés
      3: [Color(0xFFFFD700), Color(0xFFFFC107)], // Yeux dorés
      4: [Color(0xFFFF6B35), Color(0xFFFFD700)], // Bouche
      5: [Color(0xFFFFD700), Color(0xFFFFC107)], // Armure dorée
      6: [Color(0xFFFFD700), Color(0xFFFFA000)], // Pantalon doré
      7: [Color(0xFFFF6F00), Color(0xFFFFD700)], // Bottes dorées
      8: [Color(0xFFFFD700), Color(0xFFFFC107)], // Chapeau mage doré
      9: [Color(0xFFFFD700), Color(0xFFFFA000)], // Robe mage dorée
      10: [Color(0xFFFFD700), Color(0xFFFFC107)], // Tunique archer dorée
      11: [Color(0xFFFF6F00), Color(0xFFFFD700)], // Bottes archer dorées
    },
  };

  static Widget generatePixelCharacter({
    required Character character,
    required double size,
  }) {
    // Sélectionner le template basé sur le type
    String templateType = _getTemplateType(character.type);
    List<List<int>> template =
        characterTemplates[templateType] ?? characterTemplates['warrior']!;

    // Générer les couleurs basées sur le hash et la rareté
    Map<int, Color> colors = _generateColors(character);

    return CustomPaint(
      size: Size(size, size),
      painter: PixelCharacterPainter(
        template: template,
        colors: colors,
        pixelSize: size / spriteSize,
      ),
    );
  }

  static String _getTemplateType(String characterType) {
    switch (characterType.toLowerCase()) {
      case 'warrior':
      case 'paladin':
      case 'beast':
        return 'warrior';
      case 'mage':
      case 'elemental':
      case 'dragon':
        return 'mage';
      case 'archer':
      case 'rogue':
        return 'archer';
      default:
        return 'warrior';
    }
  }

  static Map<int, Color> _generateColors(Character character) {
    Map<int, Color> colors = {0: Colors.transparent};
    Random random = Random(character.id.hashCode);

    Map<int, List<Color>> palette = colorPalettes[character.rarity]!;

    for (var entry in palette.entries) {
      List<Color> colorOptions = entry.value;
      colors[entry.key] = colorOptions[random.nextInt(colorOptions.length)];
    }

    return colors;
  }
}

class PixelCharacterPainter extends CustomPainter {
  final List<List<int>> template;
  final Map<int, Color> colors;
  final double pixelSize;

  PixelCharacterPainter({
    required this.template,
    required this.colors,
    required this.pixelSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int y = 0; y < template.length; y++) {
      for (int x = 0; x < template[y].length; x++) {
        int colorIndex = template[y][x];
        Color color = colors[colorIndex] ?? Colors.transparent;

        if (color != Colors.transparent) {
          final paint =
              Paint()
                ..color = color
                ..style = PaintingStyle.fill;

          canvas.drawRect(
            Rect.fromLTWH(x * pixelSize, y * pixelSize, pixelSize, pixelSize),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
