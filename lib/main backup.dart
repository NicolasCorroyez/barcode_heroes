// pubspec.yaml dependencies needed:
/*
dependencies:
  flutter:
    sdk: flutter
  qr_code_scanner: ^1.0.1
  sqflite: ^2.3.0
  path: ^1.8.0
  shared_preferences: ^2.2.2
  flame: ^1.10.1
  audioplayers: ^5.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
*/

// main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BarcodeHeroesApp());
}

class BarcodeHeroesApp extends StatelessWidget {
  const BarcodeHeroesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barcode Heroes',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Roboto'),
      home: const GameHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Models
enum Rarity { common, rare, epic, legendary }

class Character {
  final String id;
  final String name;
  final Rarity rarity;
  final int maxHp;
  int currentHp;
  final int attack;
  final int defense;
  final String color;
  final String type;
  final String element;
  final String barcode;
  final int requiredLevel;
  final int maxActionPoints;
  int currentActionPoints;

  Character({
    required this.id,
    required this.name,
    required this.rarity,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.color,
    required this.type,
    required this.element,
    required this.barcode,
    required this.requiredLevel,
    int? maxActionPoints,
    int? currentActionPoints,
  }) : maxActionPoints = maxActionPoints ?? 3,
       currentActionPoints = currentActionPoints ?? (maxActionPoints ?? 3);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rarity': rarity.toString(),
      'maxHp': maxHp,
      'currentHp': currentHp,
      'attack': attack,
      'defense': defense,
      'color': color,
      'type': type,
      'element': element,
      'barcode': barcode,
      'requiredLevel': requiredLevel,
      'maxActionPoints': maxActionPoints,
      'currentActionPoints': currentActionPoints,
    };
  }

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'],
      name: json['name'],
      rarity: Rarity.values.firstWhere((e) => e.toString() == json['rarity']),
      maxHp: json['maxHp'],
      currentHp: json['currentHp'],
      attack: json['attack'],
      defense: json['defense'],
      color: json['color'],
      type: json['type'],
      element: json['element'],
      barcode: json['barcode'],
      requiredLevel: json['requiredLevel'],
      maxActionPoints: json['maxActionPoints'] ?? 3,
      currentActionPoints: json['currentActionPoints'] ?? 3,
    );
  }

  void resetActionPoints() {
    currentActionPoints = maxActionPoints;
  }

  bool canPerformAction(String actionType) {
    final cost = getActionCost(actionType);
    return currentActionPoints >= cost;
  }

  int getActionCost(String actionType) {
    switch (actionType) {
      case 'heal':
        return 1;
      case 'attack':
        return 1;
      case 'strong_attack':
        return 2;
      case 'pass':
        return 0;
      default:
        return 1;
    }
  }

  void consumeActionPoints(String actionType) {
    final cost = getActionCost(actionType);
    currentActionPoints = (currentActionPoints - cost).clamp(
      0,
      maxActionPoints,
    );
  }
}

class Boss {
  final String id;
  final String name;
  final int maxHp;
  int currentHp;
  final int attack;
  final int defense;
  final int level;

  Boss({
    required this.id,
    required this.name,
    required this.maxHp,
    required this.currentHp,
    required this.attack,
    required this.defense,
    required this.level,
  });
}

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

// Character Generator
class CharacterGenerator {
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
    // Combiner le code-barres avec le niveau du joueur pour créer un hash unique
    final combinedString = '$barcode-level$playerLevel';
    final hash = _simpleHash(combinedString);
    final rarity = _generateRarity(hash);

    final stats = _generateStats(hash, playerLevel, rarity);
    final appearance = _generateAppearance(hash);
    final name = _generateName(hash);

