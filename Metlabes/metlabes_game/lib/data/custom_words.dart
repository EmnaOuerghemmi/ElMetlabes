import '../core/game_models.dart';

class CustomWords {
  static final List<String> _customWordsList = [];

  static List<String> get words => List.unmodifiable(_customWordsList);

  static void addWord(String word) {
    if (word.trim().isNotEmpty && !_customWordsList.contains(word)) {
      _customWordsList.add(word.trim());
    }
  }

  static void removeWord(String word) {
    _customWordsList.remove(word);
  }

  static void clearWords() {
    _customWordsList.clear();
  }

  static Category getCustomCategory({String? name, Language language = Language.french}) {
    return Category(
      id: 'custom',
      name: name ?? 'Mots personnalisés',
      icon: 'edit',
      wordPacks: [
        WordPack(
          name: 'Pack personnalisé',
          language: language,
          words: List.from(_customWordsList),
          isCustom: true,
        ),
      ],
    );
  }

  static void setWords(List<String> words) {
    _customWordsList.clear();
    _customWordsList.addAll(words.where((w) => w.trim().isNotEmpty));
  }

  static bool hasWords() {
    return _customWordsList.isNotEmpty;
  }

  static int get count => _customWordsList.length;
}
