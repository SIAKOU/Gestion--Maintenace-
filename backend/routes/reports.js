
const express = require('express');
const { body } = require('express-validator');
const { authenticateToken, authorize, authorizeReportOwnerOrAdmin } = require('../middleware/auth');
const {
  createReport,
  getReports,
  getReport,
  updateReport,
  submitReport,
  deleteReport
} = require('../controllers/reportController');
const { uploadReportFiles, processUploadedFiles, validateAllowedFields } = require('../middleware/upload');
const validateId = require('../middleware/validateId');

const router = express.Router();

// Validation Rules
const reportValidationRules = [
    body('title').notEmpty().withMessage('Le titre est requis.'),
    body('workDate').isISO8601().toDate().withMessage('La date de travail est invalide.'),
    body('startTime').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/).withMessage('L\'heure de début est invalide.'),
    body('endTime').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/).withMessage('L\'heure de fin est invalide.'),
    body('machineId').isInt({ gt: 0 }).withMessage('ID de machine invalide.'),
    body('workType').isIn(['maintenance', 'repair', 'inspection', 'installation', 'other']).withMessage('Type de travail invalide.'),
    body('problemDescription').notEmpty().withMessage('La description du problème est requise.'),
    body('actionsTaken').notEmpty().withMessage('Les actions entreprises sont requises.'),
    body('priority').optional().isIn(['low', 'medium', 'high', 'critical']).withMessage('Priorité invalide.')
];

// Toutes les routes nécessitent une authentification
router.use(authenticateToken);

router.post('/', 
    authorize('technician'), 
    validateAllowedFields(['files']), 
    uploadReportFiles, 
    processUploadedFiles, 
    reportValidationRules,
    createReport
);

router.get('/', getReports);
router.get('/:id', validateId('id'), getReport);

router.put('/:id', 
    validateId('id'),
    authorizeReportOwnerOrAdmin, // Custom middleware to be created
    reportValidationRules,
    updateReport
);

router.patch('/:id/submit', 
    validateId('id'),
    authorize('technician'), // Should also check ownership
    submitReport
);

router.delete('/:id', 
    validateId('id'),
    authorizeReportOwnerOrAdmin, // Custom middleware to be created
    deleteReport
);

module.exports = router;
