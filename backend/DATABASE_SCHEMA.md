# Structure de la Base de Données 🗄️

## Schéma PostgreSQL

### Table: `users`

| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PRIMARY KEY | Identifiant unique |
| email | VARCHAR | UNIQUE, NOT NULL | Email de l'utilisateur |
| password | VARCHAR | NULLABLE | Mot de passe hashé (null pour Google) |
| name | VARCHAR | NOT NULL | Nom complet |
| isAdmin | BOOLEAN | DEFAULT false | Rôle administrateur |
| googleId | VARCHAR | UNIQUE, NULLABLE | ID Google pour OAuth |
| createdAt | TIMESTAMP | NOT NULL | Date de création |
| updatedAt | TIMESTAMP | NOT NULL | Date de modification |

**Index:**
- `users_email_unique` sur `email`
- `users_googleId_unique` sur `googleId`

---

### Table: `players`

| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PRIMARY KEY | Identifiant unique |
| userId | UUID | FOREIGN KEY → users(id), NULLABLE | Référence utilisateur (null si invité) |
| name | VARCHAR | NOT NULL | Nom du joueur |
| gamesPlayed | INTEGER | DEFAULT 0 | Nombre de parties jouées |
| gamesWon | INTEGER | DEFAULT 0 | Nombre de parties gagnées |
| totalScore | INTEGER | DEFAULT 0 | Score total accumulé |
| createdAt | TIMESTAMP | NOT NULL | Date de création |
| updatedAt | TIMESTAMP | NOT NULL | Date de modification |

**Relations:**
- `players.userId` → `users.id` (SET NULL on delete)

---

### Table: `categories`

| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PRIMARY KEY | Identifiant unique |
| name | VARCHAR | UNIQUE, NOT NULL | Nom de la catégorie |
| icon | VARCHAR | NOT NULL | Nom de l'icône Material |
| wordCount | INTEGER | DEFAULT 0 | Nombre total de mots |
| isActive | BOOLEAN | DEFAULT true | Catégorie active/inactive |
| createdAt | TIMESTAMP | NOT NULL | Date de création |
| updatedAt | TIMESTAMP | NOT NULL | Date de modification |

**Index:**
- `categories_name_unique` sur `name`

**Exemples de données:**
- Animaux (pets)
- Pays (public)
- Métiers (work)
- Sports (sports_soccer)
- Nourriture (restaurant)
- Technologie (computer)

---

### Table: `wordpacks`

| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PRIMARY KEY | Identifiant unique |
| categoryId | UUID | FOREIGN KEY → categories(id), NOT NULL | Référence catégorie |
| language | ENUM | 'fr' ou 'en', DEFAULT 'fr' | Langue du pack |
| words | TEXT[] | NOT NULL, min 20 éléments | Array de mots |
| difficulty | ENUM | 'easy', 'medium', 'hard' | Niveau de difficulté |
| createdAt | TIMESTAMP | NOT NULL | Date de création |
| updatedAt | TIMESTAMP | NOT NULL | Date de modification |

**Relations:**
- `wordpacks.categoryId` → `categories.id` (CASCADE on delete)

**Validation:**
- `words` doit contenir au minimum 20 mots

---

### Table: `games`

| Colonne | Type | Contraintes | Description |
|---------|------|-------------|-------------|
| id | UUID | PRIMARY KEY | Identifiant unique |
| hostUserId | UUID | FOREIGN KEY → users(id), NOT NULL | Hôte de la partie |
| categoryId | UUID | FOREIGN KEY → categories(id), NOT NULL | Catégorie du jeu |
| wordPackId | UUID | FOREIGN KEY → wordpacks(id), NULLABLE | Pack de mots utilisé |
| language | ENUM | 'fr' ou 'en', DEFAULT 'fr' | Langue de la partie |
| players | JSONB | NOT NULL, DEFAULT [] | Array d'objets joueurs |
| currentRound | INTEGER | DEFAULT 0, min 0 | Round actuel |
| maxRounds | INTEGER | DEFAULT 3, min 1 | Nombre de rounds max |
| gameState | ENUM | 'waiting', 'playing', 'voting', 'finished' | État de la partie |
| questions | JSONB | NOT NULL, DEFAULT [] | Array de questions |
| votes | JSONB | NOT NULL, DEFAULT [] | Array de votes |
| winnerId | UUID | FOREIGN KEY → players(id), NULLABLE | Gagnant de la partie |
| finishedAt | TIMESTAMP | NULLABLE | Date de fin de partie |
| createdAt | TIMESTAMP | NOT NULL | Date de création |
| updatedAt | TIMESTAMP | NOT NULL | Date de modification |

**Relations:**
- `games.hostUserId` → `users.id` (CASCADE on delete)
- `games.categoryId` → `categories.id` (RESTRICT on delete)
- `games.wordPackId` → `wordpacks.id` (SET NULL on delete)
- `games.winnerId` → `players.id` (SET NULL on delete)

**Structure JSONB `players`:**
```json
[
  {
    "playerId": "uuid ou null",
    "name": "Alice",
    "word": "chat",
    "isMetlabes": false,
    "score": 25,
    "isEliminated": false
  }
]
```

**Structure JSONB `questions`:**
```json
[
  {
    "round": 1,
    "askerName": "Alice",
    "targetName": "Bob",
    "question": "Est-ce que ton mot a 4 pattes?",
    "timestamp": "2026-02-16T..."
  }
]
```

