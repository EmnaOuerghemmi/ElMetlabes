const { User, Player } = require('../models');
const { generateToken } = require('../config/jwt');
const { validationResult } = require('express-validator');

/**
 * @route   POST /api/auth/register
 * @desc    Inscription d'un nouvel utilisateur
 * @access  Public
 */
exports.register = async (req, res, next) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        errors: errors.array()
      });
    }

    const { email, password, name } = req.body;

    // Vérifier si l'utilisateur existe déjà
    const existingUser = await User.findOne({ where: { email } });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'Cet email est déjà utilisé'
      });
    }

    // Créer l'utilisateur
    const user = await User.create({
      email,
      password,
      name
    });

    // Créer un profil joueur associé
    await Player.create({
      userId: user.id,
      name: user.name
    });

    // Générer le token
    const token = generateToken(user);

    res.status(201).json({
      success: true,
      message: 'Inscription réussie',
      data: {
        user,
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   POST /api/auth/login
 * @desc    Connexion utilisateur
 * @access  Public
 */
exports.login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    // Validation
    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email et mot de passe requis'
      });
    }

    // Trouver l'utilisateur (inclure le password pour la comparaison)
    const user = await User.findOne({ 
      where: { email },
      attributes: { include: ['password'] }
    });

    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Email ou mot de passe incorrect'
      });
    }

    // Vérifier le mot de passe
    const isMatch = await user.comparePassword(password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Email ou mot de passe incorrect'
      });
    }

    // Générer le token
    const token = generateToken(user);

    // Retourner sans le password
    const userResponse = user.toJSON();

    res.json({
      success: true,
      message: 'Connexion réussie',
      data: {
        user: userResponse,
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   POST /api/auth/google-signin
 * @desc    Connexion/Inscription avec Google
 * @access  Public
 */
exports.googleSignIn = async (req, res, next) => {
  try {
    // Accepter googleId ou googleToken comme identifiant unique Google
    const { googleId, googleToken, email, name } = req.body;
    const gId = googleId || googleToken; // compatibilité frontend

    if (!gId || !email || !name) {
      return res.status(400).json({
        success: false,
        message: 'Informations Google manquantes (googleId/googleToken, email, name requis)'
      });
    }

    // Chercher l'utilisateur par googleId
    let user = await User.findOne({ where: { googleId: gId } });

    if (!user) {
      // Si pas trouvé, chercher par email
      user = await User.findOne({ where: { email } });
      
      if (user) {
        // Mettre à jour avec le googleId
        user.googleId = gId;
        await user.save();
      } else {
        // Créer un nouveau compte
        user = await User.create({
          email,
          name,
          googleId: gId,
          password: null // Pas de mot de passe pour Google Sign-In
        });

        // Créer un profil joueur associé
        await Player.create({
          userId: user.id,
          name: user.name
        });
      }
    }

    // Générer le token
    const token = generateToken(user);

    res.json({
      success: true,
      message: 'Connexion Google réussie',
      data: {
        user,
        token
      }
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   POST /api/auth/logout
 * @desc    Déconnexion utilisateur
 * @access  Private
 */
exports.logout = async (req, res) => {
  // Avec JWT, la déconnexion se fait côté client en supprimant le token
  res.json({
    success: true,
    message: 'Déconnexion réussie'
  });
};

/**
 * @route   GET /api/auth/me
 * @desc    Récupérer l'utilisateur connecté
 * @access  Private
 */
exports.getMe = async (req, res, next) => {
  try {
    const user = await User.findByPk(req.user.id, {
      include: [{
        model: Player,
        as: 'players'
      }]
    });

    res.json({
      success: true,
      data: user
    });
  } catch (error) {
    next(error);
  }
};
