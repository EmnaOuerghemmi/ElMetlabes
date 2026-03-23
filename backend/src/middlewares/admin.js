/**
 * Middleware pour vérifier si l'utilisateur est administrateur
 * Doit être utilisé après le middleware auth
 */
const admin = (req, res, next) => {
  // Vérifier si l'utilisateur existe (doit passer par auth middleware d'abord)
  if (!req.user) {
    return res.status(401).json({
      success: false,
      message: 'Authentification requise'
    });
  }

  // Vérifier si l'utilisateur est admin
  if (!req.user.isAdmin) {
    return res.status(403).json({
      success: false,
      message: 'Accès refusé. Droits administrateur requis.'
    });
  }

  next();
};

module.exports = admin;
