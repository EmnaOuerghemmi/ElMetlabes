const { User, Player } = require('../models');

/**
 * @route   GET /api/users
 * @desc    Liste tous les utilisateurs
 * @access  Private/Admin
 */
exports.getAllUsers = async (req, res, next) => {
  try {
    const users = await User.findAll({
      include: [{
        model: Player,
        as: 'players'
      }],
      order: [['createdAt', 'DESC']]
    });

    res.json({
      success: true,
      count: users.length,
      data: users
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   GET /api/users/:id
 * @desc    Récupérer un utilisateur par ID
 * @access  Private
 */
exports.getUserById = async (req, res, next) => {
  try {
    const user = await User.findByPk(req.params.id, {
      include: [{
        model: Player,
        as: 'players'
      }]
    });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Utilisateur non trouvé'
      });
    }

    res.json({
      success: true,
      data: user
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PUT /api/users/:id
 * @desc    Mettre à jour un utilisateur
 * @access  Private
 */
exports.updateUser = async (req, res, next) => {
  try {
    const { id } = req.params;
    
    // Vérifier si l'utilisateur peut modifier ce profil (lui-même ou admin)
    if (req.user.id !== id && !req.user.isAdmin) {
      return res.status(403).json({
        success: false,
        message: 'Accès refusé'
      });
    }

    const user = await User.findByPk(id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Utilisateur non trouvé'
      });
    }

    const { name, email, password } = req.body;

    // Mettre à jour uniquement les champs fournis
    if (name) user.name = name;
    if (email) user.email = email;
    if (password) user.password = password;

    await user.save();

    res.json({
      success: true,
      message: 'Utilisateur mis à jour',
      data: user
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   PATCH /api/users/:id/toggle-admin
 * @desc    Promouvoir ou révoquer le rôle administrateur
 * @access  Private/Admin
 */
exports.toggleAdmin = async (req, res, next) => {
  try {
    // Empêcher l'admin de se révoquer lui-même
    if (req.user.id === req.params.id) {
      return res.status(400).json({
        success: false,
        message: 'Vous ne pouvez pas modifier vos propres droits admin'
      });
    }

    const user = await User.findByPk(req.params.id);
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Utilisateur non trouvé'
      });
    }

    user.isAdmin = !user.isAdmin;
    await user.save();

    res.json({
      success: true,
      message: user.isAdmin
        ? `${user.name} a été promu administrateur`
        : `Les droits admin de ${user.name} ont été révoqués`,
      data: user
    });
  } catch (error) {
    next(error);
  }
};

/**
 * @route   DELETE /api/users/:id
 * @desc    Supprimer un utilisateur
 * @access  Private/Admin
 */
exports.deleteUser = async (req, res, next) => {
  try {
    const user = await User.findByPk(req.params.id);

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'Utilisateur non trouvé'
      });
    }

    await user.destroy();

    res.json({
      success: true,
      message: 'Utilisateur supprimé'
    });
  } catch (error) {
    next(error);
  }
};
