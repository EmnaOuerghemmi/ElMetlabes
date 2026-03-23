import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Load dashboard data from backend
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final admin = context.read<AdminNotifier>();
      admin.loadStats();
      admin.loadUsers();
      admin.loadCategories();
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
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Administration',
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
                      icon: Icon(Icons.refresh, color: Colors.white),
                      onPressed: () {
                        final admin = context.read<AdminNotifier>();
                        admin.loadStats();
                        admin.loadUsers();
                      },
                    ),
                  ],
                ),
              ),

              // Stats overview
              Consumer<AdminNotifier>(
                builder: (context, adminNotifier, child) {
                  if (adminNotifier.statsLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    );
                  }

                  final stats = adminNotifier.getStats();
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatsCard(
                                title: 'Parties',
                                value: '${stats['gamesPlayed'] ?? 0}',
                                icon: Icons.sports_esports,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _StatsCard(
                                title: 'Joueurs',
                                value: '${stats['totalPlayers'] ?? 0}',
                                icon: Icons.people,
                                color: Color(0xFF2196F3),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _StatsCard(
                                title: 'Comptes',
                                value: '${stats['totalUsers'] ?? adminNotifier.users.length}',
                                icon: Icons.account_circle,
                                color: Color(0xFFFF6B35),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              SizedBox(height: 30),

              // Admin actions
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _AdminCard(
                        title: 'Statistiques',
                        icon: Icons.bar_chart,
                        color: Color(0xFF2196F3),
                        onTap: () {
                          Navigator.pushNamed(context, '/admin/stats');
                        },
                      ),
                      _AdminCard(
                        title: 'Joueurs',
                        icon: Icons.people,
                        color: Color(0xFF4CAF50),
                        onTap: () {
                          Navigator.pushNamed(context, '/admin/tracker');
                        },
                      ),
                      _AdminCard(
                        title: 'Utilisateurs',
                        icon: Icons.manage_accounts,
                        color: Color(0xFFFF6B35),
                        onTap: () {
                          Navigator.pushNamed(context, '/admin/users');
                        },
                      ),
                      _AdminCard(
                        title: 'Packs de Mots',
                        icon: Icons.inventory_2,
                        color: Color(0xFF9C27B0),
                        onTap: () {
                          Navigator.pushNamed(context, '/admin/packs');
                        },
                      ),
                      _AdminCard(
                        title: 'Réinitialiser',
                        icon: Icons.refresh,
                        color: Color(0xFFFF9800),
                        onTap: () {
                          _showResetDialog(context);
                        },
                      ),
                      _AdminCard(
                        title: 'Export',
                        icon: Icons.download,
                        color: Color(0xFF607D8B),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Export bientôt disponible')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Réinitialiser les données?'),
        content: Text('Cette action supprimera toutes les statistiques. Continuer?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              context.read<AdminNotifier>().resetStats();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Données réinitialisées')),
              );
            },
            child: Text('Confirmer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 32),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AdminCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
