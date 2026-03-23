# Migrations Base de Données 📝

Ce dossier contient les scripts de migration SQL pour la base de données PostgreSQL.

## Comment appliquer une migration

### Option 1: Via psql (ligne de commande)

```bash
# Se connecter à la base de données
psql -U votre_utilisateur -d metlabes_db

# Exécuter le script
\i migrations/add_wordPackId_to_games.sql
```

### Option 2: Via pgAdmin ou client PostgreSQL

1. Ouvrir pgAdmin
2. Se connecter à votre base de données `metlabes_db`
3. Ouvrir l'éditeur de requêtes (Query Tool)
4. Copier-coller le contenu du fichier de migration
5. Exécuter la requête

### Option 3: Via Sequelize (recommandé pour développement)

Le modèle Game a été mis à jour avec le nouveau champ `wordPackId`. Sequelize peut synchroniser automatiquement les changements :

```javascript
// Dans server.js ou lors du démarrage
const { syncDatabase } = require('./src/models');

// Utiliser alter: true pour ajouter les colonnes manquantes sans perdre les données
await syncDatabase(false); // false = ne pas supprimer les données
```

**Alternative automatique:**
Si vous utilisez `{ alter: true }` dans la configuration Sequelize :

```javascript
await sequelize.sync({ alter: true });
```

Cela détectera automatiquement les différences entre les modèles et la base de données, et appliquera les changements nécessaires.

## Migrations disponibles

### add_wordPackId_to_games.sql
**Date:** 2026-03-01  
**Description:** Ajoute le champ `wordPackId` à la table `games` pour tracker quel pack de mots a été utilisé dans chaque partie.

**Ce qu'elle fait:**
- Ajoute la colonne `wordPackId` (UUID, nullable)
- Crée la contrainte de clé étrangère vers `wordpacks`
- Crée un index pour optimiser les requêtes statistiques
- Les parties existantes auront `wordPackId = NULL`
- Les nouvelles parties auront automatiquement le pack enregistré

**Impact:**
- ✅ Permet de tracker les packs les plus utilisés dans les statistiques admin
- ✅ Aucune perte de données (parties existantes conservées)
- ✅ Les nouvelles parties enregistreront automatiquement le pack

## Ordre d'application

Les migrations doivent être appliquées dans l'ordre chronologique :

1. ✅ `add_wordPackId_to_games.sql` (2026-03-01)

## Rollback (annulation)

Si vous devez annuler la migration `add_wordPackId_to_games.sql` :

```sql
-- Supprimer l'index
DROP INDEX IF EXISTS "games_wordPackId_idx";

-- Supprimer la contrainte de clé étrangère
ALTER TABLE games DROP CONSTRAINT IF EXISTS "games_wordPackId_fkey";

-- Supprimer la colonne
ALTER TABLE games DROP COLUMN IF EXISTS "wordPackId";
```

⚠️ **Attention:** Annuler une migration peut entraîner une perte de données si elle a déjà été utilisée en production.

## Vérification

Après avoir appliqué une migration, vérifiez que tout fonctionne :

```sql
-- Vérifier que la colonne existe
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'games' AND column_name = 'wordPackId';

-- Vérifier les contraintes
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name = 'games';

-- Tester une requête de statistiques
SELECT 
  wp.language,
  wp.difficulty,
  c.name as category_name,
  COUNT(g.id) as usage_count
FROM games g
JOIN wordpacks wp ON g."wordPackId" = wp.id
JOIN categories c ON wp."categoryId" = c.id
WHERE g."wordPackId" IS NOT NULL
GROUP BY wp.language, wp.difficulty, c.name
ORDER BY usage_count DESC;
```

## Notes importantes

- ⚠️ **Toujours faire une sauvegarde avant d'appliquer une migration**
- 📝 Les migrations sont irréversibles par défaut (sauf rollback manuel)
- 🔒 En production, tester d'abord sur un environnement de staging
- 📊 Les parties existantes auront `wordPackId = NULL` (normal)
- ✅ Les nouvelles parties créées après cette migration auront automatiquement le pack enregistré

## Sauvegarde de la base de données

Avant d'appliquer une migration en production :

```bash
# Créer une sauvegarde complète
pg_dump -U votre_utilisateur -d metlabes_db > backup_$(date +%Y%m%d_%H%M%S).sql

# Créer une sauvegarde de la table games uniquement
pg_dump -U votre_utilisateur -d metlabes_db -t games > backup_games_$(date +%Y%m%d_%H%M%S).sql
```

## Aide

Si vous rencontrez des problèmes :

1. Vérifiez que PostgreSQL est en cours d'exécution
2. Vérifiez vos permissions sur la base de données
3. Consultez les logs d'erreur PostgreSQL
4. Assurez-vous que toutes les tables référencées existent (wordpacks, categories)

Pour plus d'informations, consultez [DATABASE_SCHEMA.md](../DATABASE_SCHEMA.md).
