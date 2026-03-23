/**
 * Utilitaires pour l'application Metlabes
 */

/**
 * Mélange un tableau de manière aléatoire (algorithme Fisher-Yates)
 * @param {Array} array - Tableau à mélanger
 * @returns {Array} Nouveau tableau mélangé
 */
exports.shuffleArray = (array) => {
  const shuffled = [...array];
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
  }
  return shuffled;
};

/**
 * Sélectionne N éléments aléatoires d'un tableau
 * @param {Array} array - Tableau source
 * @param {Number} count - Nombre d'éléments à sélectionner
 * @returns {Array} Tableau avec les éléments sélectionnés
 */
exports.getRandomElements = (array, count) => {
  const shuffled = exports.shuffleArray(array);
  return shuffled.slice(0, Math.min(count, array.length));
};

/**
 * Calcule le pourcentage
 * @param {Number} value - Valeur
 * @param {Number} total - Total
 * @returns {Number} Pourcentage arrondi à 2 décimales
 */
exports.calculatePercentage = (value, total) => {
  if (total === 0) return 0;
  return parseFloat(((value / total) * 100).toFixed(2));
};

/**
 * Génère un code de partie aléatoire
 * @param {Number} length - Longueur du code (défaut: 6)
 * @returns {String} Code généré
 */
exports.generateGameCode = (length = 6) => {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let code = '';
  for (let i = 0; i < length; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
};

/**
 * Valide un email
 * @param {String} email - Email à valider
 * @returns {Boolean} True si valide
 */
exports.isValidEmail = (email) => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

/**
 * Nettoie un objet en supprimant les propriétés undefined/null
 * @param {Object} obj - Objet à nettoyer
 * @returns {Object} Objet nettoyé
 */
exports.cleanObject = (obj) => {
  const cleaned = {};
  Object.keys(obj).forEach(key => {
    if (obj[key] !== undefined && obj[key] !== null) {
      cleaned[key] = obj[key];
    }
  });
  return cleaned;
};

/**
 * Formate une date au format français
 * @param {Date} date - Date à formater
 * @returns {String} Date formatée
 */
exports.formatDate = (date) => {
  return new Date(date).toLocaleString('fr-FR', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
};
