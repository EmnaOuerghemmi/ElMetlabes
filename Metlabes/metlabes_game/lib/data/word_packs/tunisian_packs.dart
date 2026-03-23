import '../../core/game_models.dart';

class TunisianPacks {
  static final List<Category> categories = [
    Category(
      id: 'tn_animals',
      name: 'حيوانات',
      icon: 'pets',
      wordPacks: [
        WordPack(
          name: 'حيوانات شائعة',
          language: Language.tunisian,
          words: [
            'أسد', 'فيل', 'زرافة', 'حمار وحشي', 'نمر',
            'دب', 'ذئب', 'ثعلب', 'أرنب', 'قط',
            'كلب', 'حصان', 'بقرة', 'خروف', 'دجاجة',
          ],
        ),
      ],
    ),
    Category(
      id: 'tn_countries',
      name: 'بلدان',
      icon: 'public',
      wordPacks: [
        WordPack(
          name: 'بلدان العالم',
          language: Language.tunisian,
          words: [
            'تونس', 'فرنسا', 'أمريكا', 'اليابان', 'البرازيل',
            'ألمانيا', 'إيطاليا', 'إسبانيا', 'إنجلترا', 'الصين',
            'الهند', 'مصر', 'المغرب', 'الجزائر', 'كندا',
          ],
        ),
      ],
    ),
    Category(
      id: 'tn_food',
      name: 'ماكلة',
      icon: 'restaurant',
      wordPacks: [
        WordPack(
          name: 'ماكلة شعبية',
          language: Language.tunisian,
          words: [
            'كسكسي', 'مرقة', 'مكرونة', 'سلاطة', 'شوربة',
            'خبز', 'جبن', 'لحم', 'حوت', 'رز',
            'كعكة', 'تفاح', 'موز', 'برتقال', 'شكلاط',
          ],
        ),
      ],
    ),
    Category(
      id: 'tn_sports',
      name: 'رياضة',
      icon: 'sports_soccer',
      wordPacks: [
        WordPack(
          name: 'رياضات شعبية',
          language: Language.tunisian,
          words: [
            'كرة القدم', 'كرة السلة', 'تنس', 'كرة الطائرة', 'كريكيت',
            'بيسبول', 'رقبي', 'قولف', 'سباحة', 'ملاكمة',
            'تزلج', 'ركوب الدراجات', 'جري', 'مصارعة', 'هوكي',
          ],
        ),
      ],
    ),
  ];
}
