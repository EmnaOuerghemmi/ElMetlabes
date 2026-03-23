# 🔐 Configuration Google Sign-In pour Metlabes

## État actuel
✅ **Backend** : Prêt et fonctionnel  
⚠️ **Frontend** : Désactivé temporairement (Client ID manquant)

## Pourquoi c'est désactivé ?
Le bouton Google Sign-In nécessite un **Client ID OAuth 2.0** valide depuis Google Cloud Console. Sans cela, vous aurez l'erreur : `Error 401: invalid_client`.

---

## 📋 Configuration complète (Pour activer Google Sign-In)

### Étape 1 : Créer un projet Google Cloud

1. Allez sur **Google Cloud Console** : https://console.cloud.google.com/
2. Créez un nouveau projet ou sélectionnez un existant
3. Notez votre **Project ID**

### Étape 2 : Activer l'API Google+

1. Menu ☰ > **APIs & Services** > **Library**
2. Cherchez "Google+ API"
3. Cliquez sur **ENABLE**

### Étape 3 : Créer un OAuth 2.0 Client ID

1. Menu ☰ > **APIs & Services** > **Credentials**
2. Cliquez sur **+ CREATE CREDENTIALS** > **OAuth client ID**
3. Si demandé, configurez l'écran de consentement OAuth :
   - User Type : **External**
   - App name : `Metlabes`
   - User support email : votre email
   - Developer contact : votre email
   - Cliquez **SAVE AND CONTINUE** pour chaque étape

4. Créez le Client ID Web :
   - Application type : **Web application**
   - Name : `Metlabes Web Client`
   
   - **Authorized JavaScript origins** :
     ```
     http://localhost
     http://localhost:8080
     http://localhost:3000
     https://votre-domaine.com (pour production)
     ```
   
   - **Authorized redirect URIs** :
     ```
     http://localhost/auth/callback
     http://localhost:8080/auth/callback
     http://localhost:3000/auth/callback
     https://votre-domaine.com/auth/callback (pour production)
     ```

5. Cliquez sur **CREATE**
6. **Copiez le Client ID** (format : `XXXXX.apps.googleusercontent.com`)

### Étape 4 : Configurer le Frontend

1. Ouvrez le fichier : `lib/providers/auth_provider.dart`

2. Remplacez cette ligne (ligne ~13) :
   ```dart
   clientId: kIsWeb 
       ? null  // Désactivé temporairement
       : null,
   ```
   
   Par :
   ```dart
   clientId: kIsWeb 
       ? 'VOTRE_CLIENT_ID_ICI.apps.googleusercontent.com'
       : null,
   ```

3. Ouvrez `lib/screens/login_screen.dart` (ligne ~349) et `register_screen.dart` (ligne ~433)

4. Remplacez :
   ```dart
   onPressed: null, // Désactivé
   ```
   
   Par :
   ```dart
   onPressed: _isLoading ? null : _handleGoogleSignIn,
   ```

### Étape 5 : Testez !

```bash
cd E:\projetMobile\Metlabes\metlabes_game
flutter run -d chrome
```

Cliquez sur "Continuer avec Google" et vérifiez que la fenêtre popup s'ouvre correctement.

---

## 🛡️ Sécurité

### ⚠️ NE PAS commiter le Client ID
Le Client ID peut être public MAIS il doit être restreint par :
- Les origines JavaScript autorisées
- Les URIs de redirection autorisées

### Pour la production :
1. Utilisez des variables d'environnement
2. Créez un Client ID séparé pour production
3. Configurez les bonnes origines (votre domaine réel)

---

## 🔧 Désactiver complètement Google Sign-In

Si vous ne voulez pas utiliser Google Sign-In :

1. Commentez les boutons dans :
   - `lib/screens/login_screen.dart` (lignes 344-377)
   - `lib/screens/register_screen.dart` (lignes 428-461)

2. Ou gardez l'état actuel (boutons désactivés mais visibles)

---

## 📝 Notes sur le Backend

Le backend est déjà configuré avec l'endpoint :
- **Route** : `POST /api/auth/google-signin`
- **Paramètres** : `{ googleToken, email, name }`
- **Localisation** : `backend/src/controllers/authController.js` (ligne 123)

Aucune modification backend n'est nécessaire !

---

## 🆘 Dépannage

### Erreur : "popup_closed"
- L'utilisateur a fermé la popup
- Ou le Client ID est invalide

### Erreur : "invalid_client"
- Client ID incorrect ou inexistant
- Vérifiez que vous utilisez un Client ID **Web**, pas Android/iOS

### Erreur : "redirect_uri_mismatch"
- L'URI de redirection n'est pas autorisée
- Ajoutez toutes vos URLs de développement dans Google Cloud Console

### La popup ne s'ouvre pas
- Vérifiez que les popups sont autorisées dans votre navigateur
- Testez dans un navigateur différent (Chrome recommandé)
