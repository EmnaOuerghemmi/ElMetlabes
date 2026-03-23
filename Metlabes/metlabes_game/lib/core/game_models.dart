import 'package:flutter/material.dart';
import 'package:equatable/equatable.dart';

/// Game Models for Metlabes

// ===== Enums =====

enum GameState {
  waiting,
  showingWords,
  questioning,
  voting,
  finished,
}

enum Language {
  french,
  english,
  tunisian,
}

// ===== AvatarData Model =====

class AvatarData {
  final IconData icon;
  final Color color;
  final String name;

  const AvatarData({
    required this.icon,
    required this.color,
    required this.name,
  });

  static const List<AvatarData> availableAvatars = [
    AvatarData(icon: Icons.person, color: Color(0xFFFF6B35), name: 'Default'),
    AvatarData(icon: Icons.sports_soccer, color: Color(0xFF4CAF50), name: 'Sportif'),
    AvatarData(icon: Icons.music_note, color: Color(0xFF9C27B0), name: 'Musicien'),
    AvatarData(icon: Icons.book, color: Color(0xFF2196F3), name: 'Lecteur'),
    AvatarData(icon: Icons.computer, color: Color(0xFF00BCD4), name: 'Geek'),
    AvatarData(icon: Icons.fastfood, color: Color(0xFFFF9800), name: 'Gourmand'),
    AvatarData(icon: Icons.flight, color: Color(0xFF607D8B), name: 'Voyageur'),
    AvatarData(icon: Icons.fitness_center, color: Color(0xFFF44336), name: 'Sportif'),
  ];

  static AvatarData getRandomAvatar() {
    return availableAvatars[DateTime.now().millisecondsSinceEpoch % availableAvatars.length];
  }

  // Avatars par défaut
  static const AvatarData person1 = AvatarData(icon: Icons.person, color: Color(0xFFFF6B35), name: 'Personne 1');
  static const AvatarData person2 = AvatarData(icon: Icons.person_outline, color: Color(0xFF4CAF50), name: 'Personne 2');
  static const AvatarData person3 = AvatarData(icon: Icons.person_add, color: Color(0xFF2196F3), name: 'Personne 3');
}

// ===== Player Model =====

class Player extends Equatable {
  final String id;
  final String name;
  final bool isMetlabes;
  final bool hasVoted;
  final bool isEliminated;
  final String? word;
  final int score;
  final AvatarData? avatar;

  const Player({
    required this.id,
    required this.name,
    this.isMetlabes = false,
    this.hasVoted = false,
    this.isEliminated = false,
    this.word,
    this.score = 0,
    this.avatar,
  });

  Player copyWith({
    String? id,
    String? name,
    bool? isMetlabes,
    bool? hasVoted,
    bool? isEliminated,
    String? word,
    int? score,
    AvatarData? avatar,  // ← Ajout du paramètre avatar
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      isMetlabes: isMetlabes ?? this.isMetlabes,
      hasVoted: hasVoted ?? this.hasVoted,
      isEliminated: isEliminated ?? this.isEliminated,
      word: word ?? this.word,
      score: score ?? this.score,
      avatar: avatar ?? this.avatar,  // ← Ajout de la ligne
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isMetlabes': isMetlabes,
        'hasVoted': hasVoted,
        'isEliminated': isEliminated,
        'word': word,
        'score': score,
        'avatar': avatar?.name,  // ← Ajout pour la sérialisation
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'] as String,
        name: json['name'] as String,
        isMetlabes: json['isMetlabes'] as bool? ?? false,
        hasVoted: json['hasVoted'] as bool? ?? false,
        isEliminated: json['isEliminated'] as bool? ?? false,
        word: json['word'] as String?,
        score: json['score'] as int? ?? 0,
        avatar: json['avatar'] != null
            ? AvatarData.availableAvatars.firstWhere(
                (a) => a.name == json['avatar'],
                orElse: () => AvatarData.person1,
              )
            : null,
      );

  @override
  List<Object?> get props => [id, name, isMetlabes, hasVoted, isEliminated, word, score, avatar];
}

// ===== Question Model =====

class Question extends Equatable {
  final String askerId;
  final String targetId;
  final String question;
  final String? answer;

  const Question({
    required this.askerId,
    required this.targetId,
    required this.question,
    this.answer,
  });

