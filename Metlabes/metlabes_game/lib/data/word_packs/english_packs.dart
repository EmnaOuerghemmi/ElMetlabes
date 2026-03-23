import '../../core/game_models.dart';

class EnglishPacks {
  static final List<Category> categories = [
    Category(
      id: 'en_animals',
      name: 'Animals',
      icon: 'pets',
      wordPacks: [
        WordPack(
          name: 'Common Animals',
          language: Language.english,
          words: [
            'lion', 'elephant', 'giraffe', 'zebra', 'tiger',
            'bear', 'wolf', 'fox', 'rabbit', 'cat',
            'dog', 'horse', 'cow', 'sheep', 'chicken',
          ],
        ),
      ],
    ),
    Category(
      id: 'en_countries',
      name: 'Countries',
      icon: 'public',
      wordPacks: [
        WordPack(
          name: 'World Countries',
          language: Language.english,
          words: [
            'France', 'Tunisia', 'USA', 'Japan', 'Brazil',
            'Germany', 'Italy', 'Spain', 'England', 'China',
            'India', 'Egypt', 'Morocco', 'Algeria', 'Canada',
          ],
        ),
      ],
    ),
    Category(
      id: 'en_food',
      name: 'Food',
      icon: 'restaurant',
      wordPacks: [
        WordPack(
          name: 'Common Foods',
          language: Language.english,
          words: [
            'pizza', 'burger', 'pasta', 'salad', 'soup',
            'bread', 'cheese', 'meat', 'fish', 'rice',
            'cake', 'apple', 'banana', 'orange', 'chocolate',
          ],
        ),
      ],
    ),
    Category(
      id: 'en_sports',
      name: 'Sports',
      icon: 'sports_soccer',
      wordPacks: [
        WordPack(
          name: 'Popular Sports',
          language: Language.english,
          words: [
            'football', 'basketball', 'tennis', 'volleyball', 'cricket',
            'baseball', 'rugby', 'golf', 'swimming', 'boxing',
            'skiing', 'cycling', 'running', 'wrestling', 'hockey',
          ],
        ),
      ],
    ),
  ];
}
