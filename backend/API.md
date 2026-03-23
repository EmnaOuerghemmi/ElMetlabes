# Documentation API Metlabes

Base URL: `http://localhost:3000/api`

## 📋 Table des Matières
- [Authentication](#authentication)
- [Users](#users)
- [Categories](#categories)
- [Word Packs](#word-packs)
- [Games](#games)
- [Players](#players)

---

## 🔑 Authentication

### Inscription
**POST** `/auth/register`

**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123",
  "name": "John Doe"
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Inscription réussie",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "name": "John Doe",
      "isAdmin": false,
      "createdAt": "2026-02-16T..."
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Connexion
**POST** `/auth/login`

**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "success": true,
  "message": "Connexion réussie",
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "name": "John Doe",
      "isAdmin": false
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### Google Sign-In
**POST** `/auth/google-signin`

**Body:**
```json
{
  "googleId": "google-user-id",
  "email": "user@gmail.com",
  "name": "John Doe"
}
```

### Déconnexion
**POST** `/auth/logout`

**Headers:** `Authorization: Bearer {token}`

### Utilisateur connecté
**GET** `/auth/me`

**Headers:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "isAdmin": false,
    "players": [...]
  }
}
```

---

## 👥 Users

### Liste des utilisateurs (Admin)
**GET** `/users`

**Headers:** `Authorization: Bearer {admin-token}`

**Response (200):**
```json
{
  "success": true,
  "count": 10,
  "data": [...]
}
```

### Détails utilisateur
**GET** `/users/:id`

**Headers:** `Authorization: Bearer {token}`

### Modifier utilisateur
**PUT** `/users/:id`

**Headers:** `Authorization: Bearer {token}`

**Body:**
```json
{
  "name": "New Name",
  "email": "newemail@example.com",
  "password": "newpassword"
}
```

### Supprimer utilisateur (Admin)
**DELETE** `/users/:id`

**Headers:** `Authorization: Bearer {admin-token}`

---

## 📁 Categories

### Liste des catégories
**GET** `/categories`

**Response (200):**
```json
{
  "success": true,
  "count": 6,
  "data": [
    {
      "id": "uuid",
      "name": "Animaux",
      "icon": "pets",
      "wordCount": 66,
      "isActive": true,
      "wordPacks": [...]
    }
  ]
}
```

### Détails catégorie
**GET** `/categories/:id`

### Créer catégorie (Admin)
**POST** `/categories`

**Headers:** `Authorization: Bearer {admin-token}`

**Body:**
```json
{
  "name": "Nouvelle Catégorie",
  "icon": "category_icon",
  "isActive": true
}
```

### Modifier catégorie (Admin)
**PUT** `/categories/:id`

**Headers:** `Authorization: Bearer {admin-token}`

### Supprimer catégorie (Admin)
**DELETE** `/categories/:id`

**Headers:** `Authorization: Bearer {admin-token}`

---

## 📦 Word Packs

### Liste des packs
**GET** `/wordpacks?categoryId={uuid}&language={fr|en}`

**Query Parameters:**
- `categoryId` (optional): Filtrer par catégorie
- `language` (optional): Filtrer par langue

**Response (200):**
```json
{
  "success": true,
  "count": 2,
  "data": [
    {
      "id": "uuid",
      "categoryId": "uuid",
      "language": "fr",
      "words": ["chat", "chien", "lion", ...],
      "difficulty": "easy",
      "category": {...}
    }
  ]
}
```

### Packs par catégorie
**GET** `/wordpacks/category/:categoryId`

### Détails pack
**GET** `/wordpacks/:id`

### Créer pack (Admin)
**POST** `/wordpacks`

**Headers:** `Authorization: Bearer {admin-token}`

**Body:**
```json
{
  "categoryId": "uuid",
  "language": "fr",
  "words": ["mot1", "mot2", "mot3", ...], // min 20
  "difficulty": "medium"
}
```

### Modifier pack (Admin)
**PUT** `/wordpacks/:id`

**Headers:** `Authorization: Bearer {admin-token}`

### Supprimer pack (Admin)
**DELETE** `/wordpacks/:id`

**Headers:** `Authorization: Bearer {admin-token}`

---

## 🎮 Games

### Créer une partie
**POST** `/games/create`

**Headers:** `Authorization: Bearer {token}`

**Body:**
```json
{
  "categoryId": "uuid",
  "language": "fr",
  "maxRounds": 3,
  "playerNames": ["Alice", "Bob", "Charlie", "David"]
}
```

**Response (201):**
```json
{
  "success": true,
  "message": "Partie créée avec succès",
  "data": {
    "id": "game-uuid",
    "hostUserId": "uuid",
    "categoryId": "uuid",
    "language": "fr",
    "players": [
      {
        "playerId": null,
        "name": "Alice",
        "word": null,
        "isMetlabes": false,
        "score": 0,
        "isEliminated": false
      }
    ],
    "currentRound": 0,
    "maxRounds": 3,
    "gameState": "waiting"
  }
}
```

### Détails d'une partie
**GET** `/games/:id`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "id": "uuid",
    "gameState": "playing",
    "currentRound": 1,
    "players": [...],
    "questions": [...],
    "votes": [...],
    "host": {...},
    "category": {...}
  }
}
```

### Démarrer la partie
**PUT** `/games/:id/start`

**Headers:** `Authorization: Bearer {token}` (doit être l'hôte)

**Response (200):**
```json
{
  "success": true,
  "message": "Partie démarrée",
  "data": {
    "id": "uuid",
    "gameState": "playing",
    "currentRound": 1,
    "players": [
      {
        "name": "Alice",
        "word": "chat",
        "isMetlabes": false,
        "score": 0
      },
      {
        "name": "Bob",
        "word": "chat",
        "isMetlabes": true,
        "score": 0
      }
    ]
  }
}
```

### Ajouter une question
**PUT** `/games/:id/question`

**Body:**
```json
{
  "askerName": "Alice",
  "targetName": "Bob",
  "question": "Est-ce que ton mot a 4 pattes?"
}
```

### Ajouter un vote
**PUT** `/games/:id/vote`

**Body:**
```json
{
  "voterName": "Alice",
  "votedPlayerName": "Bob"
}
```

### Passer au round suivant
**PUT** `/games/:id/next-round`

**Headers:** `Authorization: Bearer {token}` (doit être l'hôte)

**Response (200):**
```json
{
  "success": true,
  "message": "Round suivant",
  "data": {
    "currentRound": 2,
    "gameState": "playing",
    "players": [...]
  }
}
```

### Terminer la partie
**PUT** `/games/:id/finish`

**Headers:** `Authorization: Bearer {token}` (doit être l'hôte)

**Response (200):**
```json
{
  "success": true,
  "message": "Partie terminée",
  "data": {
    "game": {...},
    "winner": {
      "name": "Alice",
      "score": 30
    }
  }
}
```

### Historique des parties d'un utilisateur
**GET** `/games/user/:userId`

### Supprimer une partie
**DELETE** `/games/:id`

**Headers:** `Authorization: Bearer {token}` (hôte ou admin)

---

## 🏆 Players

### Statistiques d'un joueur
**GET** `/players/:id/stats`

**Response (200):**
```json
{
  "success": true,
  "data": {
    "player": {
      "id": "uuid",
      "name": "Alice",
      "gamesPlayed": 25,
      "gamesWon": 10,
      "totalScore": 450
    },
    "stats": {
      "winRate": 40.00,
      "avgScore": 18.00
    }
  }
}
```

### Classement (Leaderboard)
**GET** `/players/leaderboard?limit=10`

**Query Parameters:**
- `limit` (optional, default: 10): Nombre de joueurs

**Response (200):**
```json
{
  "success": true,
  "count": 10,
  "data": [
    {
      "rank": 1,
      "player": {
        "id": "uuid",
        "name": "Alice",
        "gamesPlayed": 25,
        "gamesWon": 15,
        "totalScore": 500
      },
      "winRate": "60.00",
      "avgScore": "20.00"
    }
  ]
}
```

### Créer un joueur invité
**POST** `/players`

**Body:**
```json
{
  "name": "Guest Player"
}
```

---

## ⚠️ Codes d'erreur

### 400 - Bad Request
```json
{
  "success": false,
  "message": "Validation error",
  "errors": [...]
}
```

### 401 - Unauthorized
```json
{
  "success": false,
  "message": "Accès refusé. Token manquant."
}
```

### 403 - Forbidden
```json
{
  "success": false,
  "message": "Accès refusé. Droits administrateur requis."
}
```

### 404 - Not Found
```json
{
  "success": false,
  "message": "Ressource non trouvée"
}
```

### 500 - Server Error
```json
{
  "success": false,
  "message": "Erreur serveur interne"
}
```

---

## 🔒 Headers d'authentification

Pour les routes protégées, ajouter le header:
```
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

Le token est obtenu lors de la connexion ou l'inscription.

---

## 📝 Notes

- Tous les IDs sont des UUIDs v4
- Les timestamps sont au format ISO 8601
- Les réponses sont toujours en JSON
- Le CORS est configuré pour accepter toutes les origines en développement
