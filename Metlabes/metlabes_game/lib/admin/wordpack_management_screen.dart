import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class WordPackManagementScreen extends StatefulWidget {
  const WordPackManagementScreen({super.key});

  @override
  State<WordPackManagementScreen> createState() =>
      _WordPackManagementScreenState();
}

class _WordPackManagementScreenState extends State<WordPackManagementScreen> {
  String? _selectedCategoryId;
  List<dynamic> _wordPacks = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final admin = context.read<AdminNotifier>();
      await admin.loadCategories();
      await _loadWordPacks(admin);
    });
  }

  Future<void> _loadWordPacks(AdminNotifier admin) async {
    setState(() => _loading = true);
    final packs = await admin.loadWordPacks(categoryId: _selectedCategoryId);
    setState(() {
      _wordPacks = packs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D), Color(0xFF6B4226)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Gestion des Packs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Color(0xFFFF6B35)),
                      onPressed: () => _showCreatePackDialog(context),
                    ),
                  ],
                ),
              ),

              // Category filter
              Consumer<AdminNotifier>(
                builder: (context, admin, _) {
                  final categories = admin.categories;
                  return SizedBox(
                    height: 48,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      children: [
                        _CategoryChip(
                          label: 'Toutes',
                          selected: _selectedCategoryId == null,
                          onTap: () {
                            setState(() => _selectedCategoryId = null);
                            _loadWordPacks(admin);
                          },
                        ),
                        ...categories.map((cat) => _CategoryChip(
                              label: cat.name,
                              selected: _selectedCategoryId == cat.id,
                              onTap: () {
                                setState(
                                    () => _selectedCategoryId = cat.id);
                                _loadWordPacks(admin);
                              },
                            )),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),

              // WordPacks list
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFFFF6B35)),
                      )
                    : _wordPacks.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.inventory_2_outlined,
                                    color: Colors.white38, size: 64),
                                const SizedBox(height: 16),
                                const Text(
                                  'Aucun pack de mots',
                                  style: TextStyle(color: Colors.white54),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF6B35),
                                  ),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Créer un pack'),
                                  onPressed: () =>
                                      _showCreatePackDialog(context),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _wordPacks.length,
                            itemBuilder: (context, idx) {
                              final pack = _wordPacks[idx]
                                  as Map<String, dynamic>;
                              return _WordPackCard(
                                pack: pack,
                                onEdit: () =>
                                    _showEditPackDialog(context, pack),
                                onDelete: () =>
                                    _deleteWordPack(context, pack),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCreatePackDialog(BuildContext ctx) async {
    final admin = ctx.read<AdminNotifier>();
    final categories = admin.categories;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
        content: Text('Créez d\'abord une catégorie'),
        backgroundColor: Colors.orange,
      ));
      return;
    }

    String selectedCatId = categories.first.id;
    String selectedLang = 'fr';
    String selectedDiff = 'medium';
    final wordsController = TextEditingController();

    await showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title:
            const Text('Nouveau Pack', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (_, setS) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Catégorie',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  dropdownColor: const Color(0xFF2D2D2D),
                  value: selectedCatId,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: categories
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) => v != null ? setS(() => selectedCatId = v) : null,
                ),
                const SizedBox(height: 8),
                const Text('Langue',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  dropdownColor: const Color(0xFF2D2D2D),
                  value: selectedLang,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'fr', child: Text('Français')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (v) => v != null ? setS(() => selectedLang = v) : null,
                ),
                const SizedBox(height: 8),
                const Text('Difficulté',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  dropdownColor: const Color(0xFF2D2D2D),
                  value: selectedDiff,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'easy', child: Text('Facile')),
                    DropdownMenuItem(value: 'medium', child: Text('Moyen')),
                    DropdownMenuItem(value: 'hard', child: Text('Difficile')),
                  ],
                  onChanged: (v) => v != null ? setS(() => selectedDiff = v) : null,
                ),
                const SizedBox(height: 8),
                const Text('Mots (un par ligne, min 20)',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                TextField(
                  controller: wordsController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: 'Chien\nChat\nOiseau\n...',
                    hintStyle: const TextStyle(color: Colors.white30),
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Annuler', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35)),
            onPressed: () async {
              final words = wordsController.text
                  .split('\n')
                  .map((w) => w.trim())
                  .where((w) => w.isNotEmpty)
                  .toList();
              if (words.length < 20) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                  content: Text('Minimum 20 mots requis'),
                  backgroundColor: Colors.red,
                ));
                return;
              }
              Navigator.pop(dialogCtx);
              final success = await admin.createWordPack(
                categoryId: selectedCatId,
                language: selectedLang,
                words: words,
                difficulty: selectedDiff,
              );
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(success ? 'Pack créé' : 'Erreur lors de la création'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ));
                if (success) await _loadWordPacks(admin);
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditPackDialog(
      BuildContext ctx, Map<String, dynamic> pack) async {
    final admin = ctx.read<AdminNotifier>();
    final words = (pack['words'] as List?)?.cast<String>() ?? [];
    final wordsController = TextEditingController(text: words.join('\n'));
    String selectedLang = pack['language'] ?? 'fr';
    String selectedDiff = pack['difficulty'] ?? 'medium';

    await showDialog(
      context: ctx,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: const Text('Modifier le Pack',
            style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (_, setS) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Langue',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  dropdownColor: const Color(0xFF2D2D2D),
                  value: selectedLang,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'fr', child: Text('Français')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (v) => v != null ? setS(() => selectedLang = v) : null,
                ),
                const SizedBox(height: 8),
                const Text('Difficulté',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                DropdownButton<String>(
                  dropdownColor: const Color(0xFF2D2D2D),
                  value: selectedDiff,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'easy', child: Text('Facile')),
                    DropdownMenuItem(value: 'medium', child: Text('Moyen')),
                    DropdownMenuItem(value: 'hard', child: Text('Difficile')),
                  ],
                  onChanged: (v) => v != null ? setS(() => selectedDiff = v) : null,
                ),
                const SizedBox(height: 8),
                const Text('Mots (un par ligne)',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                TextField(
                  controller: wordsController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 8,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Annuler', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35)),
            onPressed: () async {
              final updatedWords = wordsController.text
                  .split('\n')
                  .map((w) => w.trim())
                  .where((w) => w.isNotEmpty)
                  .toList();
              if (updatedWords.length < 20) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                  content: Text('Minimum 20 mots requis'),
                  backgroundColor: Colors.red,
                ));
                return;
              }
              Navigator.pop(dialogCtx);
              final success = await admin.updateWordPack(pack['id'], {
                'language': selectedLang,
                'difficulty': selectedDiff,
                'words': updatedWords,
              });
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                  content: Text(success ? 'Pack mis à jour' : 'Erreur'),
                  backgroundColor: success ? Colors.green : Colors.red,
                ));
                if (success) await _loadWordPacks(admin);
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteWordPack(
      BuildContext ctx, Map<String, dynamic> pack) async {
    final confirm = await showDialog<bool>(
      context: ctx,
      builder: (d) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: const Text('Supprimer le pack',
            style: TextStyle(color: Colors.white)),
        content: const Text('Supprimer définitivement ce pack de mots ?',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Annuler',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true && ctx.mounted) {
      final admin = ctx.read<AdminNotifier>();
      final success = await admin.deleteWordPack(pack['id']);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text(success ? 'Pack supprimé' : 'Erreur lors de la suppression'),
          backgroundColor: success ? Colors.green : Colors.red,
        ));
        if (success) await _loadWordPacks(admin);
      }
    }
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFF6B35) : Colors.white12,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontWeight:
                selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _WordPackCard extends StatelessWidget {
  final Map<String, dynamic> pack;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _WordPackCard(
      {required this.pack,
      required this.onEdit,
      required this.onDelete});

  static const _langLabels = {'fr': 'Français', 'en': 'English'};
  static const _diffLabels = {
    'easy': 'Facile',
    'medium': 'Moyen',
    'hard': 'Difficile'
  };
  static const _diffColors = {
    'easy': Colors.green,
    'medium': Colors.orange,
    'hard': Colors.red
  };

  @override
  Widget build(BuildContext context) {
    final words = (pack['words'] as List?) ?? [];
    final lang = pack['language'] ?? 'fr';
    final diff = pack['difficulty'] ?? 'medium';
    final categoryMap = pack['category'] as Map<String, dynamic>?;
    final categoryName = categoryMap?['name'] ?? pack['categoryId'] ?? '';

    return Card(
      color: Colors.white10,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_langLabels[lang] ?? lang} — $categoryName',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white54, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.red, size: 20),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _Badge(
                  label: _diffLabels[diff] ?? diff,
                  color: _diffColors[diff] ?? Colors.grey,
                ),
                const SizedBox(width: 8),
                _Badge(
                  label: '${words.length} mots',
                  color: Colors.blueGrey,
                ),
              ],
            ),
            if (words.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                words.take(5).join(', ') + (words.length > 5 ? '...' : ''),
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