**Structure JSONB `votes`:**
```json
[
  {
    "round": 1,
    "voterName": "Alice",
    "votedPlayerName": "Bob",
    "timestamp": "2026-02-16T..."
  }
]
```

---

## Relations du schéma

```
users (1) ──< (N) players
  │
  └─────< (N) games [as host]

categories (1) ──< (N) wordpacks
  │
  └────────────< (N) games

players (1) ──< (N) games [as winner]
```

## Diagramme ERD (ASCII)

```
┌─────────────┐
│    users    │
├─────────────┤
│ id (PK)     │
│ email       │
│ password    │
│ name        │
│ isAdmin     │
│ googleId    │
└──────┬──────┘
       │
       │ 1:N
       │
┌──────▼──────┐      ┌──────────────┐
│   players   │      │  categories  │
├─────────────┤      ├──────────────┤
│ id (PK)     │      │ id (PK)      │
│ userId (FK) │      │ name         │
│ name        │      │ icon         │
│ gamesPlayed │      │ wordCount    │
│ gamesWon    │      │ isActive     │
│ totalScore  │      └──────┬───────┘
└──────┬──────┘             │
       │                    │ 1:N
       │ winnerId           │
       │                    │
       │           ┌────────▼────────┐
       │           │   wordpacks     │
       │           ├─────────────────┤
       │           │ id (PK)         │
       │           │ categoryId (FK) │
       │           │ language        │
       │           │ words[]         │
       │           │ difficulty      │
       │           └─────────────────┘
       │
       │
┌──────▼──────────┐
│     games       │
├─────────────────┤
│ id (PK)         │
│ hostUserId (FK) │───┐
│ categoryId (FK) │───┤
│ winnerId (FK)   │───┘
│ language        │
│ players (JSON)  │
│ currentRound    │
│ maxRounds       │
│ gameState       │
│ questions (JSON)│
│ votes (JSON)    │
│ finishedAt      │
└─────────────────┘
```

## Requêtes SQL utiles

### Statistiques globales
```sql
SELECT 
  (SELECT COUNT(*) FROM users) as total_users,
  (SELECT COUNT(*) FROM players) as total_players,
  (SELECT COUNT(*) FROM categories) as total_categories,
  (SELECT COUNT(*) FROM wordpacks) as total_wordpacks,
  (SELECT COUNT(*) FROM games) as total_games;
```

### Top 10 joueurs
```sql
SELECT 
  name, 
  "gamesPlayed", 
  "gamesWon",
  "totalScore",
  ROUND(("gamesWon"::decimal / NULLIF("gamesPlayed", 0)) * 100, 2) as win_rate
FROM players
WHERE "gamesPlayed" > 0
ORDER BY "totalScore" DESC, "gamesWon" DESC
LIMIT 10;
```

### Catégories avec nombre de packs
```sql
SELECT 
  c.name,
  c.icon,
  COUNT(w.id) as pack_count,
  c."wordCount"
FROM categories c
LEFT JOIN wordpacks w ON w."categoryId" = c.id
GROUP BY c.id
ORDER BY c.name;
```

### Parties récentes
```sql
SELECT 
  g.id,
  u.name as host_name,
  c.name as category_name,
  g."gameState",
  g."currentRound",
  g."createdAt"
FROM games g
JOIN users u ON u.id = g."hostUserId"
JOIN categories c ON c.id = g."categoryId"
ORDER BY g."createdAt" DESC
LIMIT 20;
```

## Maintenance

### Réinitialiser les séquences (si nécessaire)
```sql
-- Après un import manuel, synchroniser les séquences
-- (Pas nécessaire avec UUID)
```

### Nettoyer les parties anciennes
```sql
-- Supprimer les parties de plus de 30 jours
DELETE FROM games 
WHERE "finishedAt" IS NOT NULL 
  AND "finishedAt" < NOW() - INTERVAL '30 days';
```

### Recalculer les stats joueurs
```sql
-- En cas de désynchronisation
UPDATE players p
SET 
  "gamesPlayed" = (
    SELECT COUNT(*) 
    FROM games 
    WHERE "players"::text LIKE '%' || p.name || '%'
  ),
  "gamesWon" = (
    SELECT COUNT(*) 
    FROM games 
    WHERE "winnerId" = p.id
  );
```

## Backup et Restore

### Backup complet
```bash
pg_dump -U postgres -d metlabes_db -Fc -f metlabes_backup_$(date +%Y%m%d).dump
```

### Restore
```bash
pg_restore -U postgres -d metlabes_db -c metlabes_backup.dump
```

### Backup des données uniquement
```bash
pg_dump -U postgres -d metlabes_db --data-only -f data_backup.sql
```

## Performance

### Index recommandés
```sql
-- Index sur les colonnes fréquemment recherchées
CREATE INDEX idx_games_state ON games("gameState");
CREATE INDEX idx_games_host ON games("hostUserId");
CREATE INDEX idx_players_user ON players("userId");
CREATE INDEX idx_wordpacks_category ON wordpacks("categoryId");
CREATE INDEX idx_wordpacks_language ON wordpacks(language);
```

Ces index sont créés automatiquement par Sequelize lors de la synchronisation.
