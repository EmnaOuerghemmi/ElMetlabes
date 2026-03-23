# Changelog

Toutes les modifications notables du projet Metlabes Backend seront documentées ici.

## [1.1.0] - 2026-03-01

### ✨ Ajouté

- **Tracking des packs de mots utilisés**
  - Ajout du champ `wordPackId` au modèle `Game`
  - Association `Game` → `WordPack` dans Sequelize
  - Enregistrement automatique du pack lors du démarrage d'une partie
  - Migration SQL fournie dans `migrations/add_wordPackId_to_games.sql`

- **Statistiques admin améliorées**
  - Endpoint `/api/admin/stats` retourne maintenant `packUsage`
  - Liste des packs les plus utilisés avec catégorie, langue, difficulté
  - Nombre de parties par pack
  - Statistiques par langue déjà fonctionnelles
  - Nombre total de parties déjà fonctionnel

- **Documentation**
  - Mise à jour de `DATABASE_SCHEMA.md` avec le nouveau champ
  - Mise à jour de `ADMIN_API.md` avec les nouvelles données
  - Ajout de `migrations/README.md` pour expliquer les migrations
  - Script de migration avec rollback

### 🔧 Modifié

- **gameController.js**
  - `startGame()` enregistre maintenant `wordPack.id` dans le jeu
  
- **adminController.js**
  - `getAdminStats()` récupère les statistiques des packs utilisés
  - Requête avec `GROUP BY wordPackId` et jointure vers `wordpacks` et `categories`

- **models/Game.js**
  - Ajout du champ `wordPackId` (UUID, nullable, FK vers wordpacks)

- **models/index.js**
  - Ajout de l'association bidirectionnelle `Game ↔ WordPack`

### 📋 Notes de migration

Pour les bases de données existantes, exécutez :
```bash
psql -U user -d metlabes_db -f migrations/add_wordPackId_to_games.sql
```

Ou laissez Sequelize synchroniser automatiquement avec `{ alter: true }`.

Les parties existantes auront `wordPackId = NULL`, les nouvelles parties l'enregistreront automatiquement.

---

## [1.0.0] - 2026-02-16

### 🎉 Version Initiale

#### ✨ Ajouté
- **Authentification complète**
  - Inscription/Connexion avec email/password
  - Support Google Sign-In
  - JWT avec expiration 7 jours
  - Middleware d'authentification et autorisation admin

- **Gestion des utilisateurs**
  - CRUD complet
  - Profils joueurs automatiques
  - Rôles admin

- **Système de catégories**
  - 6 catégories par défaut (Animaux, Pays, Métiers, Sports, Nourriture, Technologie)
  - Gestion des icônes Material
  - Activation/désactivation

- **Packs de mots**
  - Support multilingue (Français/Anglais)
  - 12 packs initiaux (2 par catégorie)
  - Minimum 30 mots par pack
  - Niveaux de difficulté (easy, medium, hard)

- **Moteur de jeu complet**
  - Création de parties multijoueurs (2+ joueurs)
  - Distribution aléatoire des mots
  - Sélection aléatoire du "Metlabes"
  - Système de questions/réponses
  - Système de votes
  - Gestion des rounds
  - Calcul automatique des scores
  - Détection du gagnant

- **Statistiques joueurs**
  - Parties jouées/gagnées
  - Score total
  - Taux de victoire
  - Score moyen
  - Leaderboard (top 10)

- **Base de données**
  - PostgreSQL avec Sequelize ORM
  - 5 modèles (User, Player, Category, WordPack, Game)
  - Relations complètes
  - Migrations automatiques
  - Seeders avec données initiales

- **Sécurité**
  - Mots de passe hashés avec bcrypt
  - JWT sécurisé
  - Validation des données avec express-validator
  - CORS configuré
  - Gestion des erreurs globale

- **Documentation**
  - README complet
  - Documentation API détaillée
  - Guide PostgreSQL Windows
  - Schéma de base de données
  - Script de test de configuration

#### 🔧 Configuration
- Node.js + Express 5.2.1
- PostgreSQL support
- Variables d'environnement
- Scripts npm (start, dev, seed)
- Nodemon pour le développement

#### 📦 Dépendances
- express 5.2.1
- sequelize 6.37.7
- pg 8.18.0
- bcryptjs 3.0.3
- jsonwebtoken 9.0.3
- cors 2.8.6
- dotenv 16.6.1
- express-validator 7.3.1

#### 🎮 Fonctionnalités du jeu
- Minimum 2 joueurs requis
- 3 rounds par défaut (configurable)
- Support joueurs invités
- Historique des parties
- Questions et votes traçables
- Élimination des joueurs
- Statistiques en temps réel

#### 👤 Compte Admin par Défaut
- Email: emna.ouerghemmi@esprit.tn
- Password: Admin123?

---

## Conventions de versioning

Ce projet suit [Semantic Versioning](https://semver.org/):
- **MAJOR**: Changements incompatibles de l'API
- **MINOR**: Nouvelles fonctionnalités (compatible)
- **PATCH**: Corrections de bugs

## Types de changements

- `✨ Ajouté` : Nouvelles fonctionnalités
- `🔄 Modifié` : Changements dans les fonctionnalités existantes
- `🗑️ Déprécié` : Fonctionnalités bientôt supprimées
- `🔥 Supprimé` : Fonctionnalités supprimées
- `🐛 Corrigé` : Corrections de bugs
- `🔒 Sécurité` : Correctifs de sécurité
