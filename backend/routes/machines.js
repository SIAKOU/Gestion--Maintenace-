
const express = require('express');
const { body } = require('express-validator');
const { authenticateToken, authorize } = require('../middleware/auth');
const { getMachines, getMachineById, createMachine, updateMachine, deleteMachine, updateMachineStatus } = require('../controllers/machineController');
const { uploadMachineImage, processUploadedFiles, validateAllowedFields } = require('../middleware/upload');
const validateId = require('../middleware/validateId');

const router = express.Router();

// Validation Rules
const machineValidationRules = [
    body('name').notEmpty().withMessage('Le nom de la machine est requis.'),
    body('reference').notEmpty().withMessage('La référence est requise.'),
    body('location').notEmpty().withMessage('L\'emplacement est requis.'),
    body('department').notEmpty().withMessage('Le département est requis.'),
    body('status').optional().isIn(['operational', 'maintenance', 'breakdown', 'retired']).withMessage('Statut invalide.'),
    body('priority').optional().isIn(['low', 'medium', 'high', 'critical']).withMessage('Priorité invalide.')
];

router.use(authenticateToken);

router.get('/', getMachines);
router.get('/:id', validateId('id'), getMachineById);

router.post('/', 
    authorize('admin', 'administration'), 
    validateAllowedFields(['machineImage']), 
    uploadMachineImage, 
    processUploadedFiles, 
    machineValidationRules, 
    createMachine
);

router.put('/:id', 
    authorize('admin', 'administration'), 
    validateId('id'),
    validateAllowedFields(['machineImage']), 
    uploadMachineImage, 
    processUploadedFiles, 
    machineValidationRules, 
    updateMachine
);

router.delete('/:id', authorize('admin'), validateId('id'), deleteMachine);
router.patch('/:id/status', authorize('admin', 'administration'), validateId('id'), updateMachineStatus);

module.exports = router;

