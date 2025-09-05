
const jwt = require('jsonwebtoken');
const { User, Report, MaintenanceSchedule } = require('../models');
const logger = require('../logger'); // Import logger

const authenticateToken = async (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = (authHeader && authHeader.split(' ')[1]) || (req.cookies && req.cookies.token);

  if (process.env.NODE_ENV !== "production") {
    logger.debug('🔍 Auth Debug:', {
      path: req.path,
      headers: req.headers, // Log all headers
      hasAuthHeader: !!authHeader,
      hasCookie: !!(req.cookies && req.cookies.token),
      tokenLength: token ? token.length : 0,
      tokenStart: token ? token.substring(0, 10) + '...' : 'none'
    });
  }

  if (!token) {
    if (process.env.NODE_ENV !== "production") {
      logger.warn('❌ Aucun token trouvé. Headers:', req.headers);
    }
    return res.status(401).json({ error: 'Token d\'accès requis. Veuillez vous reconnecter.' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    if (process.env.NODE_ENV !== "production") {
      logger.debug('✅ Token décodé:', { userId: decoded.userId, role: decoded.role });
    }
    
    const user = await User.findByPk(decoded.userId, {
      attributes: { exclude: ['password'] }
    });

    if (!user || !user.isActive) {
      if (process.env.NODE_ENV !== "production") {
        logger.warn('❌ Utilisateur non trouvé ou inactif:', { userId: decoded.userId, userFound: !!user, isActive: user?.isActive });
      }
      return res.status(401).json({ error: 'Utilisateur non trouvé ou inactif' });
    }

    if (process.env.NODE_ENV !== "production") {
      logger.info('✅ Utilisateur authentifié:', { id: user.id, email: user.email, role: user.role });
    }
    
    req.user = user;
    next();
  } catch (error) {
    if (process.env.NODE_ENV !== "production") {
      logger.error('❌ Erreur de vérification du token:', error.message);
    }
    return res.status(403).json({ error: 'Token invalide' });
  }
};

const authorize = (...roles) => {
  const flatRoles = roles.flat();
  return (req, res, next) => {
    if (!req.user || typeof req.user.role === 'undefined') {
      return res.status(401).json({ error: 'Non authentifié ou rôle non défini.' });
    }

    const userRoles = Array.isArray(req.user.role) ? req.user.role : [req.user.role];

    const hasAuthorization = flatRoles.some(role => userRoles.includes(role));

    if (!hasAuthorization) {
      return res.status(403).json({ 
        error: 'Accès non autorisé.',
        requiredRoles: flatRoles,
        userRoles: userRoles
      });
    }

    next();
  };
};

const authorizeSelfOrRoles = (...roles) => {
  return (req, res, next) => {
    if (!req.user || typeof req.user.role === 'undefined') {
      return res.status(401).json({ error: 'Non authentifié ou rôle non défini.' });
    }

    const isSelf = req.params && req.params.id && req.user.id && String(req.params.id) === String(req.user.id);
    if (isSelf) {
      return next();
    }

    const userRoles = Array.isArray(req.user.role) ? req.user.role : [req.user.role];
    const hasAuthorization = roles.some(role => userRoles.includes(role));

    if (hasAuthorization) {
      return next();
    }

    return res.status(403).json({
      error: 'Accès non autorisé. Vous devez être le propriétaire de la ressource ou avoir un des rôles requis.',
      requiredRoles: roles,
      userRoles: userRoles,
      resourceId: req.params.id,
      userId: req.user.id
    });
  };
};

const authorizeReportOwnerOrAdmin = async (req, res, next) => {
    if (!req.user || typeof req.user.role === 'undefined') {
        return res.status(401).json({ error: 'Non authentifié ou rôle non défini.' });
    }

    const userRoles = Array.isArray(req.user.role) ? req.user.role : [req.user.role];

    if (userRoles.includes('admin')) {
        return next();
    }

    try {
        const reportId = req.params.id;
        if (!reportId) {
            return res.status(400).json({ error: 'ID de rapport manquant.' });
        }

        const report = await Report.findByPk(reportId);

        if (!report) {
            return res.status(404).json({ error: 'Rapport non trouvé.' });
        }

        if (report.technicianId !== req.user.id) {
            return res.status(403).json({ 
                error: 'Accès non autorisé. Vous n\'êtes pas l\'auteur de ce rapport.',
                reportId: reportId,
                technicianId: report.technicianId,
                userId: req.user.id
            });
        }

        next();
    } catch (error) {
        logger.error("Erreur dans authorizeReportOwnerOrAdmin:", error);
        res.status(500).json({ error: 'Erreur serveur lors de la vérification des autorisations.' });
    }
};

const authorizeScheduleOwnerOrAdmin = async (req, res, next) => {
    if (!req.user || typeof req.user.role === 'undefined') {
        return res.status(401).json({ error: 'Non authentifié ou rôle non défini.' });
    }

    const userRoles = Array.isArray(req.user.role) ? req.user.role : [req.user.role];

    if (userRoles.includes('admin') || userRoles.includes('administration')) {
        return next();
    }

    try {
        const scheduleId = req.params.id;
        if (!scheduleId) {
            return res.status(400).json({ error: 'ID de planification manquant.' });
        }

        const schedule = await MaintenanceSchedule.findByPk(scheduleId);

        if (!schedule) {
            return res.status(404).json({ error: 'Planification non trouvée.' });
        }

        if (schedule.technicianId !== req.user.id) {
            return res.status(403).json({
                error: 'Accès non autorisé. Vous n\'êtes pas le technicien assigné.',
                scheduleId: scheduleId,
                assignedTechnicianId: schedule.technicianId,
                userId: req.user.id
            });
        }

        next();
    } catch (error) {
        logger.error("Erreur dans authorizeScheduleOwnerOrAdmin:", error);
        res.status(500).json({ error: 'Erreur serveur lors de la vérification des autorisations.' });
    }
};

module.exports = { authenticateToken, authorize, authorizeSelfOrRoles, authorizeReportOwnerOrAdmin, authorizeScheduleOwnerOrAdmin };
