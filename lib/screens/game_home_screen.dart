import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../services/game_data_service.dart';
import '../widgets/menu_button.dart';
import '../widgets/progress_bars.dart';
import '../utils/constants.dart';
import 'barcode_scanner_screen.dart';
import 'collection_screen.dart';
import 'battle_screen.dart';
import 'shop_screen.dart';

class GameHomeScreen extends StatefulWidget {
  const GameHomeScreen({super.key});

  @override
  State<GameHomeScreen> createState() => _GameHomeScreenState();
}

class _GameHomeScreenState extends State<GameHomeScreen>
    with TickerProviderStateMixin {
  GameState _gameState = GameState();
  late AnimationController _levelProgressController;
  late Animation<double> _levelProgressAnimation;

  @override
  void initState() {
    super.initState();
    _levelProgressController = AnimationController(
      duration: const Duration(
        milliseconds: GameConstants.levelProgressAnimationDuration,
      ),
      vsync: this,
    );
    _levelProgressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _levelProgressController,
        curve: Curves.easeInOut,
      ),
    );
    _loadGameState();
  }

  @override
  void dispose() {
    _levelProgressController.dispose();
    super.dispose();
  }

  Future<void> _loadGameState() async {
    final gameState = await GameDataService.loadGameState();
    setState(() {
      _gameState = gameState;
    });
    _levelProgressController.forward();
  }

  Future<void> _saveGameState() async {
    await GameDataService.saveGameState(_gameState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E3A8A), Color(0xFF7C3AED)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildPlayerStats(),
              Expanded(child: _buildMainMenu()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Barcode Heroes',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Niveau ${_gameState.playerLevel}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(
                    'Niveau ${_gameState.playerLevel}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                '${_gameState.bossesDefeated}/${GameConstants.bossesPerLevel} Boss',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GameProgressBars(
            experience: _gameState.experience,
            experienceToNext: _gameState.experienceToNext,
            bossesDefeated: _gameState.bossesDefeated,
            animation: _levelProgressAnimation,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_gameState.experience}/${_gameState.experienceToNext} EXP',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                'Codes: ${_gameState.scannedBarcodes.length}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          if (_gameState.bossesDefeated == 9) _buildLevelWarning(),
        ],
      ),
    );
  }

  Widget _buildLevelWarning() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange[100],
        borderRadius: BorderRadius.circular(GameConstants.borderRadius),
        border: Border.all(color: Colors.orange[300]!),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.warning, size: 16, color: Colors.orange),
          SizedBox(width: 4),
          Text(
            'Prochain boss = Nouveau niveau !',
            style: TextStyle(
              fontSize: 12,
              color: Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainMenu() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MenuButton(
            icon: Icons.qr_code_scanner,
            title: 'Scanner Code-Barres',
            subtitle: 'Découvrir de nouveaux personnages',
            color: Colors.green,
            onTap: _navigateToScanner,
          ),
          const SizedBox(height: 16),
          MenuButton(
            icon: Icons.people,
            title: 'Collection',
            subtitle: '${_gameState.characters.length} personnages',
            color: Colors.blue,
            onTap: _navigateToCollection,
          ),
          const SizedBox(height: 16),
          MenuButton(
            icon: Icons.sports_martial_arts,
            title: 'Combat Boss',
            subtitle: 'Affronter des ennemis puissants',
            color: Colors.red,
            onTap: _gameState.characters.isNotEmpty ? _navigateToBattle : null,
          ),
          const SizedBox(height: 16),
          MenuButton(
            icon: Icons.store,
            title: 'Boutique & Boosts',
            subtitle: 'Améliorations et bonus',
            color: Colors.purple,
            onTap: _navigateToShop,
          ),
        ],
      ),
    );
  }

  void _navigateToScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BarcodeScannerScreen(
              gameState: _gameState,
              onGameStateUpdate: (newGameState) {
                setState(() => _gameState = newGameState);
                _saveGameState();
              },
            ),
      ),
    );
  }

  void _navigateToCollection() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CollectionScreen(gameState: _gameState),
      ),
    );
  }

  void _navigateToBattle() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => BattleScreen(
              gameState: _gameState,
              onGameStateUpdate: (newGameState) {
                setState(() => _gameState = newGameState);
                _saveGameState();
              },
            ),
      ),
    );
  }

  void _navigateToShop() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShopScreen(gameState: _gameState),
      ),
    );
  }
}
