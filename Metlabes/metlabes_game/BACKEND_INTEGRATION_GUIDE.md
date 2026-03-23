# 🚀 Guide d'intégration Backend - Metlabes

## ✅ Modifications effectuées

### 1. **Nouveau package ajouté**
- `http: ^1.2.0` - Pour les requêtes HTTP vers le backend

### 2. **Nouveaux fichiers créés**

#### `lib/config/api_config.dart`
Configuration centralisée du backend:
- URL de base du backend
- Endpoints API
- Headers et timeout
- Gestion des tokens JWT

#### `lib/services/api_service.dart`
Service complet pour tous les appels API:
- **Auth**: login, register, Google Sign-In, logout
- **Categories**: CRUD complet
- **WordPacks**: CRUD complet  
- **Games**: création, démarrage, questions, votes
- **Players**: statistiques et leaderboard
- Gestion automatique du token JWT
- Gestion des erreurs avec `ApiException`

### 3. **Providers modifiés**

#### `lib/providers/auth_provider.dart`
- ✅ Utilise maintenant `ApiService` pour login/register
- ✅ Authentification Google intégrée avec backend
- ✅ Gestion JWT automatique
- ✅ Fallback sur cache local en cas d'erreur réseau

#### `lib/providers/game_provider.dart`
- ✅ `startGame()` crée le jeu sur le backend
- ✅ Synchronisation automatique des questions
- ✅ Synchronisation automatique des votes
- ✅ Logique locale comme fallback si backend indisponible
- ✅ Mapping automatique backend ↔ modèles locaux

#### `lib/providers/admin_provider.dart`
- ✅ Chargement des catégories depuis backend
- ✅ CRUD catégories (admin uniquement)
- ✅ CRUD word packs (admin uniquement)
- ✅ Leaderboard depuis backend
- ✅ Historique des parties

## 🔧 Configuration requise

### 1. **Modifier l'URL du backend**

Dans `lib/config/api_config.dart`, changez `baseUrl` selon votre environnement:

```dart
// Pour développement local
static const String baseUrl = 'http://localhost:3000/api';

// Pour Android Emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';

// Pour appareil physique (même réseau WiFi)
static const String baseUrl = 'http://VOTRE_IP:3000/api';
// Exemple: 'http://192.168.1.100:3000/api'

// Pour production
static const String baseUrl = 'https://votredomaine.com/api';
```

### 2. **Trouver votre IP locale (pour appareil physique)**

**Windows:**
```bash
ipconfig
# Cherchez "Adresse IPv4" dans la section WiFi
```

**MacOS/Linux:**
```bash
ifconfig | grep inet
```

### 3. **Démarrer votre backend Node.js**

```bash
cd votre-backend
npm install
npm start  # ou npm run dev
```

Le backend doit être accessible sur le port configuré (3000 par défaut).

## 📱 Test sur différentes plateformes

### Android Emulator
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

### Appareil physique Android
1. Connectez votre PC et téléphone au même WiFi
2. Trouvez votre IP locale: `ipconfig` (Windows) ou `ifconfig` (Mac/Linux)
3. Utilisez cette IP:
```dart
static const String baseUrl = 'http://192.168.1.XXX:3000/api';
```

### iOS Simulator
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### Chrome/Web
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

## 🔐 Authentification

### Le système utilise JWT (JSON Web Tokens):

1. **Login/Register** → Backend retourne un token
2. **Token stocké** dans SharedPreferences
3. **Token automatiquement ajouté** dans les headers des requêtes suivantes
4. **Logout** → Token supprimé

### Code:
```dart
// Login
final success = await authNotifier.login(email, password);

// Le token est automatiquement géré par ApiService
// Toutes les requêtes suivantes incluront: Authorization: Bearer <token>
```

## 🎮 Flux de jeu avec backend

### 1. Créer une partie
```dart
await gameNotifier.startGame(
  players: players,
  category: category,
  language: Language.french,
);
// ↓
// Backend: POST /api/games/create
// Backend: PUT /api/games/:id/start (distribue les mots)
// ↓
// Game créé avec _currentGameId stocké
```

### 2. Ajouter une question
```dart
await gameNotifier.addQuestion(question);
// ↓
// Mise à jour locale immédiate (UI réactive)
// Backend: PUT /api/games/:id/question (sync en arrière-plan)
```

### 3. Voter
```dart
await gameNotifier.submitVote(voterId, votedPlayerId);
// ↓
// Traitement local + mise à jour UI
// Backend: PUT /api/games/:id/vote
// Backend: PUT /api/games/:id/finish (si jeu terminé)
```

## 🛡️ Gestion des erreurs

### Le système inclut un fallback automatique:

1. **Backend disponible** → Utilise les données du backend
2. **Backend indisponible** → Utilise la logique locale
3. **Erreur réseau** → Cache local comme fallback

### Exemple:
```dart
try {
  // Essayer backend
  final response = await _apiService.createGame(...);
  _currentGame = _mapBackendGame(response);
} catch (e) {
  // Fallback automatique sur logique locale
  _startGameLocally(players, category);
}
```

## 🔑 Points importants

### ✅ Avantages de l'intégration backend:
- Synchronisation multi-appareils
- Statistiques centralisées
- Leaderboard global
- Gestion des catégories/mots centralisée
- Historique des parties sauvegardé

### ⚠️ Limitations actuelles:
- Pas de temps réel (WebSocket) - synchronisation sur actions
- Fallback local si backend indisponible
- Les word packs locaux (`lib/data/word_packs/`) sont toujours utilisés comme fallback

## 🧪 Test de l'intégration

### 1. **Vérifier que le backend fonctionne**
```bash
curl http://localhost:3000/api/categories
# Devrait retourner la liste des catégories
```

### 2. **Test connexion Flutter**
```dart
// Dans votre app, essayez de vous connecter
// Vérifiez les logs dans la console pour voir les requêtes
```

### 3. **Debug avec logs**
Les erreurs sont loggées avec `debugPrint()`:
- `Error loading user: ...`
- `Error creating game on backend: ...`
- `Error syncing question with backend: ...`

## 📊 Endpoints utilisés

| Action | Méthode | Endpoint |
|--------|---------|----------|
| Login | POST | `/api/auth/login` |
| Register | POST | `/api/auth/register` |
| Google Sign-In | POST | `/api/auth/google-signin` |
| Logout | POST | `/api/auth/logout` |
| Get User | GET | `/api/auth/me` |
| Catégories | GET | `/api/categories` |
| Créer catégorie | POST | `/api/categories` |
| Word packs | GET | `/api/wordpacks?categoryId=X&language=fr` |
| Créer partie | POST | `/api/games/create` |
| Démarrer partie | PUT | `/api/games/:id/start` |
| Ajouter question | PUT | `/api/games/:id/question` |
| Voter | PUT | `/api/games/:id/vote` |
| Leaderboard | GET | `/api/players/leaderboard` |

## 🚀 Prochaines étapes recommandées

1. **Configurer l'URL backend** dans `api_config.dart`
2. **Démarrer votre backend** Node.js
3. **Tester l'authentification** (login/register)
4. **Tester une partie** complète
5. **Vérifier les logs** pour détecter les erreurs
6. **(Optionnel) Implémenter WebSocket** pour temps réel

## 📞 Support

En cas de problème:
1. Vérifiez que le backend est démarré
2. Vérifiez l'URL dans `api_config.dart`
3. Vérifiez les logs de la console Flutter
4. Vérifiez les logs du serveur Node.js
5. Testez les endpoints avec Postman/Insomnia

---

✨ **Votre application Metlabes est maintenant prête pour le backend!** ✨
