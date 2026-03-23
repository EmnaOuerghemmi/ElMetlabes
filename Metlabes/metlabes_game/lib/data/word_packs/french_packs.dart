import '../../core/game_models.dart';

class FrenchPacks {
  static final List<Category> categories = [
    Category(
      id: 'fr_animals',
      name: 'Animaux',
      icon: 'pets',
      wordPacks: [
        WordPack(
          name: 'Animaux communs',
          language: Language.french,
          words: [
            'lion', 'éléphant', 'girafe', 'zèbre', 'tigre',
            'ours', 'loup', 'renard', 'lapin', 'chat',
            'chien', 'cheval', 'vache', 'mouton', 'poulet',
          ],
        ),
      ],
    ),
    Category(
      id: 'fr_countries',
      name: 'Pays',
      icon: 'public',
      wordPacks: [
        WordPack(
          name: 'Pays du monde',
          language: Language.french,
          words: [
            'France', 'Tunisie', 'États-Unis', 'Japon', 'Brésil',
            'Allemagne', 'Italie', 'Espagne', 'Angleterre', 'Chine',
            'Inde', 'Égypte', 'Maroc', 'Algérie', 'Canada',
          ],
        ),
      ],
    ),
    Category(
      id: 'fr_food',
      name: 'Nourriture',
      icon: 'restaurant',
      wordPacks: [
        WordPack(
          name: 'Aliments courants',
          language: Language.french,
          words: [
            'pizza', 'burger', 'pâtes', 'salade', 'soupe',
            'pain', 'fromage', 'viande', 'poisson', 'riz',
            'gâteau', 'pomme', 'banane', 'orange', 'chocolat',
          ],
        ),
      ],
    ),
    Category(
      id: 'fr_sports',
      name: 'Sports',
      icon: 'sports_soccer',
      wordPacks: [
        WordPack(
          name: 'Sports populaires',
          language: Language.french,
          words: [
            'football', 'basketball', 'tennis', 'volleyball', 'cricket',
            'baseball', 'rugby', 'golf', 'natation', 'boxe',
            'ski', 'cyclisme', 'course', 'lutte', 'hockey',
          ],
        ),
      ],
    ),
  ];
}
