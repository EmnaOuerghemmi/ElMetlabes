import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'providers/player_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/auth_provider.dart';
import 'widgets/auth_guard.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/category_selection_screen.dart';
import 'screens/player_names_screen.dart';
import 'screens/game_screen.dart';
import 'screens/voting_screen.dart';
import 'screens/results_screen.dart';
import 'screens/profile_screen.dart';
import 'admin/admin_dashboard.dart';
import 'admin/stats_screen.dart';
import 'admin/player_tracker.dart';
import 'admin/user_management_screen.dart';
import 'admin/wordpack_management_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MetlabesApp());
}

class MetlabesApp extends StatelessWidget {
  const MetlabesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthNotifier()),
        ChangeNotifierProvider(create: (_) => GameNotifier()),
        ChangeNotifierProvider(create: (_) => PlayerNotifier()),
        ChangeNotifierProvider(create: (_) => AdminNotifier()),
      ],
      child: Consumer<AuthNotifier>(
        builder: (context, authNotifier, _) {
          return MaterialApp(
            title: 'Metlabes',
            debugShowCheckedModeBanner: false,
            theme: _buildTheme(),
            darkTheme: _buildDarkTheme(),
            themeMode: ThemeMode.dark, // Force dark mode
            initialRoute: authNotifier.isAuthenticated ? '/home' : '/login',
            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/home': (context) => const AuthGuard(child: HomeScreen()),
              '/language': (context) => const AuthGuard(child: LanguageSelectionScreen()),
              '/category': (context) => const AuthGuard(child: CategorySelectionScreen()),
              '/players': (context) => const AuthGuard(child: PlayerNamesScreen()),
              '/game': (context) => const AuthGuard(child: GameScreen()),
              '/vote': (context) => const AuthGuard(child: VotingScreen()),
              '/results': (context) => const AuthGuard(child: ResultsScreen()),
              '/admin': (context) => const AdminGuard(child: AdminDashboard()),
              '/admin/stats': (context) => const AdminGuard(child: StatsScreen()),
              '/admin/tracker': (context) => const AdminGuard(child: PlayerTracker()),
              '/admin/users': (context) => const AdminGuard(child: UserManagementScreen()),
              '/admin/packs': (context) => const AdminGuard(child: WordPackManagementScreen()),
              '/profile': (context) => const AuthGuard(child: ProfileScreen()),
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF6B35),
        brightness: Brightness.light,
      ),
      fontFamily: 'NotoSans',
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF6B35), // Orange
        brightness: Brightness.dark,
        background: const Color(0xFF1A1A1A), // Black
        surface: const Color(0xFF2D2D2D), // Dark gray
        primary: const Color(0xFFFF6B35), // Orange
        secondary: const Color(0xFF8B4513), // Brown
      ),
      fontFamily: 'NotoSans',
      scaffoldBackgroundColor: const Color(0xFF1A1A1A),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF6B35), // Orange
          foregroundColor: Colors.white,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 4,
        color: Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white.withOpacity(0.9)),
        bodySmall: TextStyle(color: Colors.white.withOpacity(0.7)),
        headlineLarge: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
