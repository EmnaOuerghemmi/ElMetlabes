/**
 * Script de test rapide pour vérifier la configuration
 * Usage: node test-setup.js
 */

require('dotenv').config();
const { sequelize } = require('./src/config/db');

const testSetup = async () => {
  console.log('🧪 Test de configuration Metlabes Backend\n');
  
  try {
    // Test 1: Variables d'environnement
    console.log('1️⃣ Vérification des variables d\'environnement...');
    const requiredEnvVars = ['DB_HOST', 'DB_PORT', 'DB_NAME', 'DB_USER', 'DB_PASSWORD', 'JWT_SECRET'];
    const missingVars = requiredEnvVars.filter(varName => !process.env[varName]);
    
    if (missingVars.length > 0) {
      console.log('❌ Variables manquantes:', missingVars.join(', '));
      console.log('💡 Astuce: Vérifiez votre fichier .env\n');
    } else {
      console.log('✅ Toutes les variables d\'environnement sont définies\n');
    }

    // Test 2: Connexion PostgreSQL
    console.log('2️⃣ Test de connexion PostgreSQL...');
    console.log(`   Host: ${process.env.DB_HOST}:${process.env.DB_PORT}`);
    console.log(`   Database: ${process.env.DB_NAME}`);
    console.log(`   User: ${process.env.DB_USER}\n`);
    
    await sequelize.authenticate();
    console.log('✅ Connexion PostgreSQL réussie\n');

    // Test 3: Modèles
    console.log('3️⃣ Chargement des modèles...');
    const { User, Player, Category, WordPack, Game } = require('./src/models');
    console.log('✅ Tous les modèles sont chargés\n');

    // Test 4: Tables
    console.log('4️⃣ Vérification des tables...');
    const [results] = await sequelize.query(`
      SELECT table_name 
      FROM information_schema.tables 
      WHERE table_schema = 'public'
      ORDER BY table_name;
    `);
    
    if (results.length === 0) {
      console.log('⚠️  Aucune table trouvée');
      console.log('💡 Astuce: Lancez "npm run dev" pour créer les tables\n');
    } else {
      console.log('✅ Tables trouvées:');
      results.forEach(row => console.log(`   - ${row.table_name}`));
      console.log('');
    }

    // Test 5: Données
    console.log('5️⃣ Vérification des données...');
    const userCount = await User.count();
    const categoryCount = await Category.count();
    const wordPackCount = await WordPack.count();
    
    console.log(`   Users: ${userCount}`);
    console.log(`   Categories: ${categoryCount}`);
    console.log(`   Word Packs: ${wordPackCount}`);
    
    if (userCount === 0) {
      console.log('\n⚠️  Base de données vide');
      console.log('💡 Astuce: Les données seront créées au premier lancement\n');
    } else {
      console.log('\n✅ Base de données initialisée\n');
    }

    // Test 6: Compte admin
    if (userCount > 0) {
      console.log('6️⃣ Vérification du compte admin...');
      const admin = await User.findOne({ where: { isAdmin: true } });
      if (admin) {
        console.log('✅ Compte admin trouvé');
        console.log(`   Email: ${admin.email}`);
        console.log(`   Name: ${admin.name}\n`);
      } else {
        console.log('❌ Aucun compte admin trouvé\n');
      }
    }

    // Résumé final
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('✨ Configuration vérifiée avec succès!');
    console.log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    console.log('\n🚀 Prêt à démarrer le serveur:');
    console.log('   npm run dev\n');

  } catch (error) {
    console.log('\n❌ ERREUR:', error.message);
    
    if (error.message.includes('connect')) {
      console.log('\n💡 Solutions possibles:');
      console.log('   1. Vérifiez que PostgreSQL est démarré');
      console.log('   2. Vérifiez les identifiants dans .env');
      console.log('   3. Vérifiez que la base de données existe');
      console.log('   4. Consultez POSTGRES_SETUP.md pour plus d\'aide\n');
    }
    
    process.exit(1);
  } finally {
    await sequelize.close();
  }
};

// Lancer le test
testSetup();
