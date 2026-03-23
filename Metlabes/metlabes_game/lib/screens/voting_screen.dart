import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/game_models.dart';
import '../providers/game_provider.dart';

class VotingScreen extends StatefulWidget {
  const VotingScreen({super.key});

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen>
    with TickerProviderStateMixin {
  String? _selectedPlayerId;
  Timer? _timer;
  int _timeRemaining = 30; // 30 seconds to vote
  late AnimationController _pulseController;
  int _currentVoterIndex = 0;
  Map<String, String> _votes = {}; // voterId -> votedPlayerId

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
        });

        // Vibrate at last 5 seconds
        if (_timeRemaining <= 5) {
          HapticFeedback.lightImpact();
        }
      } else {
        timer.cancel();
        _autoSubmitVote();
      }
    });
  }

  void _autoSubmitVote() {
    final gameNotifier = context.read<GameNotifier>();
    final activePlayers = gameNotifier.currentPlayers
        .where((p) => !p.isEliminated)
        .toList();
    
    if (_currentVoterIndex < activePlayers.length) {
      final currentVoter = activePlayers[_currentVoterIndex];
      
      if (_selectedPlayerId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Temps écoulé ! Vote aléatoire effectué pour ${currentVoter.name}.'),
            backgroundColor: Colors.orange,
          ),
        );
        // Random vote if no selection (excluding self)
        final votableActivePlayers = activePlayers
            .where((p) => p.id != currentVoter.id)
            .toList();
        if (votableActivePlayers.isNotEmpty) {
          _selectedPlayerId = votableActivePlayers.first.id;
        }
      }
      _submitVote();
    }
  }

  void _submitVote() {
    if (_selectedPlayerId == null) return;

    HapticFeedback.mediumImpact();
    final gameNotifier = context.read<GameNotifier>();
    final activePlayers = gameNotifier.currentPlayers
        .where((p) => !p.isEliminated)
        .toList();

    if (_currentVoterIndex < activePlayers.length) {
      final currentVoter = activePlayers[_currentVoterIndex];
      
      // Enregistrer le vote
      _votes[currentVoter.id] = _selectedPlayerId!;

      // Passer au joueur suivant
      if (_currentVoterIndex < activePlayers.length - 1) {
        setState(() {
          _currentVoterIndex++;
          _selectedPlayerId = null;
          _timeRemaining = 30; // Reset timer
        });
        _timer?.cancel();
        _startTimer();
      } else {
        // Tous les joueurs ont voté - calculer le résultat
        _processAllVotes(gameNotifier, activePlayers);
      }
    }
  }

  void _processAllVotes(GameNotifier gameNotifier, List<Player> activePlayers) {
    // Compter les votes
    Map<String, int> voteCount = {};
    _votes.forEach((voterId, votedPlayerId) {
      voteCount[votedPlayerId] = (voteCount[votedPlayerId] ?? 0) + 1;
    });

    // Trouver le joueur le plus voté
    String? mostVotedPlayerId;
    int maxVotes = 0;
    voteCount.forEach((playerId, count) {
      if (count > maxVotes) {
        maxVotes = count;
        mostVotedPlayerId = playerId;
      }
    });

    if (mostVotedPlayerId != null) {
      // Soumettre le vote final (éliminer le joueur le plus voté)
      gameNotifier.submitVote(activePlayers.first.id, mostVotedPlayerId!);
    }

    // Navigate to results
    Navigator.pushReplacementNamed(context, '/results');
  }

  Color _getTimerColor() {
    if (_timeRemaining > 15) return Color(0xFF4CAF50);
    if (_timeRemaining > 5) return Color(0xFFFF9800);
    return Color(0xFFFF6B35);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameNotifier>(
      builder: (context, gameNotifier, child) {
        final game = gameNotifier.currentGame;
        if (game == null) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final activePlayers =
            game.players.where((p) => !p.isEliminated).toList();

        if (_currentVoterIndex >= activePlayers.length) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final currentVoter = activePlayers[_currentVoterIndex];
        // Ne pas permettre de voter pour soi-même
        final votablePlayers = activePlayers
            .where((p) => p.id != currentVoter.id)
            .toList();

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A1A),
                  const Color(0xFF2D2D2D),
                  const Color(0xFF6B4226),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Timer
                        ScaleTransition(
                          scale: Tween<double>(begin: 0.95, end: 1.05).animate(
                            CurvedAnimation(
                              parent: _pulseController,
                              curve: Curves.easeInOut,
                            ),
                          ),
                          child: Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _getTimerColor(),
                                  _getTimerColor().withOpacity(0.7),
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _getTimerColor().withOpacity(0.5),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.timer,
                                  color: Colors.white,
                                  size: 40,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  '$_timeRemaining',
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  'secondes',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 24),

                        // Instructions
                        Text(
                          '${currentVoter.name}, qui est le Metlabes?',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Votez pour éliminer le suspect (${_currentVoterIndex + 1}/${activePlayers.length})',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Players list
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: votablePlayers.length,
                      itemBuilder: (context, index) {
                        final player = votablePlayers[index];
                        final isSelected = _selectedPlayerId == player.id;

                        return _PlayerVoteCard(
                          player: player,
                          isSelected: isSelected,
                          onTap: () {
                            setState(() {
                              _selectedPlayerId = player.id;
                            });
                            HapticFeedback.selectionClick();
                          },
                        );
                      },
                    ),
                  ),

                  // Submit button
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _selectedPlayerId != null ? _submitVote : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFFF6B35),
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                        ),
                        child: Text(
                          'Confirmer le vote',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlayerVoteCard extends StatefulWidget {
  final Player player;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlayerVoteCard({
    required this.player,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_PlayerVoteCard> createState() => _PlayerVoteCardState();
}

class _PlayerVoteCardState extends State<_PlayerVoteCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: () {
          _scaleController.forward().then((_) {
            _scaleController.reverse();
            widget.onTap();
          });
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isSelected
                  ? [Color(0xFFFF6B35), Color(0xFFFF8C42)]
                  : [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? Color(0xFFFF6B35)
                  : Colors.white.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: Color(0xFFFF6B35).withOpacity(0.5),
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 30,
                backgroundColor: widget.isSelected
                    ? Colors.white
                    : Color(0xFF8B4513),
                child: Text(
                  widget.player.name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.isSelected
                        ? Color(0xFFFF6B35)
                        : Colors.white,
                  ),
                ),
              ),

              SizedBox(width: 16),

              // Player info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.player.name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Suspect',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              // Selection indicator
              if (widget.isSelected)
                Icon(
                  Icons.check_circle,
                  color: Colors.white,
                  size: 32,
                )
              else
                Icon(
                  Icons.circle_outlined,
                  color: Colors.white.withOpacity(0.5),
                  size: 32,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
