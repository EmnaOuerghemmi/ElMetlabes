# Guide PostgreSQL - Windows 🐘

## Installation de PostgreSQL

### Méthode 1 : Installateur officiel

1. **Télécharger PostgreSQL**
   - Aller sur https://www.postgresql.org/download/windows/
   - Télécharger l'installateur (version 12 ou supérieure)

2. **Installation**
   - Lancer l'installateur
   - Choisir un mot de passe pour l'utilisateur `postgres`
   - Port par défaut : `5432`
   - Locale : `French, France` ou `English, United States`

3. **Vérifier l'installation**
```powershell
psql --version
```

### Méthode 2 : Via Chocolatey

```powershell
# Installer Chocolatey si nécessaire
# Puis installer PostgreSQL
choco install postgresql
```

## Configuration de la base de données

### 1. Se connecter à PostgreSQL

```powershell
# Via psql (SQL Shell)
psql -U postgres

# Ou depuis PowerShell
& "C:\Program Files\PostgreSQL\{version}\bin\psql.exe" -U postgres
```

### 2. Créer la base de données

```sql
-- Créer la base de données Metlabes
CREATE DATABASE metlabes_db;

-- Vérifier
\l

-- Se connecter à la base
\c metlabes_db

-- Quitter
\q
```

### 3. Créer un utilisateur dédié (optionnel)

```sql
-- Créer un utilisateur
CREATE USER metlabes_user WITH PASSWORD 'metlabes_password';

-- Donner les droits
GRANT ALL PRIVILEGES ON DATABASE metlabes_db TO metlabes_user;
```

## Configuration du fichier .env

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=metlabes_db
DB_USER=postgres
DB_PASSWORD=votre_mot_de_passe_postgres
```

Ou si utilisateur dédié :
```env
DB_USER=metlabes_user
DB_PASSWORD=metlabes_password
```

## Commandes utiles PostgreSQL

### Gestion du service

```powershell
# Démarrer PostgreSQL
Start-Service postgresql-x64-{version}

# Arrêter PostgreSQL
Stop-Service postgresql-x64-{version}

# État du service
Get-Service postgresql*
```

### Via pgAdmin (Interface graphique)

1. Ouvrir pgAdmin 4 (installé avec PostgreSQL)
2. Se connecter avec le mot de passe postgres
3. Clic droit sur "Databases" → "Create" → "Database"
4. Nom : `metlabes_db`
5. Save

### Commandes SQL utiles

```sql
-- Lister les bases de données
\l

-- Lister les tables
\dt

-- Décrire une table
\d nom_table

-- Lister les utilisateurs
\du

-- Voir la connexion actuelle
\conninfo

-- Supprimer la base (ATTENTION!)
DROP DATABASE metlabes_db;

-- Recréer la base
CREATE DATABASE metlabes_db;
```

## Résolution des problèmes courants

### Erreur : "Connection refused"

```powershell
# Vérifier que PostgreSQL est démarré
Get-Service postgresql*

# Démarrer si nécessaire
Start-Service postgresql-x64-{version}
```

### Erreur : "Password authentication failed"

1. Vérifier le mot de passe dans `.env`
2. Réinitialiser le mot de passe si nécessaire :

```sql
ALTER USER postgres WITH PASSWORD 'nouveau_mot_de_passe';
```

### Erreur : "Database does not exist"

```powershell
# Se connecter à PostgreSQL
psql -U postgres

# Créer la base
CREATE DATABASE metlabes_db;
```

### Port 5432 déjà utilisé

```powershell
# Trouver le processus qui utilise le port
netstat -ano | findstr :5432

# Tuer le processus (remplacer PID)
taskkill /PID {PID} /F
```

## Réinitialiser complètement la base

```powershell
# 1. Se connecter à PostgreSQL
psql -U postgres

# 2. Déconnecter tous les utilisateurs
SELECT pg_terminate_backend(pid)
FROM pg_stat_activity
WHERE datname = 'metlabes_db';

# 3. Supprimer la base
DROP DATABASE metlabes_db;

# 4. Recréer la base
CREATE DATABASE metlabes_db;

# 5. Quitter
\q
```

Puis relancer l'application Node.js qui va recréer les tables et seeder les données.

## Sauvegarder et restaurer

### Sauvegarder

```powershell
# Via pg_dump
pg_dump -U postgres -d metlabes_db -f backup.sql

# Ou avec un format personnalisé
pg_dump -U postgres -d metlabes_db -Fc -f backup.dump
```

### Restaurer

```powershell
# Depuis un fichier SQL
psql -U postgres -d metlabes_db -f backup.sql

# Depuis un dump
pg_restore -U postgres -d metlabes_db backup.dump
```

## Outils recommandés

1. **pgAdmin 4** - Interface graphique officielle
2. **DBeaver** - Client SQL universel
3. **Azure Data Studio** - Client Microsoft multi-plateforme
4. **TablePlus** - Client élégant (freemium)

## Accès distant (optionnel)

Pour autoriser les connexions depuis d'autres machines :

1. Éditer `postgresql.conf` :
```
listen_addresses = '*'
```

2. Éditer `pg_hba.conf` :
```
host    all             all             0.0.0.0/0            md5
```

3. Redémarrer PostgreSQL

⚠️ **Attention** : Ne faites ceci qu'en développement local !

## Vérification finale

```powershell
# Test de connexion
psql -U postgres -d metlabes_db -c "SELECT version();"
```

Si cette commande affiche la version de PostgreSQL, tout est configuré correctement ! 🎉

---

**Prêt à lancer l'application !**
```powershell
npm run dev
```
