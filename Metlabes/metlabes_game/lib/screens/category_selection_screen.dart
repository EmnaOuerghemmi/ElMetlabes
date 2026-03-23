import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/game_models.dart';
import '../providers/game_provider.dart';
import 'dart:math' as math;

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({super.key});

  @override
  State<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _diceController;
  late Animation<double> _diceRotation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _useCustomWords = false;

  @override
  void initState() {
    super.initState();
    _diceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _diceRotation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _diceController, curve: Curves.easeInOut),
    );
    
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _diceController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  List<Category> _getCategoriesForLanguage(Language language) {
    return [
      Category(
        id: '${language.name}_animals',
        name: language == Language.french
            ? 'Animaux'
            : language == Language.english
                ? 'Animals'
                : 'حيوانات',
        icon: 'pets',
        wordPacks: [
          WordPack(
            name: 'Common Animals',
            language: language,
            words: ['lion', 'elephant', 'giraffe', 'zebra', 'tiger'],
          ),
        ],
      ),
      Category(
        id: '${language.name}_food',
        name: language == Language.french
            ? 'Nourriture'
            : language == Language.english
                ? 'Food'
                : 'ماكلة',
        icon: 'restaurant',
        wordPacks: [
          WordPack(
            name: 'Common Food',
            language: language,
            words: ['pizza', 'burger', 'pasta', 'salad', 'soup'],
          ),
        ],
      ),
      Category(
        id: '${language.name}_countries',
        name: language == Language.french
            ? 'Pays'
            : language == Language.english
                ? 'Countries'
                : 'بلدان',
        icon: 'public',
        wordPacks: [
          WordPack(
            name: 'World Countries',
            language: language,
            words: ['France', 'Tunisia', 'USA', 'Japan', 'Egypt'],
          ),
        ],
      ),
      Category(
        id: '${language.name}_sports',
        name: language == Language.french
            ? 'Sports'
            : language == Language.english
                ? 'Sports'
                : 'رياضة',
        icon: 'sports_soccer',
        wordPacks: [
          WordPack(
            name: 'Popular Sports',
            language: language,
            words: ['football', 'basketball', 'tennis', 'swimming', 'boxing'],
          ),
        ],
      ),
      Category(
        id: '${language.name}_professions',
        name: language == Language.french
            ? 'Métiers'
            : language == Language.english
                ? 'Professions'
                : 'مهن',
        icon: 'work',
        wordPacks: [
          WordPack(
            name: 'Common Jobs',
            language: language,
            words: ['doctor', 'teacher', 'engineer', 'chef', 'artist'],
          ),
        ],
      ),
      Category(
        id: '${language.name}_technology',
        name: language == Language.french
            ? 'Technologie'
            : language == Language.english
                ? 'Technology'
                : 'تكنولوجيا',
        icon: 'computer',
        wordPacks: [
          WordPack(
            name: 'Tech Terms',
            language: language,
            words: ['smartphone', 'laptop', 'internet', 'AI', 'robot'],
          ),
        ],
      ),
    ];
  }

  void _selectRandomCategory() {
    HapticFeedback.heavyImpact();
    _diceController.forward().then((_) {
      _diceController.reset();

      final gameNotifier = context.read<GameNotifier>();
      final categories = _getCategoriesForLanguage(gameNotifier.selectedLanguage);
      final random = math.Random();
      final randomCategory = categories[random.nextInt(categories.length)];

      gameNotifier.setCategory(randomCategory, randomCategory.id);
      Navigator.pushNamed(context, '/players');
    });
  }

  void _selectCategory(Category category) {
    HapticFeedback.mediumImpact();
    final gameNotifier = context.read<GameNotifier>();
    gameNotifier.setCategory(category, category.id);
    Navigator.pushNamed(context, '/players');
  }

  @override
  Widget build(BuildContext context) {
    final gameNotifier = context.watch<GameNotifier>();
    final categories = _getCategoriesForLanguage(gameNotifier.selectedLanguage);
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: const [
              Color(0xFF1A1A1A),
              Color(0xFF1A1A1A),
              Color(0xFF6B4226),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Stack(
              children: [
                // Back button
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFF6B35).withOpacity(0.2),
                          const Color(0xFFFF6B35).withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFFFF6B35).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                  ),
                ),

                Center(
                  child: SingleChildScrollView(
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: screenHeight,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 60),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFFFF6B35).withOpacity(0.3),
                                  const Color(0xFFFF6B35).withOpacity(0.1),
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF6B35).withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: const Color(0xFFFF6B35).withOpacity(0.2),
                                    child: const Icon(
                                      Icons.category,
                                      size: 35,
                                      color: Color(0xFFFF6B35),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Titre
                          const Text(
                            'المتلبس',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6B35),
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(2, 2),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B35).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              gameNotifier.selectedLanguage == Language.french
                                  ? 'Choisissez une catégorie'
                                  : gameNotifier.selectedLanguage == Language.english
                                      ? 'Choose a category'
                                      : 'اختار موضوع',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFFF6B35),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Random category button
                          _RandomCategoryButton(
                            onTap: _selectRandomCategory,
                            rotation: _diceRotation,
                          ),
                          const SizedBox(height: 16),
                          
                          // Innovative words toggle
                          _InnovativeWordsToggle(
                            value: _useCustomWords,
                            onChanged: (value) {
                              setState(() {
                                _useCustomWords = value;
                              });
                              gameNotifier.setUseCustomWords(value);
                            },
                          ),
                          const SizedBox(height: 24),
                          
                          // Category grid
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.85,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              return _CategoryCard(
                                category: categories[index],
                                onTap: () => _selectCategory(categories[index]),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RandomCategoryButton extends StatefulWidget {
  final VoidCallback onTap;
  final Animation<double> rotation;

  const _RandomCategoryButton({
    required this.onTap,
    required this.rotation,
  });

  @override
  State<_RandomCategoryButton> createState() => _RandomCategoryButtonState();
}

class _RandomCategoryButtonState extends State<_RandomCategoryButton> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        height: 70,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFF6B35),
              const Color(0xFFFF8C42),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35).withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: widget.rotation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: widget.rotation.value,
                  child: const Icon(
                    Icons.casino,
                    size: 32,
                    color: Colors.white,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            const Text(
              'Catégorie Aléatoire',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InnovativeWordsToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _InnovativeWordsToggle({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: value ? const Color(0xFFFF6B35) : Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: value ? const Color(0xFFFF6B35).withOpacity(0.2) : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.lightbulb,
              color: value ? const Color(0xFFFF6B35) : Colors.white.withOpacity(0.6),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mots Innovants',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: value ? const Color(0xFFFF6B35) : Colors.white,
                  ),
                ),
                Text(
                  'Le Metlabes reçoit un mot différent',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFFF6B35),
            inactiveThumbColor: Colors.white.withOpacity(0.3),
            inactiveTrackColor: Colors.white.withOpacity(0.1),
            trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final Category category;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.onTap,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'pets':
        return Icons.pets;
      case 'restaurant':
        return Icons.restaurant;
      case 'public':
        return Icons.public;
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'work':
        return Icons.work;
      case 'computer':
        return Icons.computer;
      default:
        return Icons.category;
    }
  }

  Color _getColorForCategory(String id) {
    if (id.contains('animals')) return const Color(0xFF4CAF50);
    if (id.contains('food')) return const Color(0xFFFF9800);
    if (id.contains('countries')) return const Color(0xFF2196F3);
    if (id.contains('sports')) return const Color(0xFFF44336);
    if (id.contains('professions')) return const Color(0xFF9C27B0);
    if (id.contains('technology')) return const Color(0xFF00BCD4);
    return const Color(0xFF607D8B);
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColorForCategory(widget.category.id);
    final iconData = _getIconData(widget.category.icon);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: () {
            _scaleController.forward().then((_) {
              _scaleController.reverse();
              widget.onTap();
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color,
                  color.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: _isHovered
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.5),
                        blurRadius: 16,
                        spreadRadius: 2,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Large icon container with background
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    iconData,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                // Category name
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    widget.category.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}