import '../core/game_models.dart';
import 'word_packs/french_packs.dart';
import 'word_packs/english_packs.dart';
import 'word_packs/tunisian_packs.dart';
import 'custom_words.dart';

class Categories {
  static List<Category> getCategoriesByLanguage(Language language) {
    switch (language) {
      case Language.french:
        return FrenchPacks.categories;
      case Language.english:
        return EnglishPacks.categories;
      case Language.tunisian:
        return TunisianPacks.categories;
    }
  }

  static Category? getCategoryById(String categoryId, Language language) {
    if (categoryId == 'custom') {
      return CustomWords.getCustomCategory();
    }

    final categories = getCategoriesByLanguage(language);
    try {
      return categories.firstWhere((cat) => cat.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  static List<String> getAllCategoryIds(Language language) {
    return getCategoriesByLanguage(language).map((cat) => cat.id).toList();
  }

  static List<Category> getAllCategories() {
    return [
      ...FrenchPacks.categories,
      ...EnglishPacks.categories,
      ...TunisianPacks.categories,
    ];
  }
}
