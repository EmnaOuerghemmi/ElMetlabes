import 'package:flutter/material.dart';
import '../core/game_models.dart';

class QuestionOrganizer extends StatefulWidget {
  final List<Player> players;
  final int currentRound;
  final Function(Question) onQuestionSubmitted;
  final VoidCallback? onRoundComplete;

  const QuestionOrganizer({
    super.key,
    required this.players,
    required this.currentRound,
    required this.onQuestionSubmitted,
    this.onRoundComplete,
  });

  @override
  State<QuestionOrganizer> createState() => _QuestionOrganizerState();
}

class _QuestionOrganizerState extends State<QuestionOrganizer> {
  late List<QuestionTurn> _questionOrder;
  int _currentTurnIndex = 0;
  bool _showAdditionalQuestionPrompt = false;

  @override
  void initState() {
    super.initState();
    _questionOrder = generateQuestionOrder(widget.players);
  }

  /// Génère l'ordre des questions pour le tour
  /// Chaque joueur pose 1 question et répond à 1 question
  List<QuestionTurn> generateQuestionOrder(List<Player> players) {
    final activePlayers = players.where((p) => !p.isEliminated).toList();
    final List<QuestionTurn> turns = [];

    for (int i = 0; i < activePlayers.length; i++) {
      final asker = activePlayers[i];
      final target = activePlayers[(i + 1) % activePlayers.length];
      
      turns.add(QuestionTurn(
        asker: asker,
        target: target,
        turnNumber: i + 1,
      ));
    }

    return turns;
  }

  void nextTurn() {
    final currentTurn = _questionOrder[_currentTurnIndex];
    
    // Créer une question vide (juste pour tracker l'ordre)
    final question = Question(
      askerId: currentTurn.asker.id,
      targetId: currentTurn.target.id,
      question: '',
      answer: '',
    );

    // Notifier le parent
    widget.onQuestionSubmitted(question);

    // Passer au tour suivant
    if (_currentTurnIndex < _questionOrder.length - 1) {
      setState(() {
        _currentTurnIndex++;
      });
    } else {
      // Tour terminé - demander si quelqu'un veut poser une autre question
      setState(() {
        _showAdditionalQuestionPrompt = true;
      });
    }
  }

  void _addAdditionalQuestion() {
    setState(() {
      _showAdditionalQuestionPrompt = false;
    });
  }

  void _proceedToVoting() {
    widget.onRoundComplete?.call();
  }

  void restartTurn() {
    setState(() {
      _currentTurnIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_questionOrder.isEmpty) {
      return Center(
        child: Text('Pas assez de joueurs actifs pour continuer'),
      );
    }

    // Afficher le prompt pour question supplémentaire après le dernier tour
    if (_showAdditionalQuestionPrompt) {
      return Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.help_outline,
              size: 60,
              color: Color(0xFFFF6B35),
            ),
            SizedBox(height: 20),
            Text(
              'Tour de questions terminé',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              'Quelqu\'un souhaite-t-il poser une question supplémentaire ?',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _proceedToVoting,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Color(0xFFFF6B35), width: 2),
                    ),
                    child: Text(
                      'Non, passer au vote',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFFF6B35),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addAdditionalQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFFF6B35),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Oui, poser une question',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final currentTurn = _questionOrder[_currentTurnIndex];
    final isLastTurn = _currentTurnIndex == _questionOrder.length - 1;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Tour ${widget.currentRound}: Question ${_currentTurnIndex + 1}/${_questionOrder.length}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Spacer(),
              if (_currentTurnIndex > 0)
                IconButton(
                  icon: Icon(Icons.restart_alt),
                  onPressed: restartTurn,
                  tooltip: 'Recommencer le tour',
                ),
            ],
          ),
          SizedBox(height: 20),

          // Current turn indicator
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF6B35).withOpacity(0.1), Color(0xFFFF8C42).withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Color(0xFFFF6B35),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.record_voice_over,
                  size: 48,
                  color: Color(0xFFFF6B35),
                ),
                SizedBox(height: 16),
                Text(
                  'C\'est le tour de :',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PlayerChip(
                      name: currentTurn.asker.name,
                      label: 'Poseur',
                      color: Color(0xFF2196F3),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Icon(Icons.arrow_forward, size: 24, color: Color(0xFFFF6B35)),
                    ),
                    _PlayerChip(
                      name: currentTurn.target.name,
                      label: 'Répondeur',
                      color: Color(0xFF4CAF50),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Text(
                  '${currentTurn.asker.name} pose une question à ${currentTurn.target.name}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Instruction text
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Les joueurs discutent librement. Appuyez sur "Suivant" quand ce tour est terminé.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue[900],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              if (_currentTurnIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _currentTurnIndex--;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Color(0xFFFF6B35)),
                    ),
                    child: Text('Précédent'),
                  ),
                ),
              if (_currentTurnIndex > 0) SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: nextTurn,
                  icon: Icon(isLastTurn ? Icons.check : Icons.arrow_forward),
                  label: Text(
                    isLastTurn ? 'Terminer le tour' : 'Question suivante',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Progress indicator
          SizedBox(height: 16),
          Row(
            children: List.generate(
              _questionOrder.length,
              (index) => Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: index <= _currentTurnIndex
                        ? Color(0xFFFF6B35)
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerChip extends StatelessWidget {
  final String name;
  final String label;
  final Color color;

  const _PlayerChip({
    required this.name,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            name,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class QuestionTurn {
  final Player asker;
  final Player target;
  final int turnNumber;

  QuestionTurn({
    required this.asker,
    required this.target,
    required this.turnNumber,
  });
}
