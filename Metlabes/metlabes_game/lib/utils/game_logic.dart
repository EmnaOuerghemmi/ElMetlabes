import 'dart:math';
import '../core/game_models.dart';
import '../data/custom_words.dart';

class GameLogic {
  static final Random _random = Random();

  // Liste de mots innovants pour le Metlabes
  static final List<String> _innovativeWords = [
    'blockchain',
    'métavers',
    'cryptomonnaie',
    'intelligence artificielle',
    'réalité augmentée',
    'hologramme',
    'nanotechnologie',
    'biotechnologie',
    'quantique',
    'cybersécurité',
    'drone',
    'robot humanoïde',
    'voiture autonome',
    'énergie solaire',
    'panneau photovoltaïque',
    'impression 3D',
    'réalité virtuelle',
    'assistant vocal',
    'maison connectée',
    'télétravail',
    'télémédecine',
    'économie circulaire',
    'développement durable',
    'agriculture urbaine',
    'hydroponie',
    'biocarburant',
    'véhicule électrique',
    'station spatiale',
    'satellite',
    'exoplanète',
  ];

  /// Détermine le nombre de Metlabes selon le nombre de joueurs
  /// 3-7 joueurs = 1 Metlabes
  /// 8-12 joueurs = 2 Metlabes
  static int getMetlabesCount(int playerCount) {
    if (playerCount >= 3 && playerCount <= 7) {
      return 1;
    } else if (playerCount >= 8 && playerCount <= 12) {
      return 2;
    }
    return 1; // Par défaut
  }

  /// 1. Sélectionne aléatoirement les Metlabes parmi les joueurs
  /// Retourne une liste de joueurs mis à jour avec les Metlabes marqués
  static List<Player> selectMetlabes(List<Player> players) {
    if (players.isEmpty) {
      throw Exception('Cannot select Metlabes from an empty player list');
    }

    final metlabesCount = getMetlabesCount(players.length);
    final selectedIndices = <int>{};
    
    // Sélectionner aléatoirement les indices des Metlabes
    while (selectedIndices.length < metlabesCount) {
      final randomIndex = _random.nextInt(players.length);
      selectedIndices.add(randomIndex);
    }

    // Marquer les joueurs sélectionnés comme Metlabes
    return players.asMap().entries.map((entry) {
      final index = entry.key;
      final player = entry.value;
      return player.copyWith(isMetlabes: selectedIndices.contains(index));
    }).toList();
  }

  /// 2. Distribue les mots aux joueurs
  /// Tous les joueurs normaux reçoivent LE MÊME mot
  /// Le(s) Metlabes reçoivent un mot différent
  static List<Player> distributeWords(
    List<Player> players,
    String categoryId,
    Language language, {
    bool useCustomWords = false,
    Category? category,
  }) {
    if (players.isEmpty) {
      throw Exception('Cannot distribute words to an empty player list');
    }

    // Récupérer les mots disponibles
    List<String> availableWords = [];

    if (useCustomWords) {
      availableWords = CustomWords.words;
      if (availableWords.isEmpty) {
        throw Exception('No custom words available');
      }
    } else if (category != null) {
      // Extraire les mots de tous les word packs de la catégorie correspondant à la langue
      for (var wordPack in category.wordPacks) {
        if (wordPack.language == language) {
          availableWords.addAll(wordPack.words);
        }
      }
      if (availableWords.isEmpty) {
        throw Exception('No words available for this category and language');
      }
    } else {
      throw Exception('Either useCustomWords must be true or category must be provided');
    }

    if (availableWords.length < 2) {
      throw Exception('Need at least 2 words for distribution');
    }

    // Mélanger les mots et sélectionner 2 mots
    final shuffledWords = List<String>.from(availableWords)..shuffle(_random);
    final normalWord = shuffledWords[0];  // Le même mot pour tous les joueurs normaux
    final metlabesWord = shuffledWords[1]; // Le mot différent pour le(s) Metlabes

    // Distribuer les mots
    return players.map((player) {
      final word = player.isMetlabes ? metlabesWord : normalWord;
      return player.copyWith(word: word);
    }).toList();
  }