    return Character(
      id: '${_simpleHash(barcode)}-$playerLevel', // ID unique par niveau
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
      requiredLevel: 1, // Tous les personnages sont maintenant accessibles
      maxActionPoints: _calculateActionPoints(rarity), // PA basé sur la rareté
    );
  }

  static int _simpleHash(String str) {
    int hash = 0;
    for (int i = 0; i < str.length; i++) {
      final char = str.codeUnitAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & 0xFFFFFFFF; // 32-bit integer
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

    // Variation basée sur le hash
    final variation = (hash % 21) - 10; // -10 à +10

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

// Game Data Manager
class GameDataManager {
  static const String _gameStateKey = 'gameState';
  static GameState? _cachedGameState;

  static Future<GameState> loadGameState() async {
    if (_cachedGameState != null) return _cachedGameState!;

    final prefs = await SharedPreferences.getInstance();
    final gameStateJson = prefs.getString(_gameStateKey);

    if (gameStateJson != null) {
      final Map<String, dynamic> json = jsonDecode(gameStateJson);
      _cachedGameState = GameState.fromJson(json);
    } else {
      _cachedGameState = GameState();
    }

    return _cachedGameState!;
  }

  static Future<void> saveGameState(GameState gameState) async {
    final prefs = await SharedPreferences.getInstance();
    final gameStateJson = jsonEncode(gameState.toJson());
    await prefs.setString(_gameStateKey, gameStateJson);
    _cachedGameState = gameState;
  }
}

// Main Game Screen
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
      duration: const Duration(milliseconds: 1000),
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
    final gameState = await GameDataManager.loadGameState();
    setState(() {
      _gameState = gameState;
    });
    _levelProgressController.forward();
  }

  Future<void> _saveGameState() async {
    await GameDataManager.saveGameState(_gameState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E3A8A), // Blue-900
              Color(0xFF7C3AED), // Purple-600
            ],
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
                '${_gameState.bossesDefeated}/10 Boss',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                '${_gameState.bossesDefeated}/10 Boss',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _levelProgressAnimation,
            builder: (context, child) {
              return Column(
                children: [
                  // Barre de progression EXP
                  Row(
                    children: [
                      const Icon(
                        Icons.trending_up,
                        size: 16,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'EXP:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value:
                              (_gameState.experience /
                                  _gameState.experienceToNext) *
                              _levelProgressAnimation.value,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Barre de progression Boss
                  Row(
                    children: [
                      const Icon(
                        Icons.sports_martial_arts,
                        size: 16,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Boss:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LinearProgressIndicator(
                          value:
                              (_gameState.bossesDefeated / 10) *
                              _levelProgressAnimation.value,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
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
          if (_gameState.bossesDefeated == 9)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  const Text(
                    'Prochain boss = Nouveau niveau !',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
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
          _buildMenuButton(
            icon: Icons.qr_code_scanner,
            title: 'Scanner Code-Barres',
            subtitle: 'Découvrir de nouveaux personnages',
            color: Colors.green,
            onTap: () => _navigateToScanner(),
          ),
          const SizedBox(height: 16),
          _buildMenuButton(
            icon: Icons.people,
            title: 'Collection',
            subtitle: '${_gameState.characters.length} personnages',
            color: Colors.blue,
            onTap: () => _navigateToCollection(),
          ),
          const SizedBox(height: 16),
          _buildMenuButton(
            icon: Icons.sports_martial_arts,
            title: 'Combat Boss',
            subtitle: 'Affronter des ennemis puissants',
            color: Colors.red,
            onTap:
                _gameState.characters.isNotEmpty
                    ? () => _navigateToBattle()
                    : null,
          ),
          const SizedBox(height: 16),
          _buildMenuButton(
            icon: Icons.store,
            title: 'Boutique & Boosts',
            subtitle: 'Améliorations et bonus',
            color: Colors.purple,
            onTap: () => _navigateToShop(),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Container(
      width: double.infinity,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 4,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: onTap != null ? Colors.black87 : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: onTap != null ? Colors.grey[600] : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: onTap != null ? Colors.grey[400] : Colors.grey[300],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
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
                setState(() {
                  _gameState = newGameState;
                });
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
                setState(() {
                  _gameState = newGameState;
                });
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

// Barcode Scanner Screen (Simulation for prototype)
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
            Expanded(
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
                    Icon(
                      Icons.qr_code_scanner,
                      size: 80,
                      color: Colors.grey[500],
                    ),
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
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _barcodeController,
              decoration: InputDecoration(
                labelText: 'Code-barres (simulation)',
                hintText: 'Entrez un code pour test',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.qr_code),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _simulateScan(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Simuler Scan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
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
                    '• Certains personnages sont verrouillés selon votre niveau\n'
                    '• Un code-barres ne peut être scanné qu\'une seule fois',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _simulateScan() {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un code-barres')),
      );
      return;
    }

    if (widget.gameState.scannedBarcodes.contains(barcode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ce code-barres a déjà été scanné !'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newCharacter = CharacterGenerator.generateFromBarcode(
      barcode,
      widget.gameState.playerLevel,
    );

    // Supprimer la vérification du niveau requis car tous les codes-barres fonctionnent maintenant

    // Donner un peu d'expérience aussi pour le scan
    final newGameState = GameState(
      playerLevel: widget.gameState.playerLevel,
      experience: widget.gameState.experience + 10, // Petite récompense EXP
      experienceToNext: widget.gameState.experienceToNext,
      bossesDefeated: widget.gameState.bossesDefeated,
      scannedBarcodes: {...widget.gameState.scannedBarcodes, barcode},
      characters: [...widget.gameState.characters, newCharacter],
    );

    widget.onGameStateUpdate(newGameState);

    // Afficher dialog avec le nouveau personnage
    _showNewCharacterDialog(newCharacter);

    _barcodeController.clear();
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
                    color: _getRarityColor(character.rarity),
                    borderRadius: BorderRadius.circular(12),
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

  Color _getRarityColor(Rarity rarity) {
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

// Collection Screen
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
              ? const Center(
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
              )
              : Padding(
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
                    final character = gameState.characters[index];
                    return _buildCharacterCard(context, character);
                  },
                ),
              ),
    );
  }

  Widget _buildCharacterCard(BuildContext context, Character character) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showCharacterDetails(context, character),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _getRarityColor(character.rarity),
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getRarityColor(character.rarity),
                        _getRarityColor(character.rarity).withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        character.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          character.rarity
                              .toString()
                              .split('.')
                              .last
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
              const SizedBox(height: 4),
              Text(
                character.type.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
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
        Text(emoji, style: const TextStyle(fontSize: 16)),
        Text(
          value,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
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
                    color: _getRarityColor(character.rarity),
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getRarityColor(character.rarity),
                        _getRarityColor(character.rarity).withOpacity(0.7),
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

  Color _getRarityColor(Rarity rarity) {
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
}

// Battle Screen
class BattleScreen extends StatefulWidget {
  final GameState gameState;
  final Function(GameState) onGameStateUpdate;

  const BattleScreen({
    super.key,
    required this.gameState,
    required this.onGameStateUpdate,
  });

  @override
  State<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends State<BattleScreen>
    with TickerProviderStateMixin {
  List<Character> selectedTeam = [];
  Boss? currentBoss;
  String battlePhase = 'select'; // select, combat, boss_turn, victory, defeat
  int currentTurn = 0;
  bool qteActive = false;
  bool qteResult = false;
  String currentAction = '';
  int currentCharacterIndex = -1;

  late AnimationController _qteController;
  late AnimationController _damageController;
  late Animation<double> _qteAnimation;
  late Animation<double> _damageAnimation;

  @override
  void initState() {
    super.initState();
    _qteController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _damageController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _qteAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _qteController, curve: Curves.easeInOut));
    _damageAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _damageController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _qteController.dispose();
    _damageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Combat Boss'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: _buildBattleContent(),
    );
  }

  Widget _buildBattleContent() {
    switch (battlePhase) {
      case 'select':
        return _buildTeamSelection();
      case 'combat':
        return _buildCombatScreen();
      case 'boss_turn':
        return _buildBossTurnScreen();
      case 'victory':
        return _buildVictoryScreen();
      case 'defeat':
        return _buildDefeatScreen();
      default:
        return _buildTeamSelection();
    }
  }

  Widget _buildTeamSelection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Sélectionnez votre équipe (1-4 personnages)',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: widget.gameState.characters.length,
              itemBuilder: (context, index) {
                final character = widget.gameState.characters[index];
                final isSelected = selectedTeam.contains(character);

                return Card(
                  elevation: isSelected ? 8 : 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? Colors.blue : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => _toggleCharacterSelection(character),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: _getRarityColor(character.rarity),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  character.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '❤️${character.currentHp} ⚔️${character.attack} 🛡️${character.defense}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (selectedTeam.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Équipe sélectionnée: ${selectedTeam.length} personnage${selectedTeam.length > 1 ? 's' : ''}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _startBattle,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Affronter le Boss !',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCombatScreen() {
    if (currentBoss == null)
      return const Center(child: CircularProgressIndicator());

    final totalActionPoints = selectedTeam.fold(
      0,
      (sum, char) => sum + char.currentActionPoints,
    );
    final hasActionsLeft = totalActionPoints > 0;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Phase indicator et points d'action restants
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hasActionsLeft ? Colors.blue[50] : Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color:
                        hasActionsLeft
                            ? Colors.blue[200]!
                            : Colors.orange[200]!,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          hasActionsLeft
                              ? Icons.flash_on
                              : Icons.hourglass_empty,
                          color: hasActionsLeft ? Colors.blue : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasActionsLeft ? 'TOUR DES HÉROS' : 'TOUR DU BOSS',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                hasActionsLeft
                                    ? Colors.blue[800]
                                    : Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                    if (hasActionsLeft)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$totalActionPoints PA restants',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Boss Display
              Card(
                color: Colors.red[100],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        currentBoss!.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.red[600],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('👹', style: TextStyle(fontSize: 48)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: currentBoss!.currentHp / currentBoss!.maxHp,
                        backgroundColor: Colors.red[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.red[600]!,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${currentBoss!.currentHp}/${currentBoss!.maxHp} HP',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Player Team
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: selectedTeam.length,
                  itemBuilder: (context, index) {
                    final character = selectedTeam[index];
                    return _buildCharacterBattleCard(character, index);
                  },
                ),
              ),

              // Bouton pour passer au tour du boss
              if (!hasActionsLeft)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _startBossTurn,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'TOUR DU BOSS',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // QTE Overlay
        if (qteActive) _buildQTEOverlay(),
      ],
    );
  }

  Widget _buildCharacterBattleCard(Character character, int index) {
    final hasActions = character.currentActionPoints > 0;

    return Card(
      color: hasActions ? Colors.white : Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            // Nom et PA
            Container(
              height: 32,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _getRarityColor(
                  character.rarity,
                ).withOpacity(hasActions ? 1.0 : 0.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  character.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Points d'action
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(character.maxActionPoints, (i) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color:
                        i < character.currentActionPoints
                            ? Colors.blue
                            : Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '⚡',
                      style: TextStyle(
                        fontSize: 8,
                        color:
                            i < character.currentActionPoints
                                ? Colors.white
                                : Colors.grey[600],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 4),

            // HP Bar
            LinearProgressIndicator(
              value: character.currentHp / character.maxHp,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            ),
            Text(
              '${character.currentHp}/${character.maxHp} HP',
              style: const TextStyle(fontSize: 9),
            ),
            const SizedBox(height: 8),

            // Actions
            Expanded(
              child: Column(
                children: [
                  _buildActionButton(
                    'Soigner (1⚡)',
                    Colors.green,
                    () => _performAction(index, 'heal'),
                    enabled: character.canPerformAction('heal'),
                  ),
                  _buildActionButton(
                    'Attaque (1⚡)',
                    Colors.blue,
                    () => _performAction(index, 'attack'),
                    enabled: character.canPerformAction('attack'),
                  ),
                  _buildActionButton(
                    'Forte (2⚡)',
                    Colors.red,
                    () => _performAction(index, 'strong_attack'),
                    enabled: character.canPerformAction('strong_attack'),
                  ),
                  _buildActionButton(
                    'Passer',
                    Colors.grey,
                    () => _performAction(index, 'pass'),
                    enabled: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBossTurnScreen() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Card(
            color: Colors.red[50],
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    '⚡ TOUR DU BOSS ⚡',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 120,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.red[600],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text('👹', style: TextStyle(fontSize: 60)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${currentBoss!.name} attaque !',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Réussissez le QTE pour éviter les dégâts !',
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startBossAttackQTE,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'PRÉPAREZ-VOUS !',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String text,
    Color color,
    VoidCallback onPressed, {
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: SizedBox(
        width: double.infinity,
        height: 20,
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: enabled ? color : Colors.grey[400],
            foregroundColor: Colors.white,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          child: Text(text, style: const TextStyle(fontSize: 9)),
        ),
      ),
    );
  }

  Widget _buildQTEOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  battlePhase == 'boss_turn' || currentAction == ''
                      ? 'DÉFENSE !'
                      : 'ATTAQUE !',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  battlePhase == 'boss_turn' || currentAction == ''
                      ? 'Esquivez l\'attaque du boss !'
                      : 'Frappez dans la zone verte !',
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        battlePhase == 'boss_turn' || currentAction == ''
                            ? Colors.red
                            : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AnimatedBuilder(
                  animation: _qteAnimation,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Cercle extérieur
                        Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey[600]!,
                              width: 6,
                            ),
                          ),
                        ),
                        // Zone de succès (arc vert)
                        CustomPaint(
                          size: const Size(200, 200),
                          painter: SuccessZonePainter(),
                        ),
                        // Zone de danger (reste du cercle en rouge)
                        CustomPaint(
                          size: const Size(200, 200),
                          painter: DangerZonePainter(),
                        ),
                        // Aiguille rotative
                        Transform.rotate(
                          angle: _qteAnimation.value * 2 * 3.14159,
                          child: Container(
                            width: 8,
                            height: 120,
                            margin: const EdgeInsets.only(bottom: 80),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Point central
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey[800]!,
                              width: 2,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _handleQTEPress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        battlePhase == 'boss_turn' || currentAction == ''
                            ? Colors.red
                            : Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    battlePhase == 'boss_turn' || currentAction == ''
                        ? 'ESQUIVER !'
                        : 'ATTAQUER !',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Indicateur de timing en temps réel
                AnimatedBuilder(
                  animation: _qteAnimation,
                  builder: (context, child) {
                    final timing = _qteAnimation.value;
                    final isInSuccessZone = timing >= 0.35 && timing <= 0.65;

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isInSuccessZone
                                ? Colors.green[100]
                                : Colors.red[100],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isInSuccessZone ? Colors.green : Colors.red,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        isInSuccessZone
                            ? '✓ ZONE DE SUCCÈS'
                            : '✗ ZONE DE DANGER',
                        style: TextStyle(
                          color:
                              isInSuccessZone
                                  ? Colors.green[800]
                                  : Colors.red[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVictoryScreen() {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              const Text(
                'VICTOIRE !',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Vous avez vaincu ${currentBoss?.name} !',
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Retour au menu'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefeatScreen() {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('💀', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 16),
              const Text(
                'DÉFAITE...',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Votre équipe a été vaincue.\nEntraînez-vous et revenez plus fort !',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Retour au menu'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleCharacterSelection(Character character) {
    setState(() {
      if (selectedTeam.contains(character)) {
        selectedTeam.remove(character);
      } else if (selectedTeam.length < 4) {
        selectedTeam.add(character);
      }
    });
  }

  void _handleQTEPress() {
    final timing = _qteAnimation.value;
    final success = timing >= 0.35 && timing <= 0.65;

    setState(() {
      qteResult = success;
      qteActive = false;
    });

    _qteController.stop();

    // Déterminer si c'est un QTE de défense ou d'attaque
    final isBossAttack = battlePhase == 'boss_turn' || currentAction.isEmpty;

    if (isBossAttack) {
      // QTE de défense contre l'attaque du boss
      _handleBossAttackResult(success);
    } else {
      // QTE d'attaque du joueur
      _handlePlayerAttackResult(success);
    }
  }

  void _handlePlayerAttackResult(bool success) {
    // Afficher le résultat avec feedback visuel
    _showQTEResult(success, isPlayerAttack: true);

    if (success) {
      // Infliger des dégâts au boss
      final character = selectedTeam[currentCharacterIndex];
      final baseDamage = character.attack;
      final damage =
          currentAction == 'strong_attack' ? baseDamage * 2 : baseDamage;

      setState(() {
        currentBoss!.currentHp = (currentBoss!.currentHp - damage).clamp(
          0,
          currentBoss!.maxHp,
        );
      });

      // Vérifier la victoire
      if (currentBoss!.currentHp <= 0) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          _handleVictory();
        });
      } else {
        // Vérifier s'il reste des actions après l'attaque
        Future.delayed(const Duration(milliseconds: 1500), () {
          _checkRemainingActions();
        });
      }
    } else {
      // Échec de l'attaque, vérifier les actions restantes
      Future.delayed(const Duration(milliseconds: 1500), () {
        _checkRemainingActions();
      });
    }

    // Reset des variables d'action
    currentAction = '';
    currentCharacterIndex = -1;
  }

  void _handleBossAttackResult(bool success) {
    if (success) {
      // Succès : Dégâts évités
      _showQTEResult(true, isPlayerAttack: false);
    } else {
      // Échec : Subir des dégâts
      _showQTEResult(false, isPlayerAttack: false);

      // Infliger des dégâts à l'équipe
      final bossDamage = currentBoss!.attack;
      setState(() {
        for (var character in selectedTeam) {
          if (character.currentHp > 0) {
            final actualDamage = (bossDamage - (character.defense / 2)).clamp(
              1,
              bossDamage,
            );
            character.currentHp = (character.currentHp - actualDamage.floor())
                .clamp(0, character.maxHp);
          }
        }
      });

      // Vérifier la défaite
      final allDefeated = selectedTeam.every((char) => char.currentHp <= 0);
      if (allDefeated) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          setState(() {
            battlePhase = 'defeat';
          });
        });
        return;
      }
    }

    // Fin du tour du boss, recommencer un nouveau tour pour les héros
    Future.delayed(const Duration(milliseconds: 1500), () {
      _startNewPlayerTurn();
    });
  }

  void _startNewPlayerTurn() {
    // Réinitialiser les points d'action de tous les personnages vivants
    for (var character in selectedTeam) {
      if (character.currentHp > 0) {
        character.resetActionPoints();
      }
    }

    setState(() {
      battlePhase = 'combat';
    });
  }

  void _showQTEResult(bool success, {required bool isPlayerAttack}) {
    String title;
    String message;

    if (isPlayerAttack) {
      title = success ? 'SUCCÈS !' : 'ÉCHEC !';
      message =
          success
              ? 'Attaque réussie ! Dégâts infligés !'
              : 'Attaque ratée ! Aucun dégât infligé.';
    } else {
      title = success ? 'ESQUIVÉ !' : 'TOUCHÉ !';
      message =
          success
              ? 'Vous avez évité l\'attaque du boss !'
              : 'Le boss vous inflige des dégâts !';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: success ? Colors.green[50] : Colors.red[50],
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  success ? Icons.check_circle : Icons.cancel,
                  size: 80,
                  color: success ? Colors.green : Colors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: success ? Colors.green[800] : Colors.red[800],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
    );

    // Fermer automatiquement après 1.5 seconde
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }
    });
  }

  Boss _generateBoss() {
    final multiplier = 1.5 + (widget.gameState.playerLevel * 0.1);
    return Boss(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Boss Niveau ${widget.gameState.playerLevel}',
      maxHp: (100 * multiplier).floor(),
      currentHp: (100 * multiplier).floor(),
      attack: (25 * multiplier).floor(),
      defense: (10 * multiplier).floor(),
      level: widget.gameState.playerLevel,
    );
  }

  void _startBattle() {
    final boss = _generateBoss();

    // Réinitialiser les points d'action de tous les personnages
    for (var character in selectedTeam) {
      character.resetActionPoints();
    }

    setState(() {
      currentBoss = boss;
      battlePhase = 'combat';
    });
  }

  void _performAction(int characterIndex, String action) {
    if (qteActive) return;

    final character = selectedTeam[characterIndex];

    if (!character.canPerformAction(action)) return;

    // Consommer les points d'action
    character.consumeActionPoints(action);

    if (action == 'heal') {
      setState(() {
        character.currentHp = (character.currentHp + 30).clamp(
          0,
          character.maxHp,
        );
      });

      // Vérifier s'il reste des actions
      _checkRemainingActions();
    } else if (action == 'attack' || action == 'strong_attack') {
      currentCharacterIndex = characterIndex;
      currentAction = action;
      _startQTE(characterIndex, action);
    } else if (action == 'pass') {
      // Passer son tour (consomme tous les PA restants du personnage)
      character.currentActionPoints = 0;
      setState(() {});
      _checkRemainingActions();
    }
  }

  void _checkRemainingActions() {
    final totalActionPoints = selectedTeam.fold(
      0,
      (sum, char) => sum + char.currentActionPoints,
    );

    if (totalActionPoints == 0) {
      // Plus d'actions disponibles, passer au tour du boss
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && battlePhase == 'combat') {
          setState(() {
            battlePhase = 'boss_turn';
          });
        }
      });
    }
  }

  void _startBossTurn() {
    // Le bouton pour démarrer l'attaque du boss
    _startBossAttackQTE();
  }

  void _startBossAttackQTE() {
    setState(() {
      qteActive = true;
      battlePhase = 'combat'; // Revenir à l'écran de combat pour l'overlay QTE
    });

    _qteController.reset();
    _qteController.forward();
  }

  void _startQTE(int characterIndex, String action) {
    currentCharacterIndex = characterIndex;
    currentAction = action;

    setState(() {
      qteActive = true;
    });

    _qteController.reset();
    _qteController.forward();
  }

  void _handleVictory() {
    setState(() {
      battlePhase = 'victory';
    });

    // Calculer l'expérience gagnée
    final expGained = 50 + (widget.gameState.playerLevel * 10);
    final newBossesDefeated = widget.gameState.bossesDefeated + 1;

    // Calculer le nouveau niveau et l'expérience
    var newLevel = widget.gameState.playerLevel;
    var newExp = widget.gameState.experience + expGained;
    var newExpToNext = widget.gameState.experienceToNext;

    // Vérifier montée de niveau
    bool leveledUp = false;
    if (newExp >= newExpToNext) {
      leveledUp = true;
      newLevel++;
      newExp = newExp - newExpToNext; // Report de l'expérience en trop
      newExpToNext = 100 + (newLevel * 25); // Formule progressive
    }

    // Vérifier montée de niveau de zone (tous les 10 boss)
    bool newZone = false;
    if (newBossesDefeated >= 10) {
      newZone = true;
      if (!leveledUp) {
        // Si pas déjà monté de niveau avec l'exp
        newLevel++;
        newExpToNext = 100 + (newLevel * 25);
      }
    }

    final newGameState = GameState(
      playerLevel: newLevel,
      experience: newZone ? 0 : newExp, // Reset exp si nouvelle zone
      experienceToNext: newExpToNext,
      bossesDefeated:
          newZone ? 0 : newBossesDefeated, // Reset compteur si nouvelle zone
      scannedBarcodes: widget.gameState.scannedBarcodes,
      characters: widget.gameState.characters,
    );

    widget.onGameStateUpdate(newGameState);

    // Afficher les notifications de progression
    _showProgressionNotifications(expGained, leveledUp, newZone, newLevel);
  }

  void _showProgressionNotifications(
    int expGained,
    bool leveledUp,
    bool newZone,
    int newLevel,
  ) {
    // Dialog de victoire avec progression
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Row(
              children: [
                const Text('🏆 '),
                const Text('VICTOIRE !', style: TextStyle(color: Colors.green)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Vous avez vaincu ${currentBoss?.name} !'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Expérience gagnée:'),
                          Text(
                            '+$expGained EXP',
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (leveledUp) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.yellow[100],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Text('⭐ '),
                              Text(
                                'NIVEAU $newLevel !',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (newZone) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.purple[100],
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Text('🚀 '),
                                  Text(
                                    'NOUVELLE ZONE !',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                ],
                              ),
                              const Text(
                                '10 nouveaux boss vous attendent !',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Fermer le dialog
                  if (leveledUp || newZone) {
                    _showLevelUpCelebration(newLevel, newZone);
                  } else {
                    Navigator.of(context).pop(); // Retour au menu principal
                  }
                },
                child: const Text('Continuer'),
              ),
            ],
          ),
    );
  }

  void _showLevelUpCelebration(int newLevel, bool newZone) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.yellow[50],
            title: const Center(
              child: Text(
                '🎉 FÉLICITATIONS ! 🎉',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.yellow[200]!, Colors.orange[200]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'NIVEAU $newLevel',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (newZone) ...[
                        const Text(
                          'Nouvelle zone débloquée !',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      const Text(
                        'Vos prochains personnages scannés\nseront plus puissants !',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '• Boss plus forts disponibles\n'
                  '• Meilleurs personnages à scanner\n'
                  '• Nouvelles récompenses',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Fermer celebration
                    Navigator.of(context).pop(); // Retour au menu principal
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text(
                    'SCANNER DE NOUVEAUX PERSONNAGES !',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Color _getRarityColor(Rarity rarity) {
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
}

// Custom Painters pour les zones du QTE
class SuccessZonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = Colors.green.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Arc de succès (30% du cercle, centré en haut)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -2.61799, // -150 degrés (début de la zone verte)
      1.0472, // 60 degrés (largeur de la zone verte)
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DangerZonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint =
        Paint()
          ..color = Colors.red.withOpacity(0.2)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Arc de danger (le reste du cercle)
    // Premier arc (de 0 à début zone verte)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708, // -90 degrés
      -1.047, // jusqu'au début de la zone verte
      false,
      paint,
    );

    // Deuxième arc (de fin zone verte à 360)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708 + 1.047, // fin de la zone verte
      5.236, // reste du cercle
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Shop Screen (Placeholder)
class ShopScreen extends StatelessWidget {
  final GameState gameState;

  const ShopScreen({super.key, required this.gameState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boutique & Boosts'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Boutique',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Fonctionnalité à venir !',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 16),
            Text(
              '• Boosts de rareté\n• Potions de soin\n• Améliorations d\'équipement',
              style: TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
