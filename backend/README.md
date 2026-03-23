# Metlabes Backend API 🎮

Backend Node.js Express complet pour l'application de jeu **Metlabes** - Un jeu de devinettes multijoueur inspiré de "Qui est le Metlabes?".

## 🚀 Technologies

- **Node.js** & **Express** - Framework serveur
- **PostgreSQL** - Base de données relationnelle
- **Sequelize** - ORM pour PostgreSQL
- **JWT** - Authentification sécurisée
- **bcryptjs** - Hachage des mots de passe
- **CORS** - Support multi-origines pour Flutter

## 📋 Prérequis

- Node.js (v14 ou supérieur)
- PostgreSQL (v12 ou supérieur)
- npm ou yarn

## 🛠️ Installation

1. **Cloner le projet**
```bash
cd backend
```

2. **Installer les dépendances**
```bash
npm install
```

3. **Configurer les variables d'environnement**
```bash
cp .env.example .env
```

Éditer le fichier `.env` avec vos configurations :
```env
PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=metlabes_db
DB_USER=postgres
DB_PASSWORD=votre_mot_de_passe
JWT_SECRET=votre_secret_jwt_secure
```

4. **Créer la base de données PostgreSQL**
```bash
# Connectez-vous à PostgreSQL
psql -U postgres

# Créez la base de données
CREATE DATABASE metlabes_db;
```

5. **Démarrer le serveur**
```bash
# Mode développement (avec nodemon)
npm run dev

# Mode production
npm start
```

Le serveur démarrera automatiquement :
- ✅ Connexion à PostgreSQL
- ✅ Synchronisation des modèles
- ✅ Seeding des données initiales (si base vide)
- 🚀 Serveur lancé sur http://localhost:3000

## 📦 Structure du projet

```
backend/
├── src/
│   ├── config/          # Configuration (DB, JWT)
│   │   ├── db.js
│   │   └── jwt.js
│   ├── models/          # Modèles Sequelize
│   │   ├── User.js
│   │   ├── Player.js
│   │   ├── Category.js
│   │   ├── WordPack.js
│   │   ├── Game.js
│   │   └── index.js
│   ├── controllers/     # Logique métier
│   │   ├── authController.js
│   │   ├── userController.js
│   │   ├── categoryController.js
│   │   ├── wordPackController.js
│   │   ├── gameController.js
│   │   └── playerController.js
│   ├── routes/          # Routes API
│   │   ├── auth.js
│   │   ├── users.js
│   │   ├── categories.js
│   │   ├── wordpacks.js
│   │   ├── games.js
│   │   └── players.js
│   ├── middlewares/     # Middlewares
│   │   ├── auth.js
│   │   ├── admin.js
│   │   └── errorHandler.js
│   ├── seeders/         # Données initiales
│   │   └── initialData.js
│   └── utils/           # Utilitaires
│       └── helpers.js
├── public/              # Fichiers statiques
├── .env                 # Variables d'environnement
├── .env.example         # Exemple de configuration
├── app.js               # Configuration Express
├── server.js            # Point d'entrée
└── package.json
```

## 🔐 Compte Administrateur par Défaut

Lors du premier lancement, un compte admin est créé automatiquement :

- **Email**: emna.ouerghemmi@esprit.tn
- **Mot de passe**: Admin123?

⚠️ **Important**: Changez ces identifiants en production !

## 📚 API Endpoints

### 🔑 Authentication (`/api/auth`)
```
POST   /register          - Inscription
POST   /login             - Connexion
POST   /google-signin     - Connexion Google
POST   /logout            - Déconnexion
GET    /me                - Utilisateur connecté (Auth)
```

### 👥 Users (`/api/users`)
```
GET    /                  - Liste utilisateurs (Admin)
GET    /:id               - Détails utilisateur (Auth)
PUT    /:id               - Modifier utilisateur (Auth)
DELETE /:id               - Supprimer utilisateur (Admin)
```

### 📁 Categories (`/api/categories`)
```
GET    /                  - Liste catégories
GET    /:id               - Détails catégorie
POST   /                  - Créer catégorie (Admin)
PUT    /:id               - Modifier catégorie (Admin)
DELETE /:id               - Supprimer catégorie (Admin)
```

