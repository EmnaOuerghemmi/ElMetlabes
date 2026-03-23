import 'dart:math';
import '../core/game_models.dart';

class WordGenerator {
  static final Random _random = Random();

  /// Get all words from a category by combining all word packs
  static List<String> _getAllWords(Category category) {
    final allWords = <String>[];
    for (var pack in category.wordPacks) {
      allWords.addAll(pack.words);
    }
    return allWords;
  }

  /// Generate random word from category
  static String generateWord(Category category) {
    final words = _getAllWords(category);
    if (words.isEmpty) {
      throw Exception('Category has no words');
    }
    return words[_random.nextInt(words.length)];
  }

  /// Generate unique words for all players
  static Map<String, String> generateWordsForPlayers({
    required List<String> playerIds,
    required Category category,
    bool allowDuplicates = false,
  }) {
    final wordMap = <String, String>{};
    final usedWords = <String>{};
    final allWords = _getAllWords(category);

    if (!allowDuplicates && playerIds.length > allWords.length) {
      throw Exception('Not enough unique words for all players');
    }

    for (var playerId in playerIds) {
      String word;
      
      if (allowDuplicates) {
        word = generateWord(category);
      } else {
        do {
          word = generateWord(category);
        } while (usedWords.contains(word));
        usedWords.add(word);
      }
      
      wordMap[playerId] = word;
    }

    return wordMap;
  }

  /// Generate a word that is NOT in the category (for special rounds)
  static String generateWrongWord(Category category) {
    final categoryWords = _getAllWords(category);
    final wrongWords = [
      'table',
      'chair',
      'computer',
      'book',
      'pencil',
      'window',
      'door',
      'phone',
      'lamp',
      'clock',
    ];

    final availableWrong = wrongWords
        .where((w) => !categoryWords.contains(w))
        .toList();

    if (availableWrong.isEmpty) {
      return 'random_word_${_random.nextInt(1000)}';
    }

    return availableWrong[_random.nextInt(availableWrong.length)];
  }

  /// Shuffle category words
  static List<String> shuffleWords(Category category) {
    final words = _getAllWords(category);
    words.shuffle(_random);
    return words;
  }

  /// Get random subset of words
  static List<String> getRandomWords({
    required Category category,
    required int count,
  }) {
    final allWords = _getAllWords(category);
    if (count > allWords.length) {
      throw Exception('Requested more words than available');
    }

    final shuffled = shuffleWords(category);
    return shuffled.take(count).toList();
  }

  /// Check if word exists in category
  static bool wordExistsInCategory(String word, Category category) {
    final allWords = _getAllWords(category);
    return allWords
        .map((w) => w.toLowerCase())
        .contains(word.toLowerCase());
  }
}
