
const express = require('express');
const { body } = require('express-validator');
const {
  getAllUsers,
  createUser,
  updateUser,
  toggleUserStatus,
  deleteAvatar,
  deleteUser,
  updateAvatarOnly
} = require('../controllers/userController');
const { authenticateToken, authorize, authorizeSelfOrRoles } = require('../middleware/auth');
const { uploadAvatar, processUploadedFiles, handleUploadError, validateAllowedFields } = require('../middleware/upload');
const validateId = require('../middleware/validateId');


const router = express.Router();

// Validation rules
const createUserValidationRules = [
    body('email').isEmail().withMessage('Veuillez fournir une adresse email valide.'),
    body('password').isLength({ min: 8 }).withMessage('Le mot de passe doit contenir au moins 8 caractères.'),
    body('firstName').notEmpty().withMessage('Le prénom est requis.'), // Changed from username
    body('lastName').notEmpty().withMessage('Le nom de famille est requis.'), // Added lastName
    body('role').optional().isIn(['admin', 'technician', 'user']).withMessage('Le rôle spécifié est invalide.')
];

const updateUserValidationRules = [
    body('email').optional().isEmail().withMessage('Veuillez fournir une adresse email valide.'),
    body('firstName').optional().notEmpty().withMessage('Le prénom ne peut pas être vide.'), // Changed from username
    body('lastName').optional().notEmpty().withMessage('Le nom de famille ne peut pas être vide.'), // Added lastName
    body('role').optional().isIn(['admin', 'technician', 'user']).withMessage('Le rôle spécifié est invalide.')
];


// Routes protégées - accessible seulement aux admins
router.get('/', authenticateToken, authorize('admin'), getAllUsers);
router.post('/', 
    authenticateToken, 
    authorize('admin'), 
    validateAllowedFields(['avatar']), 
    uploadAvatar, 
    handleUploadError, 
    processUploadedFiles, 
    createUserValidationRules,
    createUser
);
// Endpoint spécifique pour mise à jour d'avatar (évite 400 si autres champs manquent)
router.put('/:id/avatar', authenticateToken, authorizeSelfOrRoles('admin'), validateId('id'), validateAllowedFields(['avatar']), uploadAvatar, handleUploadError, processUploadedFiles, updateAvatarOnly);
// Endpoint générique de mise à jour (sans fichier)
router.put('/:id', authenticateToken, authorizeSelfOrRoles('admin'), validateId('id'), updateUserValidationRules, updateUser);
router.patch('/:id/toggle-status', authenticateToken, authorize('admin'), validateId('id'), toggleUserStatus);
router.delete('/:id/avatar', authenticateToken, authorizeSelfOrRoles('admin', 'technician', 'administration'), validateId('id'), deleteAvatar);
router.delete('/:id', authenticateToken, authorize('admin'), validateId('id'), deleteUser);


module.exports = router;