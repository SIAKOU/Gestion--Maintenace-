const express = require('express');
const { body } = require('express-validator');
const { 
  getAllMaintenanceSchedules,
  getMaintenanceScheduleById,
  createMaintenanceSchedule,
  updateMaintenanceSchedule,
  deleteMaintenanceSchedule,
  completeMaintenance,
  getOverdueMaintenances,
  getMaintenanceStats
} = require('../controllers/maintenanceScheduleController');
const { authenticateToken, authorize, authorizeScheduleOwnerOrAdmin } = require('../middleware/auth');
const { uploadReportFiles, processUploadedFiles, handleUploadError, validateAllowedFields } = require('../middleware/upload');
const validateId = require('../middleware/validateId');

const router = express.Router();

// Validation Rules
const scheduleValidationRules = [
    body('title').notEmpty().withMessage('Le titre est requis.'),
    body('machineId').isInt({ gt: 0 }).withMessage('ID de machine invalide.'),
    body('scheduledDate').isISO8601().toDate().withMessage('La date de planification est invalide.'),
    body('maintenanceType').isIn(['preventive', 'corrective', 'emergency', 'inspection']).withMessage('Type de maintenance invalide.'),
    body('priority').optional().isIn(['low', 'medium', 'high', 'critical']).withMessage('Priorité invalide.')
];

// Routes pour les planifications de maintenance
router.get('/', authenticateToken, getAllMaintenanceSchedules);
router.get('/overdue', authenticateToken, getOverdueMaintenances);
router.get('/stats', authenticateToken, getMaintenanceStats);
router.get('/:id', authenticateToken, validateId('id'), getMaintenanceScheduleById);

// Routes protégées
router.post('/', 
    authenticateToken, 
    authorize('admin', 'administration'), 
    scheduleValidationRules,
    createMaintenanceSchedule
);

router.put('/:id', 
    authenticateToken, 
    validateId('id'),
    authorizeScheduleOwnerOrAdmin, // Custom middleware
    scheduleValidationRules,
    updateMaintenanceSchedule
);

router.delete('/:id', authenticateToken, validateId('id'), authorize('admin'), deleteMaintenanceSchedule);

// Route pour finaliser une maintenance
router.post('/:id/complete', 
    authenticateToken, 
    validateId('id'),
    authorizeScheduleOwnerOrAdmin, // Custom middleware
    validateAllowedFields(['files']), 
    uploadReportFiles, 
    handleUploadError, 
    processUploadedFiles, 
    completeMaintenance
);

module.exports = router; 