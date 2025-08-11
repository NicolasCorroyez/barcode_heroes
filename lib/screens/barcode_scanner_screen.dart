import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/character.dart';
import '../services/character_generator_service.dart';
import '../utils/colors.dart';
import '../utils/validators.dart';
import '../utils/constants.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final GameState gameState;
  final Function(GameState) onGameStateUpdate;

  const BarcodeScannerScreen({
    super.key,
    required this.gameState,
    required this.onGameStateUpdate,
  });

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final TextEditingController _barcodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner Code-Barres'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCameraSimulation(),
            const SizedBox(height: 24),
            _buildBarcodeInput(),
            const SizedBox(height: 16),
            _buildScanButton(),
            const SizedBox(height: 24),
            _buildInfoPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraSimulation() {
    return Expanded(
      flex: 2,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey[500]),
            const SizedBox(height: 16),
            Text(
              'Caméra du téléphone',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mode simulation pour le prototype',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeInput() {
    return TextField(
      controller: _barcodeController,
      decoration: InputDecoration(
        labelText: 'Code-barres (simulation)',
        hintText: 'Entrez un code pour test',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(GameConstants.borderRadius),
        ),
        prefixIcon: const Icon(Icons.qr_code),
      ),
    );
  }

  Widget _buildScanButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _simulateScan,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GameConstants.borderRadius),
          ),
        ),
        child: const Text(
          'Simuler Scan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildInfoPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(GameConstants.borderRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue[600]),
              const SizedBox(width: 8),
              Text(
                'Informations',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '• Chaque code-barres génère un personnage unique\n'
            '• Le même code au niveau 5 donnera un personnage différent qu\'au niveau 1\n'
            '• Un code-barres ne peut être scanné qu\'une seule fois',
            style: TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _simulateScan() {
    final barcode = _barcodeController.text.trim();

    if (!GameValidators.isValidBarcode(barcode)) {
      _showErrorSnackBar('Veuillez entrer un code-barres');
      return;
    }

    if (GameValidators.isBarcodeAlreadyScanned(
      barcode,
      widget.gameState.scannedBarcodes,
    )) {
      _showErrorSnackBar('Ce code-barres a déjà été scanné !');
      return;
    }

    final newCharacter = CharacterGeneratorService.generateFromBarcode(
      barcode,
      widget.gameState.playerLevel,
    );
    final newGameState = GameState(
      playerLevel: widget.gameState.playerLevel,
      experience:
          widget.gameState.experience + GameConstants.scanExperienceReward,
      experienceToNext: widget.gameState.experienceToNext,
      bossesDefeated: widget.gameState.bossesDefeated,
      scannedBarcodes: {...widget.gameState.scannedBarcodes, barcode},
      characters: [...widget.gameState.characters, newCharacter],
    );

    widget.onGameStateUpdate(newGameState);
    _showNewCharacterDialog(newCharacter);
    _barcodeController.clear();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showNewCharacterDialog(Character character) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Nouveau Personnage !'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 80,
                  decoration: BoxDecoration(
                    color: GameColors.getRarityColorLight(character.rarity),
                    borderRadius: BorderRadius.circular(
                      GameConstants.borderRadius,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      character.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Rareté: ${character.rarity.toString().split('.').last}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('❤️ HP: ${character.maxHp}'),
                Text('⚔️ Attaque: ${character.attack}'),
                Text('🛡️ Défense: ${character.defense}'),
                Text('⚡ Points d\'action: ${character.maxActionPoints}'),
                Text('Type: ${character.type}'),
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
}