  /// 3. Traite un vote et retourne true si le Metlabes a été trouvé
  static bool processVote(List<Player> players, String votedPlayerId) {
    if (players.isEmpty) {
      throw Exception('Cannot process vote with empty player list');
    }

    // Trouver le joueur voté
    final votedPlayer = players.firstWhere(
      (p) => p.id == votedPlayerId,
      orElse: () => throw Exception('Voted player not found'),
    );

    // Retourner true si le joueur voté est le Metlabes
    return votedPlayer.isMetlabes;
  }

  /// 4. Vérifie si le jeu est terminé
  static bool checkGameEnd(Game game) {
    // Le jeu est terminé si:
    // 1. Le Metlabes a été trouvé (gameState == finished)
    if (game.gameState == GameState.finished) {
      return true;
    }

    // 2. Il ne reste qu'un seul joueur non éliminé (le Metlabes gagne)
    final nonEliminatedPlayers =
        game.players.where((p) => !p.isEliminated).toList();
    if (nonEliminatedPlayers.length <= 1) {
      return true;
    }

    // 3. Tous les joueurs normaux ont été éliminés (le Metlabes gagne)
    final nonMetlabesPlayers =
        game.players.where((p) => !p.isMetlabes && !p.isEliminated).toList();
    if (nonMetlabesPlayers.isEmpty) {
      return true;
    }

    return false;
  }

  /// 5. Génère des questions pour un round
  static List<Question> generateQuestions(List<Player> players, int round) {
    if (players.isEmpty) {
      return [];
    }

    final List<Question> questions = [];
    final nonEliminatedPlayers =
        players.where((p) => !p.isEliminated).toList();

    if (nonEliminatedPlayers.length < 2) {
      return [];
    }

    // Déterminer le nombre de questions par round (peut être ajusté)
    final questionsPerRound = nonEliminatedPlayers.length;

    for (int i = 0; i < questionsPerRound; i++) {
      // Sélectionner un questionneur
      final asker = nonEliminatedPlayers[i % nonEliminatedPlayers.length];

      // Sélectionner une cible différente du questionneur
      final availableTargets =
          nonEliminatedPlayers.where((p) => p.id != asker.id).toList();

      if (availableTargets.isEmpty) continue;

      final target = availableTargets[_random.nextInt(availableTargets.length)];

      // Créer une question générique (à personnaliser par le joueur)
      final question = Question(
        askerId: asker.id,
        targetId: target.id,
        question: 'Question from ${asker.name} to ${target.name}',
        answer: null,
      );

      questions.add(question);
    }

    return questions;
  }

  /// Obtient un mot innovant aléatoire pour le Metlabes
  static String getRandomInnovativeWord() {
    if (_innovativeWords.isEmpty) {
      return 'Innovation';
    }
    return _innovativeWords[_random.nextInt(_innovativeWords.length)];
  }

  /// Vérifie si tous les joueurs ont voté
  static bool allPlayersVoted(List<Player> players) {
    final nonEliminatedPlayers =
        players.where((p) => !p.isEliminated).toList();
    return nonEliminatedPlayers.every((p) => p.hasVoted);
  }

  /// Réinitialise les votes de tous les joueurs
  static List<Player> resetVotes(List<Player> players) {
    return players.map((p) => p.copyWith(hasVoted: false)).toList();
  }

  /// Élimine un joueur
  static List<Player> eliminatePlayer(List<Player> players, String playerId) {
    return players.map((p) {
      if (p.id == playerId) {
        return p.copyWith(isEliminated: true);
      }
      return p;
    }).toList();
  }

  /// Obtient le Metlabes parmi les joueurs
  static Player? getMetlabes(List<Player> players) {
    try {
      return players.firstWhere((p) => p.isMetlabes);
    } catch (e) {
      return null;
    }
  }

  /// Compte le nombre de joueurs non éliminés
  static int countActivePlayers(List<Player> players) {
    return players.where((p) => !p.isEliminated).length;
  }

  /// Détermine le gagnant du jeu
  static String determineWinner(Game game) {
    final metlabes = getMetlabes(game.players);
    final nonEliminatedCount = countActivePlayers(game.players);

    if (metlabes == null) {
      return 'No winner';
    }

    // Si le Metlabes a été éliminé, les joueurs normaux gagnent
    if (metlabes.isEliminated) {
      return 'Players win!';
    }

    // Si tous les joueurs normaux sont éliminés, le Metlabes gagne
    if (nonEliminatedCount == 1 && !metlabes.isEliminated) {
      return 'Metlabes (${metlabes.name}) wins!';
    }

    return 'Game in progress';
  }
}
