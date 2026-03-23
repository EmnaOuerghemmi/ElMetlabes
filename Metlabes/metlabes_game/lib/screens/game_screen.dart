import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/game_models.dart';
import '../providers/game_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/question_organizer.dart';

IconData _getIconData(String iconName) {
  switch (iconName) {
    case 'pets':
      return Icons.pets;
    case 'restaurant':
      return Icons.restaurant;
    case 'public':
      return Icons.public;
    case 'sports_soccer':
      return Icons.sports_soccer;
    case 'work':
      return Icons.work;
    case 'computer':
      return Icons.computer;
    default:
      return Icons.category;
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final Map<int, bool> _revealedCards = {};
  List<int> _shuffledIndices = [];
  late AnimationController _wordRevealController;
  int _currentSequentialIndex = 0;
  bool _isCurrentWordRevealed = false;
  late AnimationController _cardSlideController;
  late Animation<Offset> _cardSlideAnimation;
  late Animation<double> _cardFadeAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _fadeController.forward();

    _wordRevealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _cardSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardSlideController,
      curve: Curves.easeOutCubic,
    ));
    _cardFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _cardSlideController,
      curve: Curves.easeOut,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameNotifier = context.read<GameNotifier>();
      final playerNotifier = context.read<PlayerNotifier>();

      if (gameNotifier.currentGame == null) {
        if (playerNotifier.players.isNotEmpty &&
            gameNotifier.selectedCategory != null) {
          gameNotifier.startGame(
            players: playerNotifier.players,
            category: gameNotifier.selectedCategory!,
          );
        } else {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      }

      _shufflePlayerCards(playerNotifier.players.length);
      _cardSlideController.forward();
    });
  }

  void _shufflePlayerCards(int playerCount) {
    setState(() {
      _shuffledIndices = List.generate(playerCount, (index) => index);
      _shuffledIndices.shuffle();
      _currentSequentialIndex = 0;
      _isCurrentWordRevealed = false;
    });
  }

  void _revealCurrentWord() {
    if (_shuffledIndices.isEmpty) return;
    final playerIndex = _shuffledIndices[_currentSequentialIndex];

    setState(() {
      _isCurrentWordRevealed = true;
      _revealedCards[playerIndex] = true;
    });
    HapticFeedback.lightImpact();
    _wordRevealController.forward(from: 0);
  }

  void _goToNextPlayer() {
    if (_currentSequentialIndex >= _shuffledIndices.length - 1) return;

    HapticFeedback.mediumImpact();
    _cardSlideController.reverse().then((_) {
      setState(() {
        _currentSequentialIndex++;
        _isCurrentWordRevealed = false;
      });
      _cardSlideController.forward();
    });
  }

  bool _allPlayersHaveSeenWords() {
    if (_shuffledIndices.isEmpty) return false;
    return _currentSequentialIndex >= _shuffledIndices.length - 1 && _isCurrentWordRevealed;
  }

  @override
  void dispose() {
    _wordRevealController.dispose();
    _cardSlideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _goToVoting() {
    HapticFeedback.mediumImpact();
    final gameNotifier = context.read<GameNotifier>();
    gameNotifier.updateGameState(GameState.voting);
    Navigator.pushNamed(context, '/vote');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameNotifier>(
      builder: (context, gameNotifier, child) {
        final game = gameNotifier.currentGame;

        if (game == null) {
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: const [
                    Color(0xFF1A1A1A),
                    Color(0xFF1A1A1A),
                    Color(0xFF6B4226),
                  ],
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF6B35),
                ),
              ),
            ),
          );
        }

        if (game.gameState == GameState.showingWords &&
            (_shuffledIndices.isEmpty || _shuffledIndices.length != game.players.length)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _shufflePlayerCards(game.players.length);
            setState(() {
              _revealedCards.clear();
              _currentSequentialIndex = 0;
              _isCurrentWordRevealed = false;
            });
            _cardSlideController.forward(from: 0);
          });
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: const [
                  Color(0xFF1A1A1A),
                  Color(0xFF1A1A1A),
                  Color(0xFF6B4226),
                ],
              ),
            ),
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    _buildHeader(game),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Column(
                          children: [
                            if (game.gameState == GameState.showingWords)
                              _buildSequentialCardView(game.players),
                            if (game.gameState == GameState.questioning)
                              _buildQuestioningSection(game, gameNotifier),
                            _buildPlayersSection(game.players),
                            const SizedBox(height: 16),
                            _buildActionButtons(gameNotifier, game),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(Game game) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFF6B35).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35).withOpacity(0.2),
                  const Color(0xFFFF6B35).withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: const Color(0xFFFF6B35).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF2D2D2D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: const Color(0xFFFF6B35).withOpacity(0.3),
                      ),
                    ),
                    title: const Text(
                      'Quitter la partie ?',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: const Text(
                      'Voulez-vous vraiment quitter cette partie ?',
                      style: TextStyle(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Non',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        child: const Text(
                          'Oui',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                );
              },
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),

          // Game info
          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Manche ${game.currentRound}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    _getIconData(game.category.icon),
                    color: Colors.white.withOpacity(0.7),
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    game.category.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Logo mini
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35).withOpacity(0.2),
                  const Color(0xFFFF6B35).withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFF6B35).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: const Center(
              child: Text(
                'M',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF6B35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSequentialCardView(List<Player> players) {
    if (_shuffledIndices.isEmpty || _currentSequentialIndex >= _shuffledIndices.length) {
      return const SizedBox.shrink();
    }

    final currentPlayerIndex = _shuffledIndices[_currentSequentialIndex];
    final currentPlayer = players[currentPlayerIndex];
    final isLastPlayer = _currentSequentialIndex >= _shuffledIndices.length - 1;
    final allPlayersHaveSeen = _allPlayersHaveSeenWords();

    return Column(
      children: [
        _buildProgressIndicator(players.length),
        const SizedBox(height: 16),
        _buildInstructionBanner(),
        const SizedBox(height: 24),
        SlideTransition(
          position: _cardSlideAnimation,
          child: FadeTransition(
            opacity: _cardFadeAnimation,
            child: _buildCentralPlayerCard(currentPlayer, currentPlayerIndex),
          ),
        ),
        const SizedBox(height: 24),
        if (!allPlayersHaveSeen)
          _buildSequentialActionButton(isLastPlayer, allPlayersHaveSeen),
        if (allPlayersHaveSeen) _buildCompletionMessage(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildProgressIndicator(int totalPlayers) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(totalPlayers, (index) {
              final isCompleted = index < _currentSequentialIndex ||
                  (index == _currentSequentialIndex && _isCurrentWordRevealed);
              final isCurrent = index == _currentSequentialIndex;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isCurrent ? 28 : 10,
                height: 8,
                decoration: BoxDecoration(
                  gradient: isCompleted || isCurrent
                      ? LinearGradient(
                          colors: isCompleted
                              ? [const Color(0xFF4CAF50), const Color(0xFF66BB6A)]
                              : [const Color(0xFFFF6B35), const Color(0xFFFF8C42)],
                        )
                      : null,
                  color: !isCompleted && !isCurrent
                      ? Colors.white.withOpacity(0.2)
                      : null,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'Joueur ${_currentSequentialIndex + 1} / $totalPlayers',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2196F3).withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF2196F3).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3).withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isCurrentWordRevealed ? Icons.visibility : Icons.phone_android,
              color: const Color(0xFF2196F3),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isCurrentWordRevealed
                  ? 'Mémorisez votre mot, puis passez le téléphone'
                  : 'Passez le téléphone au joueur suivant',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 11,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCentralPlayerCard(Player player, int playerIndex) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 320),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isCurrentWordRevealed
              ? (player.isMetlabes
                  ? [const Color(0xFFFF6B35), const Color(0xFFFF8C42)]
                  : [const Color(0xFF2196F3), const Color(0xFF42A5F5)])
              : [Colors.white.withOpacity(0.08), Colors.white.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: _isCurrentWordRevealed
              ? (player.isMetlabes ? const Color(0xFFFF6B35) : const Color(0xFF2196F3))
              : Colors.white.withOpacity(0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _isCurrentWordRevealed
                ? (player.isMetlabes ? const Color(0xFFFF6B35) : const Color(0xFF2196F3))
                    .withOpacity(0.3)
                : Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFFFF6B35), const Color(0xFFFF8C42)],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
              ),
              child: Center(
                child: Icon(
                  player.avatar?.icon ?? Icons.person,
                  size: 35,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              player.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Word
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: _isCurrentWordRevealed
                  ? _buildRevealedWord(player)
                  : _buildHiddenWord(),
            ),
            const SizedBox(height: 20),
            // Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _isCurrentWordRevealed
                    ? const Color(0xFF4CAF50).withOpacity(0.2)
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isCurrentWordRevealed ? Icons.check_circle : Icons.lock_outline,
                    color: _isCurrentWordRevealed ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.5),
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isCurrentWordRevealed ? 'Mot révélé' : 'Mot secret',
                    style: TextStyle(
                      color: _isCurrentWordRevealed ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.5),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHiddenWord() {
    return Column(
      key: const ValueKey('hidden'),
      children: [
        Icon(
          Icons.visibility_off_rounded,
          color: Colors.white.withOpacity(0.3),
          size: 48,
        ),
        const SizedBox(height: 12),
        Text(
          '• • • • •',
          style: TextStyle(
            fontSize: 24,
            letterSpacing: 6,
            color: Colors.white.withOpacity(0.3),
          ),
        ),
      ],
    );
  }

  Widget _buildRevealedWord(Player player) {
    return Column(
      key: const ValueKey('revealed'),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            player.word ?? '???',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        if (player.isMetlabes) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35).withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '🎭 Metlabes',
              style: TextStyle(
                color: Color(0xFFFF6B35),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSequentialActionButton(bool isLastPlayer, bool allPlayersHaveSeen) {
    if (allPlayersHaveSeen) return const SizedBox.shrink();

    final buttonText = _isCurrentWordRevealed
        ? (isLastPlayer ? 'Terminer' : 'Suivant')
        : 'Révéler';

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isCurrentWordRevealed ? _goToNextPlayer : _revealCurrentWord,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isCurrentWordRevealed
              ? const Color(0xFF4CAF50)
              : const Color(0xFFFF6B35),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: Text(
          buttonText,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF4CAF50).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4CAF50).withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.celebration, color: Color(0xFF4CAF50), size: 24),
          const SizedBox(width: 12),
          const Text(
            'Tous les mots sont révélés !',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestioningSection(Game game, GameNotifier gameNotifier) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFF6B35).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: QuestionOrganizer(
        players: game.players,
        currentRound: game.currentRound,
        onQuestionSubmitted: (question) {
          gameNotifier.addQuestion(question);
        },
        onRoundComplete: () {
          _goToVoting();
        },
      ),
    );
  }

  Widget _buildPlayersSection(List<Player> players) {
    final activePlayers = players.where((p) => !p.isEliminated).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Joueurs (${activePlayers.length}/${players.length})',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: activePlayers.map((player) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: player.hasVoted
                      ? const Color(0xFF4CAF50).withOpacity(0.2)
                      : Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: player.hasVoted
                        ? const Color(0xFF4CAF50)
                        : Colors.white.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      player.avatar?.icon ?? Icons.person,
                      size: 14,
                      color: player.hasVoted ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.6),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      player.name,
                      style: TextStyle(
                        color: player.hasVoted ? const Color(0xFF4CAF50) : Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(GameNotifier gameNotifier, Game game) {
    final allPlayersHaveSeen = _allPlayersHaveSeenWords();

    if (game.gameState == GameState.showingWords && allPlayersHaveSeen) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            gameNotifier.updateGameState(GameState.questioning);
            gameNotifier.generateQuestionsForRound();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B35),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: const Text(
            'COMMENCER LES QUESTIONS',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      );
    }

    if (game.gameState == GameState.questioning) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _goToVoting,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF6B35),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: const Text(
            'PASSER AU VOTE',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}