  Question copyWith({
    String? askerId,
    String? targetId,
    String? question,
    String? answer,
  }) {
    return Question(
      askerId: askerId ?? this.askerId,
      targetId: targetId ?? this.targetId,
      question: question ?? this.question,
      answer: answer ?? this.answer,
    );
  }

  Map<String, dynamic> toJson() => {
        'askerId': askerId,
        'targetId': targetId,
        'question': question,
        'answer': answer,
      };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        askerId: json['askerId'] as String,
        targetId: json['targetId'] as String,
        question: json['question'] as String,
        answer: json['answer'] as String?,
      );

  @override
  List<Object?> get props => [askerId, targetId, question, answer];
}

// ===== WordPack Model =====

class WordPack extends Equatable {
  final String name;
  final Language language;
  final List<String> words;
  final bool isCustom;

  const WordPack({
    required this.name,
    required this.language,
    required this.words,
    this.isCustom = false,
  });

  WordPack copyWith({
    String? name,
    Language? language,
    List<String>? words,
    bool? isCustom,
  }) {
    return WordPack(
      name: name ?? this.name,
      language: language ?? this.language,
      words: words ?? this.words,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'language': language.name,
        'words': words,
        'isCustom': isCustom,
      };

  factory WordPack.fromJson(Map<String, dynamic> json) => WordPack(
        name: json['name'] as String,
        language: Language.values.firstWhere(
          (e) => e.name == json['language'],
          orElse: () => Language.french,
        ),
        words: List<String>.from(json['words'] as List),
        isCustom: json['isCustom'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [name, language, words, isCustom];
}

// ===== Category Model =====

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final List<WordPack> wordPacks;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.wordPacks,
  });

  Category copyWith({
    String? id,
    String? name,
    String? icon,
    List<WordPack>? wordPacks,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      wordPacks: wordPacks ?? this.wordPacks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'wordPacks': wordPacks.map((wp) => wp.toJson()).toList(),
      };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        name: json['name'] as String,
        icon: json['icon'] as String,
        wordPacks: (json['wordPacks'] as List)
            .map((wp) => WordPack.fromJson(wp as Map<String, dynamic>))
            .toList(),
      );

  @override
  List<Object?> get props => [id, name, icon, wordPacks];
}

// ===== Game Model =====

class Game extends Equatable {
  final String id;
  final List<Player> players;
  final Category category;
  final Language language;
  final int currentRound;
  final GameState gameState;
  final List<Question> questions;
  final bool isInnovativeMode;

  const Game({
    required this.id,
    required this.players,
    required this.category,
    required this.language,
    this.currentRound = 0,
    this.gameState = GameState.waiting,
    this.questions = const [],
    this.isInnovativeMode = false,
  });

  Game copyWith({
    String? id,
    List<Player>? players,
    Category? category,
    Language? language,
    int? currentRound,
    GameState? gameState,
    List<Question>? questions,
    bool? isInnovativeMode,
  }) {
    return Game(
      id: id ?? this.id,
      players: players ?? this.players,
      category: category ?? this.category,
      language: language ?? this.language,
      currentRound: currentRound ?? this.currentRound,
      gameState: gameState ?? this.gameState,
      questions: questions ?? this.questions,
      isInnovativeMode: isInnovativeMode ?? this.isInnovativeMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'players': players.map((p) => p.toJson()).toList(),
        'category': category.toJson(),
        'language': language.name,
        'currentRound': currentRound,
        'gameState': gameState.name,
        'questions': questions.map((q) => q.toJson()).toList(),
        'isInnovativeMode': isInnovativeMode,
      };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['id'] as String,
        players: (json['players'] as List)
            .map((p) => Player.fromJson(p as Map<String, dynamic>))
            .toList(),
        category: Category.fromJson(json['category'] as Map<String, dynamic>),
        language: Language.values.firstWhere(
          (e) => e.name == json['language'],
          orElse: () => Language.french,
        ),
        currentRound: json['currentRound'] as int? ?? 0,
        gameState: GameState.values.firstWhere(
          (e) => e.name == json['gameState'],
          orElse: () => GameState.waiting,
        ),
        questions: (json['questions'] as List? ?? [])
            .map((q) => Question.fromJson(q as Map<String, dynamic>))
            .toList(),
        isInnovativeMode: json['isInnovativeMode'] as bool? ?? false,
      );

  @override
  List<Object?> get props =>
      [id, players, category, language, currentRound, gameState, questions, isInnovativeMode];
}