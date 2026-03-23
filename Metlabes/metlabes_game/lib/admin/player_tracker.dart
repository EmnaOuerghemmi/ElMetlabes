import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class PlayerTracker extends StatefulWidget {
  const PlayerTracker({super.key});

  @override
  State<PlayerTracker> createState() => _PlayerTrackerState();
}

class _PlayerTrackerState extends State<PlayerTracker> {
  String _filterPeriod = 'all'; // all, today, week, month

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
                        'Suivi des joueurs',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Filter chips
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'Tout',
                        isSelected: _filterPeriod == 'all',
                        onTap: () => setState(() => _filterPeriod = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: "Aujourd'hui",
                        isSelected: _filterPeriod == 'today',
                        onTap: () => setState(() => _filterPeriod = 'today'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Cette semaine',
                        isSelected: _filterPeriod == 'week',
                        onTap: () => setState(() => _filterPeriod = 'week'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Ce mois',
                        isSelected: _filterPeriod == 'month',
                        onTap: () => setState(() => _filterPeriod = 'month'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Games list
              Expanded(
                child: Consumer<AdminNotifier>(
                  builder: (context, adminNotifier, child) {
                    final games = _getFilteredGames(adminNotifier);

                    if (games.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune partie trouvée',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: games.length,
                      itemBuilder: (context, index) {
                        final game = games[index];
                        return _GameHistoryCard(game: game);
                      },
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

  List<GameRecord> _getFilteredGames(AdminNotifier adminNotifier) {
    final now = DateTime.now();
    final allGames = adminNotifier.gameHistory;

    switch (_filterPeriod) {
      case 'today':
        return allGames.where((game) {
          final diff = now.difference(game.timestamp);
          return diff.inHours < 24;
        }).toList();
      case 'week':
        return allGames.where((game) {
          final diff = now.difference(game.timestamp);
          return diff.inDays < 7;
        }).toList();
      case 'month':
        return allGames.where((game) {
          final diff = now.difference(game.timestamp);
          return diff.inDays < 30;
        }).toList();
      case 'all':
      default:
        return allGames;
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFF6B35)
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF6B35)
                : Colors.white.withOpacity(0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _GameHistoryCard extends StatelessWidget {
  final GameRecord game;

  const _GameHistoryCard({required this.game});

  @override
  Widget build(BuildContext context) {
    final timeDiff = DateTime.now().difference(game.timestamp);
    final timeAgo = _formatTimeAgo(timeDiff);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(16),
          childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35),
                  const Color(0xFFFF6B35).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.gamepad, color: Colors.white, size: 24),
          ),
          title: Text(
            game.categoryName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                '${game.playerCount} joueurs • ${game.rounds} rounds',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                timeAgo,
                style: TextStyle(
                  color: const Color(0xFFFF6B35),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white,
          children: [
            // Players section
            _buildSectionTitle('Joueurs'),
            const SizedBox(height: 8),
            ...game.players.asMap().entries.map((entry) {
              final index = entry.key;
              final player = entry.value;
              return _PlayerItem(
                playerName: player,
                position: index + 1,
              );
            }),

            if (game.winner != null) ...[
              const SizedBox(height: 16),
              _buildSectionTitle('Gagnant'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4CAF50).withOpacity(0.2),
                      const Color(0xFF4CAF50).withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF4CAF50).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFF4CAF50), size: 24),
                    const SizedBox(width: 12),
                    Text(
                      game.winner!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            _buildSectionTitle('Détails'),
            const SizedBox(height: 8),
            _buildDetailRow('Langue', game.language.name.toUpperCase()),
            _buildDetailRow('Mode innovant', game.isInnovativeMode ? 'Oui' : 'Non'),
            _buildDetailRow(
              'Date',
              '${game.timestamp.day}/${game.timestamp.month}/${game.timestamp.year} ${game.timestamp.hour}:${game.timestamp.minute.toString().padLeft(2, '0')}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(Duration diff) {
    if (diff.inMinutes < 1) {
      return "À l'instant";
    } else if (diff.inMinutes < 60) {
      return 'Il y a ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      return 'Il y a ${diff.inHours}h';
    } else if (diff.inDays == 1) {
      return 'Hier';
    } else if (diff.inDays < 7) {
      return 'Il y a ${diff.inDays} jours';
    } else if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return 'Il y a $weeks semaine${weeks > 1 ? 's' : ''}';
    } else {
      final months = (diff.inDays / 30).floor();
      return 'Il y a $months mois';
    }
  }
}

class _PlayerItem extends StatelessWidget {
  final String playerName;
  final int position;

  const _PlayerItem({
    required this.playerName,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF8B4513).withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$position',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            playerName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
