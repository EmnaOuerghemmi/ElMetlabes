import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_provider.dart';
import '../providers/auth_provider.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminNotifier>().loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AuthNotifier>().currentUser;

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
                        'Gestion des Utilisateurs',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () => context.read<AdminNotifier>().loadUsers(),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un utilisateur...',
                    hintStyle: TextStyle(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                ),
              ),

              // User list
              Expanded(
                child: Consumer<AdminNotifier>(
                  builder: (context, admin, _) {
                    if (admin.usersLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
                      );
                    }

                    final filtered = admin.users.where((u) {
                      final name = (u['name'] ?? '').toString().toLowerCase();
                      final email = (u['email'] ?? '').toString().toLowerCase();
                      return name.contains(_searchQuery) ||
                          email.contains(_searchQuery);
                    }).toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'Aucun utilisateur trouvé',
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final user = filtered[index];
                        final isCurrentUser = user['id'] == currentUser?.id;
                        final isAdmin = user['isAdmin'] == true;

                        return Card(
                          color: Colors.white10,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isAdmin
                                  ? const Color(0xFFFF6B35).withOpacity(0.6)
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isAdmin
                                  ? const Color(0xFFFF6B35)
                                  : Colors.blueGrey,
                              child: Text(
                                (user['name'] ?? '?')[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    user['name'] ?? 'Sans nom',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (isCurrentUser)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Vous',
                                      style: TextStyle(
                                          color: Colors.green, fontSize: 11),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['email'] ?? '',
                                  style: const TextStyle(color: Colors.white54),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      isAdmin
                                          ? Icons.admin_panel_settings
                                          : Icons.person,
                                      size: 14,
                                      color: isAdmin
                                          ? const Color(0xFFFF6B35)
                                          : Colors.white54,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isAdmin ? 'Administrateur' : 'Utilisateur',
                                      style: TextStyle(
                                        color: isAdmin
                                            ? const Color(0xFFFF6B35)
                                            : Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: isCurrentUser
                                ? null
                                : PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert,
                                        color: Colors.white),
                                    color: const Color(0xFF2D2D2D),
                                    onSelected: (action) =>
                                        _handleUserAction(context, action, user),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'toggle_admin',
                                        child: Row(
                                          children: [
                                            Icon(
                                              isAdmin
                                                  ? Icons.remove_moderator
                                                  : Icons.admin_panel_settings,
                                              color: isAdmin
                                                  ? Colors.orange
                                                  : Colors.green,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              isAdmin
                                                  ? 'Révoquer admin'
                                                  : 'Promouvoir admin',
                                              style: const TextStyle(
                                                  color: Colors.white),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete_outline,
                                                color: Colors.red, size: 20),
                                            SizedBox(width: 8),
                                            Text('Supprimer',
                                                style: TextStyle(
                                                    color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        );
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

  Future<void> _handleUserAction(
      BuildContext context, String action, Map<String, dynamic> user) async {
    final admin = context.read<AdminNotifier>();

    if (action == 'toggle_admin') {
      final isAdmin = user['isAdmin'] == true;
      final confirm = await _showConfirmDialog(
        context,
        title: isAdmin ? 'Révoquer les droits admin' : 'Promouvoir en admin',
        content: isAdmin
            ? 'Retirer les droits administrateur de ${user['name']} ?'
            : 'Donner les droits administrateur à ${user['name']} ?',
        confirmColor: isAdmin ? Colors.orange : Colors.green,
        confirmLabel: isAdmin ? 'Révoquer' : 'Promouvoir',
      );
      if (confirm == true) {
        final success = await admin.toggleUserAdmin(user['id']);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(success ? 'Rôle mis à jour' : 'Erreur lors de la mise à jour'),
              backgroundColor: success ? Colors.green : Colors.red,
            ),
          );
        }
      }
    } else if (action == 'delete') {
      final confirm = await _showConfirmDialog(
        context,
        title: 'Supprimer l\'utilisateur',
        content:
            'Supprimer définitivement ${user['name']} ? Cette action est irréversible.',
        confirmColor: Colors.red,
        confirmLabel: 'Supprimer',
      );
      if (confirm == true) {
        final success = await admin.deleteUser(user['id']);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(success ? 'Utilisateur supprimé' : 'Erreur lors de la suppression'),
              backgroundColor: success ? Colors.green : Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<bool?> _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String content,
    required Color confirmColor,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(content, style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: confirmColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel,
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
