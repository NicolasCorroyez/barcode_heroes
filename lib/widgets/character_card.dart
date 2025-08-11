// lib/widgets/character_card.dart
import 'package:flutter/material.dart';
import '../models/character.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../services/pixel_art_generator.dart';
import '../widgets/character_card.dart';

class CharacterCard extends StatelessWidget {
  final Character character;
  final VoidCallback? onTap;
  final bool isSelected;

  const CharacterCard({
    super.key,
    required this.character,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 8 : GameConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GameConstants.borderRadius),
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GameConstants.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        GameColors.getRarityColor(
                          character.rarity,
                        ).withOpacity(0.3),
                        GameColors.getRarityColor(
                          character.rarity,
                        ).withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: GameColors.getRarityColor(character.rarity),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Sprite pixelisé du personnage
                      PixelCharacterGenerator.generatePixelCharacter(
                        character: character,
                        size: 64, // Taille du sprite
                      ),
                      const SizedBox(height: 4),
                      Text(
                        character.name,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: GameColors.getRarityColor(
                    character.rarity,
                  ).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  character.rarity.toString().split('.').last.toUpperCase(),
                  style: TextStyle(
                    color: GameColors.getRarityColor(character.rarity),
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    '❤️',
                    '${character.currentHp}/${character.maxHp}',
                  ),
                  _buildStatItem('⚔️', '${character.attack}'),
                  _buildStatItem('🛡️', '${character.defense}'),
                  _buildStatItem('⚡', '${character.maxActionPoints}'),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                character.type.toUpperCase(),
                style: TextStyle(
                  fontSize: 8,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 12)),
        Text(
          value,
          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
