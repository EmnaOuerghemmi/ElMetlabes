require('dotenv').config();
const app = require('./app');
const { testConnection } = require('./src/config/db');
const { syncDatabase } = require('./src/models');
const seedData = require('./src/seeders/initialData');
const os = require('os');

const PORT = process.env.PORT || 3000;

/**
 * Récupère l'adresse IP locale du réseau principal
 */
function getLocalIpAddress() {
  const interfaces = os.networkInterfaces();
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      // Ignorer les adresses IPv6, loopback et les interfaces virtuelles
      if (iface.family === 'IPv4' && !iface.internal && !name.includes('VMware') && !name.includes('vEthernet')) {
        // Prioriser les adresses WiFi/Ethernet (192.168.x.x, 10.x.x.x)
        if (iface.address.startsWith('192.168.') || iface.address.startsWith('10.')) {
          return iface.address;
        }
      }
    }
  }
  
  // Fallback: retourner la première adresse IPv4 non interne trouvée
  for (const name of Object.keys(interfaces)) {
    for (const iface of interfaces[name]) {
      if (iface.family === 'IPv4' && !iface.internal) {
        return iface.address;
      }
    }
  }
  
  return 'localhost';
}

/**
 * Initialisation du serveur
 */
const startServer = async () => {
  try {
    console.log('\n🎮 ========================================');
    console.log('   METLABES GAME SERVER');
    console.log('========================================\n');

    // 1. Tester la connexion à la base de données
    console.log('📊 Connexion à la base de données...');
    await testConnection();
    console.log('✅ Base de données connectée\n');

    // 2. Synchroniser les modèles avec la base de données
    console.log('🔄 Synchronisation des modèles...');
    await syncDatabase(false); // false = ne pas supprimer les données existantes
    console.log('✅ Modèles synchronisés\n');

    // 3. Vérifier si on doit populer la base de données
    const { User } = require('./src/models');
    const userCount = await User.count();
    
    if (userCount === 0) {
      console.log('📦 Base de données vide, lancement du seeding...');
      await seedData();
      console.log('✅ Données initiales insérées\n');
    } else {
      console.log('✅ Base de données déjà initialisée\n');
    }

    // Récupérer l'adresse IP locale
    const localIp = getLocalIpAddress();
    
    // 4. Démarrer le serveur sur toutes les interfaces
    app.listen(PORT, '0.0.0.0', () => {
      console.log('🚀 ========================================');
      console.log(`🎮 Serveur Metlabes démarré avec succès!`);
      console.log(`📡 Port: ${PORT}`);
      console.log(`🌍 Environnement: ${process.env.NODE_ENV || 'development'}`);
      console.log('\n📱 Points d\'accès:');
      console.log(`   → Local: http://localhost:${PORT}`);
      if (localIp !== 'localhost') {
        console.log(`   → Réseau: http://${localIp}:${PORT}`);
      }
      console.log('\n⚙️  Configuration CORS:');
      console.log(`   → ${process.env.CORS_ORIGIN || '*'}`);
      console.log('\n📋 API Endpoints disponibles:');
      console.log(`   → GET  /                - Informations API`);
      console.log(`   → POST /api/auth/login  - Authentification`);
      console.log(`   → POST /api/auth/register - Inscription`);
      console.log(`   → GET  /api/users       - Liste des utilisateurs`);
      console.log(`   → GET  /api/categories  - Liste des catégories`);
      console.log(`   → GET  /api/wordpacks   - Packs de mots`);
      console.log(`   → POST /api/games       - Créer une partie`);
      console.log(`   → POST /api/players     - Gérer les joueurs`);
      console.log('\n💡 Pour les appareils mobiles:');
      console.log(`   → Utilisez l'adresse: http://${localIp !== 'localhost' ? localIp : 'VOTRE_IP'}:${PORT}`);
      console.log(`   → Assurez-vous que votre téléphone est sur le même réseau WiFi`);
      console.log('🎯 ========================================\n');
    });

  } catch (error) {
    console.error('\n❌ Erreur lors du démarrage du serveur:');
    console.error('   →', error.message);
    if (error.code === 'ECONNREFUSED') {
      console.error('\n💡 Vérifiez que PostgreSQL est en cours d\'exécution');
      console.error('   → sudo service postgresql start (Linux)');
      console.error('   → net start postgresql (Windows)');
    }
    process.exit(1);
  }
};

// Gestion de l'arrêt gracieux
process.on('SIGINT', () => {
  console.log('\n👋 Arrêt du serveur...');
  process.exit(0);
});

process.on('SIGTERM', () => {
  console.log('\n👋 Arrêt du serveur...');
  process.exit(0);
});

// Gestion des erreurs non capturées
process.on('uncaughtException', (error) => {
  console.error('\n💥 Erreur non capturée:');
  console.error(error);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('\n💥 Promesse rejetée non gérée:');
  console.error(reason);
  process.exit(1);
});

// Démarrer le serveur
startServer();