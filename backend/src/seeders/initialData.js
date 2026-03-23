const { User, Player, Category, WordPack } = require('../models');

/**
 * Données initiales pour la base de données
 */
const seedData = async () => {
  try {
    console.log('🌱 Début du seeding...');

    // 1. Créer le compte admin
    console.log('👤 Création du compte admin...');
    const admin = await User.create({
      email: 'emna.ouerghemmi@esprit.tn',
      password: 'Admin123?',
      name: 'Emna Ouerghemmi',
      isAdmin: true
    });

    // Créer le profil joueur pour l'admin
    await Player.create({
      userId: admin.id,
      name: admin.name
    });

    console.log('✅ Compte admin créé');

    // 2. Créer les catégories
    console.log('📁 Création des catégories...');
    const categories = await Category.bulkCreate([
      { name: 'Animaux', icon: 'pets', isActive: true },
      { name: 'Pays', icon: 'public', isActive: true },
      { name: 'Métiers', icon: 'work', isActive: true },
      { name: 'Sports', icon: 'sports_soccer', isActive: true },
      { name: 'Nourriture', icon: 'restaurant', isActive: true },
      { name: 'Technologie', icon: 'computer', isActive: true }
    ]);

    console.log(`✅ ${categories.length} catégories créées`);

    // 3. Créer les packs de mots
    console.log('📦 Création des packs de mots...');

    // Animaux
    await WordPack.bulkCreate([
      {
        categoryId: categories[0].id,
        language: 'fr',
        difficulty: 'easy',
        words: [
          'chat', 'chien', 'lion', 'tigre', 'éléphant', 'girafe', 'zèbre',
          'cheval', 'vache', 'cochon', 'mouton', 'lapin', 'souris', 'rat',
          'oiseau', 'aigle', 'hibou', 'perroquet', 'poisson', 'requin',
          'dauphin', 'baleine', 'tortue', 'serpent', 'crocodile', 'singe',
          'gorille', 'ours', 'loup', 'renard', 'cerf', 'écureuil', 'hérisson'
        ]
      },
      {
        categoryId: categories[0].id,
        language: 'en',
        difficulty: 'easy',
        words: [
          'cat', 'dog', 'lion', 'tiger', 'elephant', 'giraffe', 'zebra',
          'horse', 'cow', 'pig', 'sheep', 'rabbit', 'mouse', 'rat',
          'bird', 'eagle', 'owl', 'parrot', 'fish', 'shark',
          'dolphin', 'whale', 'turtle', 'snake', 'crocodile', 'monkey',
          'gorilla', 'bear', 'wolf', 'fox', 'deer', 'squirrel', 'hedgehog'
        ]
      }
    ]);

    // Pays
    await WordPack.bulkCreate([
      {
        categoryId: categories[1].id,
        language: 'fr',
        difficulty: 'medium',
        words: [
          'France', 'Allemagne', 'Italie', 'Espagne', 'Portugal', 'Belgique',
          'Suisse', 'Canada', 'États-Unis', 'Mexique', 'Brésil', 'Argentine',
          'Chine', 'Japon', 'Inde', 'Russie', 'Australie', 'Égypte',
          'Maroc', 'Tunisie', 'Algérie', 'Sénégal', 'Norvège', 'Suède',
          'Danemark', 'Finlande', 'Grèce', 'Turquie', 'Thaïlande', 'Vietnam',
          'Corée du Sud', 'Israël', 'Arabie Saoudite'
        ]
      },
      {
        categoryId: categories[1].id,
        language: 'en',
        difficulty: 'medium',
        words: [
          'France', 'Germany', 'Italy', 'Spain', 'Portugal', 'Belgium',
          'Switzerland', 'Canada', 'United States', 'Mexico', 'Brazil', 'Argentina',
          'China', 'Japan', 'India', 'Russia', 'Australia', 'Egypt',
          'Morocco', 'Tunisia', 'Algeria', 'Senegal', 'Norway', 'Sweden',
          'Denmark', 'Finland', 'Greece', 'Turkey', 'Thailand', 'Vietnam',
          'South Korea', 'Israel', 'Saudi Arabia'
        ]
      }
    ]);

    // Métiers
    await WordPack.bulkCreate([
      {
        categoryId: categories[2].id,
        language: 'fr',
        difficulty: 'medium',
        words: [
          'médecin', 'infirmier', 'professeur', 'avocat', 'ingénieur',
          'architecte', 'comptable', 'cuisinier', 'boulanger', 'pâtissier',
          'plombier', 'électricien', 'mécanicien', 'chauffeur', 'pilote',
          'policier', 'pompier', 'dentiste', 'vétérinaire', 'pharmacien',
          'journaliste', 'photographe', 'musicien', 'acteur', 'artiste',
          'développeur', 'designer', 'commercial', 'manager', 'directeur',
          'secrétaire', 'agriculteur', 'menuisier'
        ]
      },
      {
        categoryId: categories[2].id,
        language: 'en',
        difficulty: 'medium',
        words: [
          'doctor', 'nurse', 'teacher', 'lawyer', 'engineer',
          'architect', 'accountant', 'cook', 'baker', 'pastry chef',
          'plumber', 'electrician', 'mechanic', 'driver', 'pilot',
          'police officer', 'firefighter', 'dentist', 'veterinarian', 'pharmacist',
          'journalist', 'photographer', 'musician', 'actor', 'artist',
          'developer', 'designer', 'salesperson', 'manager', 'director',
          'secretary', 'farmer', 'carpenter'
        ]
      }
    ]);

    // Sports
    await WordPack.bulkCreate([
      {
        categoryId: categories[3].id,
        language: 'fr',
        difficulty: 'easy',
        words: [
          'football', 'basketball', 'tennis', 'volleyball', 'handball',
          'rugby', 'natation', 'athlétisme', 'cyclisme', 'boxe',
          'karaté', 'judo', 'escrime', 'golf', 'hockey',
          'baseball', 'cricket', 'badminton', 'ping-pong', 'squash',
          'ski', 'snowboard', 'surf', 'planche à voile', 'plongée',
          'équitation', 'gymnastique', 'danse', 'yoga', 'fitness',
          'course', 'marathon', 'triathlon'
        ]
      },
      {
        categoryId: categories[3].id,
        language: 'en',
        difficulty: 'easy',
        words: [
          'soccer', 'basketball', 'tennis', 'volleyball', 'handball',
          'rugby', 'swimming', 'athletics', 'cycling', 'boxing',
          'karate', 'judo', 'fencing', 'golf', 'hockey',
          'baseball', 'cricket', 'badminton', 'table tennis', 'squash',
          'skiing', 'snowboarding', 'surfing', 'windsurfing', 'diving',
          'horse riding', 'gymnastics', 'dancing', 'yoga', 'fitness',
          'running', 'marathon', 'triathlon'
        ]
      }
    ]);

    // Nourriture
    await WordPack.bulkCreate([
      {
        categoryId: categories[4].id,
        language: 'fr',
        difficulty: 'easy',
        words: [
          'pizza', 'pâtes', 'burger', 'sandwich', 'salade',
          'soupe', 'steak', 'poulet', 'poisson', 'fruits de mer',
          'riz', 'pommes de terre', 'légumes', 'fruits', 'fromage',
          'pain', 'croissant', 'gâteau', 'tarte', 'glace',
          'chocolat', 'bonbons', 'biscuits', 'café', 'thé',
          'jus', 'eau', 'soda', 'vin', 'bière',
          'crêpes', 'omelette', 'yaourt'
        ]
      },
      {
        categoryId: categories[4].id,
        language: 'en',
        difficulty: 'easy',
        words: [
          'pizza', 'pasta', 'burger', 'sandwich', 'salad',
          'soup', 'steak', 'chicken', 'fish', 'seafood',
          'rice', 'potatoes', 'vegetables', 'fruits', 'cheese',
          'bread', 'croissant', 'cake', 'pie', 'ice cream',
          'chocolate', 'candy', 'cookies', 'coffee', 'tea',
          'juice', 'water', 'soda', 'wine', 'beer',
          'pancakes', 'omelet', 'yogurt'
        ]
      }
    ]);

    // Technologie
    await WordPack.bulkCreate([
      {
        categoryId: categories[5].id,
        language: 'fr',
        difficulty: 'hard',
        words: [
          'ordinateur', 'smartphone', 'tablette', 'écran', 'clavier',
          'souris', 'imprimante', 'scanner', 'webcam', 'casque',
          'internet', 'wifi', 'bluetooth', 'USB', 'disque dur',
          'processeur', 'mémoire', 'carte graphique', 'logiciel', 'application',
          'navigateur', 'email', 'réseaux sociaux', 'cloud', 'streaming',
          'intelligence artificielle', 'réalité virtuelle', 'blockchain', 'robot', 'drone',
          'console de jeux', 'jeu vidéo', 'programmation'
        ]
      },
      {
        categoryId: categories[5].id,
        language: 'en',
        difficulty: 'hard',
        words: [
          'computer', 'smartphone', 'tablet', 'screen', 'keyboard',
          'mouse', 'printer', 'scanner', 'webcam', 'headphones',
          'internet', 'wifi', 'bluetooth', 'USB', 'hard drive',
          'processor', 'memory', 'graphics card', 'software', 'application',
          'browser', 'email', 'social media', 'cloud', 'streaming',
          'artificial intelligence', 'virtual reality', 'blockchain', 'robot', 'drone',
          'game console', 'video game', 'programming'
        ]
      }
    ]);

    // Mettre à jour le compteur de mots pour chaque catégorie
    for (const category of categories) {
      const packs = await WordPack.findAll({ where: { categoryId: category.id } });
      let totalWords = 0;
      packs.forEach(pack => {
        totalWords += pack.words.length;
      });
      category.wordCount = totalWords;
      await category.save();
    }

    console.log('✅ Packs de mots créés');

    console.log('🎉 Seeding terminé avec succès!');
    console.log('\n📊 Résumé:');
    console.log(`- 1 compte admin créé`);
    console.log(`- ${categories.length} catégories créées`);
    console.log(`- 12 packs de mots créés (2 par catégorie)`);
    console.log('\n🔐 Identifiants admin:');
    console.log('Email: emna.ouerghemmi@esprit.tn');
    console.log('Mot de passe: Admin123?');

  } catch (error) {
    console.error('❌ Erreur lors du seeding:', error);
    throw error;
  }
};

module.exports = seedData;