### 📦 Word Packs (`/api/wordpacks`)
```
GET    /                  - Liste packs (filtres: categoryId, language)
GET    /category/:id      - Packs par catégorie
GET    /:id               - Détails pack
POST   /                  - Créer pack (Admin)
PUT    /:id               - Modifier pack (Admin)
DELETE /:id               - Supprimer pack (Admin)
```

### 🎮 Games (`/api/games`)
```
POST   /create            - Créer partie (Auth)
GET    /:id               - Détails partie
PUT    /:id/start         - Démarrer partie (Auth)
PUT    /:id/question      - Ajouter question
PUT    /:id/vote          - Ajouter vote
PUT    /:id/next-round    - Round suivant (Auth)
PUT    /:id/finish        - Terminer partie (Auth)
GET    /user/:userId      - Historique utilisateur
DELETE /:id               - Supprimer partie (Auth/Admin)
```

### 🏆 Players (`/api/players`)
```
GET    /:id/stats         - Statistiques joueur
GET    /leaderboard       - Classement (top 10)
POST   /                  - Créer joueur invité
```

## 🎯 Données Initiales

Le seeder crée automatiquement :

### Catégories (6)
1. **Animaux** 🐾 (pets)
2. **Pays** 🌍 (public)
3. **Métiers** 💼 (work)
4. **Sports** ⚽ (sports_soccer)
5. **Nourriture** 🍕 (restaurant)
6. **Technologie** 💻 (computer)

### Word Packs (12)
- 2 packs par catégorie (Français + Anglais)
- Minimum 30 mots par pack
- Difficulté variable (easy, medium, hard)

## 🔧 Scripts NPM

```bash
# Démarrer en développement
npm run dev

# Démarrer en production
npm start

# Réinitialiser et seeder la base
npm run seed
```

## 🎮 Workflow du Jeu

1. **Créer une partie** → POST `/api/games/create`
   - Minimum 2 joueurs requis
   - Sélection catégorie et langue
   
2. **Démarrer la partie** → PUT `/api/games/:id/start`
   - Distribution aléatoire des mots
   - Sélection aléatoire du Metlabes
   
3. **Phase de jeu** → Rounds multiples
   - Questions → PUT `/api/games/:id/question`
   - Votes → PUT `/api/games/:id/vote`
   - Round suivant → PUT `/api/games/:id/next-round`
   
4. **Fin de partie** → PUT `/api/games/:id/finish`
   - Calcul des scores
   - Mise à jour statistiques joueurs
   - Désignation du gagnant

## 🔒 Sécurité

- ✅ Mots de passe hashés avec bcrypt
- ✅ JWT pour authentification
- ✅ Validation des données avec express-validator
- ✅ Protection CORS configurée
- ✅ Gestion des erreurs globale
- ✅ Middlewares d'authentification et autorisation

## 📊 Modèles de Données

### User
- Authentification (email/password ou Google)
- Rôle admin optionnel
- Relations avec Player et Game

### Player
- Statistiques de jeu
- Classement (leaderboard)
- Peut être invité (sans User)

### Category
- Organisation des mots
- Icône et état actif

### WordPack
- Collection de mots par catégorie
- Support multilingue (fr/en)
- Niveaux de difficulté

### Game
- État de la partie
- Joueurs, questions, votes
- Historique complet

## 🌐 CORS Configuration

Par défaut, CORS accepte toutes les origines en développement.
Pour la production, configurez `CORS_ORIGIN` dans `.env` :

```env
CORS_ORIGIN=https://votre-app-flutter.com
```

## 📝 Exemples d'utilisation

### Inscription
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123",
    "name": "John Doe"
  }'
```

### Connexion
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

### Créer une partie (avec JWT)
```bash
curl -X POST http://localhost:3000/api/games/create \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "categoryId": "uuid-de-la-categorie",
    "language": "fr",
    "maxRounds": 3,
    "playerNames": ["Alice", "Bob", "Charlie"]
  }'
```

## 🐛 Dépannage

**Erreur de connexion PostgreSQL** :
```bash
# Vérifier que PostgreSQL est en cours d'exécution
sudo service postgresql status

# Redémarrer PostgreSQL
sudo service postgresql restart
```

**Port déjà utilisé** :
```bash
# Changer le PORT dans .env
PORT=3001
```

## 📄 Licence

ISC

## 👨‍💻 Auteur

**Emna Ouerghemmi**

---

🎮 **Bon développement avec Metlabes !**
