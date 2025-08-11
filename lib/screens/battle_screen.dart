import 'package:flutter/material.dart';
import '../models/game_state.dart';
import '../models/character.dart';
import '../models/boss.dart';
import '../services/boss_generator_service.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../utils/experience_calculator.dart';
import '../widgets/qte_painters.dart';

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
  String battlePhase = 'select';
  bool qteActive = false;
  bool qteResult = false;
  String currentAction = '';
  int currentCharacterIndex = -1;

  late AnimationController _qteController;
  late Animation<double> _qteAnimation;

  @override
  void initState() {
    super.initState();
    _qteController = AnimationController(
      duration: const Duration(
        milliseconds: GameConstants.qteAnimationDuration,
      ),
      vsync: this,
    );
    _qteAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _qteController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _qteController.dispose();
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
          Expanded(child: _buildCharacterSelectionGrid()),
          if (selectedTeam.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildTeamInfo(),
            const SizedBox(height: 16),
            _buildStartBattleButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildCharacterSelectionGrid() {
    return GridView.builder(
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
          elevation: isSelected ? 8 : GameConstants.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GameConstants.borderRadius),
            side: BorderSide(
              color: isSelected ? Colors.blue : Colors.transparent,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: () => _toggleCharacterSelection(character),
            borderRadius: BorderRadius.circular(GameConstants.borderRadius),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: GameColors.getRarityColor(character.rarity),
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
                    '❤️${character.currentHp} ⚔️${character.attack} 🛡️${character.defense} ⚡${character.maxActionPoints}',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTeamInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(GameConstants.borderRadius),
      ),
      child: Text(
        'Équipe sélectionnée: ${selectedTeam.length} personnage${selectedTeam.length > 1 ? 's' : ''}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStartBattleButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _startBattle,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GameConstants.borderRadius),
          ),
        ),
        child: const Text(
          'Affronter le Boss !',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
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
              _buildPhaseIndicator(hasActionsLeft, totalActionPoints),
              const SizedBox(height: 16),
              _buildBossDisplay(),
              const SizedBox(height: 16),
              Expanded(child: _buildTeamBattleGrid()),
              if (!hasActionsLeft) _buildBossTurnButton(),
            ],
          ),
        ),
        if (qteActive) _buildQTEOverlay(),
      ],
    );
  }

  Widget _buildPhaseIndicator(bool hasActionsLeft, int totalActionPoints) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasActionsLeft ? Colors.blue[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasActionsLeft ? Colors.blue[200]! : Colors.orange[200]!,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                hasActionsLeft ? Icons.flash_on : Icons.hourglass_empty,
                color: hasActionsLeft ? Colors.blue : Colors.orange,
              ),
              const SizedBox(width: 8),
              Text(
                hasActionsLeft ? 'TOUR DES HÉROS' : 'TOUR DU BOSS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: hasActionsLeft ? Colors.blue[800] : Colors.orange[800],
                ),
              ),
            ],
          ),
          if (hasActionsLeft)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(GameConstants.borderRadius),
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
    );
  }

  Widget _buildBossDisplay() {
    return Card(
      color: Colors.red[100],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              currentBoss!.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red[600],
                borderRadius: BorderRadius.circular(GameConstants.borderRadius),
              ),
              child: const Center(
                child: Text('👹', style: TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: currentBoss!.currentHp / currentBoss!.maxHp,
              backgroundColor: Colors.red[200],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.red[600]!),
            ),
            const SizedBox(height: 4),
            Text('${currentBoss!.currentHp}/${currentBoss!.maxHp} HP'),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamBattleGrid() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: selectedTeam.length,
      itemBuilder:
          (context, index) =>
              _buildCharacterBattleCard(selectedTeam[index], index),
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
            Container(
              height: 32,
              width: double.infinity,
              decoration: BoxDecoration(
                color: GameColors.getRarityColor(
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
            _buildActionPointsIndicator(character),
            const SizedBox(height: 4),
            _buildHPBar(character),
            const SizedBox(height: 8),
            Expanded(child: _buildActionButtons(character, index)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionPointsIndicator(Character character) {
    return Row(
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
    );
  }

  Widget _buildHPBar(Character character) {
    return Column(
      children: [
        LinearProgressIndicator(
          value: character.currentHp / character.maxHp,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
        ),
        Text(
          '${character.currentHp}/${character.maxHp} HP',
          style: const TextStyle(fontSize: 9),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Character character, int index) {
    return Column(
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

  Widget _buildBossTurnButton() {
    return SizedBox(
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
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                  battlePhase == 'boss_turn' || currentAction.isEmpty
                      ? 'DÉFENSE !'
                      : 'ATTAQUE !',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  battlePhase == 'boss_turn' || currentAction.isEmpty
                      ? 'Esquivez l\'attaque du boss !'
                      : 'Frappez dans la zone verte !',
                  style: TextStyle(
                    fontSize: 16,
                    color:
                        battlePhase == 'boss_turn' || currentAction.isEmpty
                            ? Colors.red
                            : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _buildQTECircle(),
                const SizedBox(height: 24),
                _buildQTEButton(),
                const SizedBox(height: 16),
                _buildQTEIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQTECircle() {
    return AnimatedBuilder(
      animation: _qteAnimation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[600]!, width: 6),
              ),
            ),
            CustomPaint(
              size: const Size(200, 200),
              painter: SuccessZonePainter(),
            ),
            CustomPaint(
              size: const Size(200, 200),
              painter: DangerZonePainter(),
            ),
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
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey[800]!, width: 2),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQTEButton() {
    return ElevatedButton(
      onPressed: _handleQTEPress,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            battlePhase == 'boss_turn' || currentAction.isEmpty
                ? Colors.red
                : Colors.green,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        battlePhase == 'boss_turn' || currentAction.isEmpty
            ? 'ESQUIVER !'
            : 'ATTAQUER !',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildQTEIndicator() {
    return AnimatedBuilder(
      animation: _qteAnimation,
      builder: (context, child) {
        final timing = _qteAnimation.value;
        final isInSuccessZone = GameValidators.isQTESuccessful(timing);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isInSuccessZone ? Colors.green[100] : Colors.red[100],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isInSuccessZone ? Colors.green : Colors.red,
              width: 2,
            ),
          ),
          child: Text(
            isInSuccessZone ? '✓ ZONE DE SUCCÈS' : '✗ ZONE DE DANGER',
            style: TextStyle(
              color: isInSuccessZone ? Colors.green[800] : Colors.red[800],
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        );
      },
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

  // Battle Logic Methods
  void _toggleCharacterSelection(Character character) {
    setState(() {
      if (selectedTeam.contains(character)) {
        selectedTeam.remove(character);
      } else if (selectedTeam.length < GameConstants.maxTeamSize) {
        selectedTeam.add(character);
      }
    });
  }

  void _startBattle() {
    final boss = BossGeneratorService.generateBoss(
      widget.gameState.playerLevel,
    );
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

    character.consumeActionPoints(action);

    if (action == 'heal') {
      setState(() {
        character.currentHp = (character.currentHp + GameConstants.healAmount)
            .clamp(0, character.maxHp);
      });
      _checkRemainingActions();
    } else if (action == 'attack' || action == 'strong_attack') {
      currentCharacterIndex = characterIndex;
      currentAction = action;
      _startQTE();
    } else if (action == 'pass') {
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
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && battlePhase == 'combat') {
          setState(() => battlePhase = 'boss_turn');
        }
      });
    }
  }

  void _startBossTurn() => _startBossAttackQTE();

  void _startBossAttackQTE() {
    setState(() {
      qteActive = true;
      battlePhase = 'combat';
      currentAction = '';
    });
    _qteController.reset();
    _qteController.forward();
  }

  void _startQTE() {
    setState(() => qteActive = true);
    _qteController.reset();
    _qteController.forward();
  }

  void _handleQTEPress() {
    final success = GameValidators.isQTESuccessful(_qteAnimation.value);
    setState(() {
      qteResult = success;
      qteActive = false;
    });
    _qteController.stop();

    final isBossAttack = battlePhase == 'boss_turn' || currentAction.isEmpty;
    if (isBossAttack) {
      _handleBossAttackResult(success);
    } else {
      _handlePlayerAttackResult(success);
    }
  }

  void _handlePlayerAttackResult(bool success) {
    _showQTEResult(success, isPlayerAttack: true);

    if (success) {
      final character = selectedTeam[currentCharacterIndex];
      final damage =
          currentAction == 'strong_attack'
              ? character.attack * 2
              : character.attack;
      setState(() {
        currentBoss!.currentHp = (currentBoss!.currentHp - damage).clamp(
          0,
          currentBoss!.maxHp,
        );
      });

      if (currentBoss!.currentHp <= 0) {
        Future.delayed(
          const Duration(milliseconds: 1500),
          () => _handleVictory(),
        );
      } else {
        Future.delayed(
          const Duration(milliseconds: 1500),
          () => _checkRemainingActions(),
        );
      }
    } else {
      Future.delayed(
        const Duration(milliseconds: 1500),
        () => _checkRemainingActions(),
      );
    }

    currentAction = '';
    currentCharacterIndex = -1;
  }

  void _handleBossAttackResult(bool success) {
    _showQTEResult(success, isPlayerAttack: false);

    if (!success) {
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

      final allDefeated = selectedTeam.every((char) => char.currentHp <= 0);
      if (allDefeated) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          setState(() => battlePhase = 'defeat');
        });
        return;
      }
    }

    Future.delayed(
      const Duration(milliseconds: 1500),
      () => _startNewPlayerTurn(),
    );
  }

  void _startNewPlayerTurn() {
    for (var character in selectedTeam) {
      if (character.currentHp > 0) {
        character.resetActionPoints();
      }
    }
    setState(() => battlePhase = 'combat');
  }

  void _handleVictory() {
    setState(() => battlePhase = 'victory');

    final expGained = ExperienceCalculator.calculateExperienceGained(
      widget.gameState.playerLevel,
    );
    final newBossesDefeated = widget.gameState.bossesDefeated + 1;

    final levelUpResult = ExperienceCalculator.processLevelUp(
      widget.gameState.playerLevel,
      widget.gameState.experience,
      widget.gameState.experienceToNext,
      expGained,
    );

    bool newZone = false;
    var finalLevel = levelUpResult['level'];
    var finalExp = levelUpResult['experience'];
    var finalExpToNext = levelUpResult['experienceToNext'];
    var finalBossesDefeated = newBossesDefeated;

    if (newBossesDefeated >= GameConstants.bossesPerLevel) {
      newZone = true;
      if (!levelUpResult['leveledUp']) {
        finalLevel++;
        finalExpToNext = ExperienceCalculator.calculateExperienceRequired(
          finalLevel,
        );
      }
      finalExp = 0;
      finalBossesDefeated = 0;
    }

    final newGameState = GameState(
      playerLevel: finalLevel,
      experience: finalExp,
      experienceToNext: finalExpToNext,
      bossesDefeated: finalBossesDefeated,
      scannedBarcodes: widget.gameState.scannedBarcodes,
      characters: widget.gameState.characters,
    );

    widget.onGameStateUpdate(newGameState);
    _showProgressionNotifications(
      expGained,
      levelUpResult['leveledUp'],
      newZone,
      finalLevel,
    );
  }

  void _showQTEResult(bool success, {required bool isPlayerAttack}) {
    String title =
        success
            ? (isPlayerAttack ? 'SUCCÈS !' : 'ESQUIVÉ !')
            : (isPlayerAttack ? 'ÉCHEC !' : 'TOUCHÉ !');
    String message =
        success
            ? (isPlayerAttack
                ? 'Attaque réussie ! Dégâts infligés !'
                : 'Vous avez évité l\'attaque du boss !')
            : (isPlayerAttack
                ? 'Attaque ratée ! Aucun dégât infligé.'
                : 'Le boss vous inflige des dégâts !');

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

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (Navigator.canPop(context)) Navigator.of(context).pop();
    });
  }

  void _showProgressionNotifications(
    int expGained,
    bool leveledUp,
    bool newZone,
    int newLevel,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: const Row(
              children: [
                Text('🏆 '),
                Text('VICTOIRE !', style: TextStyle(color: Colors.green)),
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
                          child: const Column(
                            children: [
                              Row(
                                children: [
                                  Text('🚀 '),
                                  Text(
                                    'NOUVELLE ZONE !',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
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
                  Navigator.of(context).pop();
                  if (leveledUp || newZone) {
                    _showLevelUpCelebration(newLevel, newZone);
                  } else {
                    Navigator.of(context).pop();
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
                    borderRadius: BorderRadius.circular(
                      GameConstants.borderRadius,
                    ),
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
                  '• Boss plus forts disponibles\n• Meilleurs personnages à scanner\n• Nouvelles récompenses',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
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
}
