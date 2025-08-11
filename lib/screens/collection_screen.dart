import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/character.dart';
import '../widgets/character_card.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';

class CollectionScreen extends StatelessWidget {
  final GameState gameState;

  const CollectionScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Collection (${gameState.characters.length})'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body:
          gameState.characters.isEmpty
              ? _buildEmptyState()
              : _buildCharacterGrid(),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Aucun personnage dans votre collection',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Scannez des codes-barres pour commencer !',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterGrid() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: gameState.characters.length,
        itemBuilder: (context, index) {
          return CharacterCard(
            character: gameState.characters[index],
            onTap:
                () =>
                    _showCharacterDetails(context, gameState.characters[index]),
          );
        },
      ),
    );
  }

  void _showCharacterDetails(BuildContext context, Character character) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(character.name),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(
                    color: GameColors.getRarityColor(character.rarity),
                    borderRadius: BorderRadius.circular(
                      GameConstants.borderRadius,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        GameColors.getRarityColor(character.rarity),
                        GameColors.getRarityColor(
                          character.rarity,
                        ).withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      character.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDetailRow(
                  'Rareté',
                  character.rarity.toString().split('.').last,
                ),
                _buildDetailRow('Type', character.type),
                _buildDetailRow('Élément', character.element),
                _buildDetailRow(
                  'Scanné au niveau',
                  (character.id.split('-').last).replaceAll('level', ''),
                ),
                const Divider(),
                _buildDetailRow(
                  'Points de vie',
                  '${character.currentHp}/${character.maxHp}',
                ),
                _buildDetailRow('Attaque', character.attack.toString()),
                _buildDetailRow('Défense', character.defense.toString()),
                _buildDetailRow(
                  'Points d\'action',
                  character.maxActionPoints.toString(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Fermer'),
              ),
            ],
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}
