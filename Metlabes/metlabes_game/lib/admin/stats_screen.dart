import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    // Load stats from backend when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final admin = context.read<AdminNotifier>();
      admin.loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1A1A1A),
              const Color(0xFF2D2D2D),
              const Color(0xFF6B4226),
            ],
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
                        'Statistiques',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Refresh button
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () {
                        context.read<AdminNotifier>().loadStats();
                      },
                    ),
                  ],
                ),
              ),

              // Stats content
              Expanded(
                child: Consumer<AdminNotifier>(
                  builder: (context, adminNotifier, child) {
                    // Show loading indicator
                    if (adminNotifier.statsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                        ),
                      );
                    }

                    // Show error message
                    if (adminNotifier.statsError != null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Erreur lors du chargement',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              adminNotifier.statsError!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () => adminNotifier.loadStats(),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Réessayer'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6B4226),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final stats = adminNotifier.getStats();
                    final popularPacks = adminNotifier.getPopularPacks(limit: 5);
                    final gamesByLanguage = adminNotifier.getGamesByLanguage();

                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Main stats cards
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: 'Parties jouées',
                                value: '${stats['gamesPlayed']}',
                                icon: Icons.sports_esports,
                                color: const Color(0xFF4CAF50),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                title: 'Joueurs uniques',
                                value: '${stats['totalPlayers']}',
                                icon: Icons.people,
                                color: const Color(0xFF2196F3),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                title: 'Utilisateurs',
                                value: '${stats['totalUsers'] ?? 0}',
                                icon: Icons.account_circle,
                                color: const Color(0xFFFF9800),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                title: 'Moy. rounds',
                                value: adminNotifier.getAverageRoundsPerGame().toStringAsFixed(1),
                                icon: Icons.repeat,
                                color: const Color(0xFF9C27B0),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Popular packs section
                        const _SectionHeader(title: 'Packs les plus utilisés'),
                        const SizedBox(height: 12),
                        ...popularPacks.map((pack) => _PopularPackItem(
                          name: pack['name'] as String,
                          usageCount: pack['usageCount'] as int,
                          totalGames: stats['gamesPlayed'] as int,
                        )).toList(),

                        if (popularPacks.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Aucune donnée disponible',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Games by language
                        const _SectionHeader(title: 'Parties par langue'),
                        const SizedBox(height: 12),
                        ...gamesByLanguage.entries.map((entry) {
                          final total = stats['gamesPlayed'] as int;
                          final percentage = total > 0 
                              ? (entry.value / total * 100).toStringAsFixed(1)
                              : '0';
                          return _LanguageStatItem(
                            language: entry.key.name.toUpperCase(),
                            count: entry.value,
                            percentage: percentage,
                          );
                        }).toList(),

                        if (gamesByLanguage.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Text(
                                'Aucune partie jouée',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 24),

                        // Recent games
                        const _SectionHeader(title: 'Parties récentes'),
                        const SizedBox(height: 12),
                        ...adminNotifier.getRecentGames(limit: 5).map((game) {
                          return _RecentGameItem(game: game);
                        }).toList(),
                      ],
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
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _PopularPackItem extends StatelessWidget {
  final String name;
  final int usageCount;
  final int totalGames;

  const _PopularPackItem({
    required this.name,
    required this.usageCount,
    required this.totalGames,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = totalGames > 0
        ? (usageCount / totalGames * 100).toStringAsFixed(1)
        : '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$usageCount utilisations',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$percentage%',
            style: const TextStyle(
              color: Color(0xFFFF6B35),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageStatItem extends StatelessWidget {
  final String language;
  final int count;
  final String percentage;

  const _LanguageStatItem({
    required this.language,
    required this.count,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            language,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              Text(
                '$count parties',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percentage%',
                style: const TextStyle(
                  color: Color(0xFF4CAF50),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentGameItem extends StatelessWidget {
  final GameRecord game;

  const _RecentGameItem({required this.game});

  @override
  Widget build(BuildContext context) {
    final timeDiff = DateTime.now().difference(game.timestamp);
    final timeAgo = timeDiff.inHours > 24
        ? '${timeDiff.inDays}j'
        : '${timeDiff.inHours}h';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2196F3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.gamepad, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.categoryName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${game.playerCount} joueurs • ${game.rounds} rounds',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Text(
            timeAgo,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
