const express = require('express');
const { body } = require('express-validator');
const {
  createInvoice,
  getInvoices,
  getInvoiceById,
  updateInvoice,
  deleteInvoice,
  getInvoiceStats,
  updateInvoiceStatus,
  downloadInvoices,
  downloadAllInvoicesPdf,
  downloadAllInvoicesDocx
} = require('../controllers/invoiceController');
const { authenticateToken, authorize } = require('../middleware/auth');
const validateId = require('../middleware/validateId');

const router = express.Router();

// Règles de validation
const createInvoiceValidationRules = [
  body('clientName')
    .notEmpty()
    .withMessage('Le nom du client est requis.')
    .isLength({ min: 2, max: 100 })
    .withMessage('Le nom du client doit contenir entre 2 et 100 caractères.'),
  body('clientEmail')
    .optional()
    .isEmail()
    .withMessage('Veuillez fournir une adresse email valide.'),
  body('number')
    .optional()
    .isString()
    .withMessage('Le numéro de facture doit être une chaîne de caractères.'),
  body('date')
    .optional()
    .isISO8601()
    .withMessage('La date doit être au format valide (YYYY-MM-DD).'),
  body('dueDate')
    .optional()
    .isISO8601()
    .withMessage('La date d\'échéance doit être au format valide (YYYY-MM-DD).'),
  body('status')
    .optional()
    .isIn(['draft', 'sent', 'paid', 'overdue'])
    .withMessage('Le statut doit être: draft, sent, paid ou overdue.'),
  body('items')
    .optional()
    .isArray()
    .withMessage('Les articles doivent être un tableau.')
    .custom((items) => {
      if (items && Array.isArray(items)) {
        items.forEach((item, index) => {
          if (!item.description || typeof item.description !== 'string') {
            throw new Error(`Article ${index + 1}: La description est requise.`);
          }
          if (!item.quantity || typeof item.quantity !== 'number' || item.quantity <= 0) {
            throw new Error(`Article ${index + 1}: La quantité doit être un nombre positif.`);
          }
          if (typeof item.unitPrice !== 'number' || item.unitPrice < 0) {
            throw new Error(`Article ${index + 1}: Le prix unitaire doit être un nombre positif ou nul.`);
          }
        });
      }
      return true;
    }),
  body('currency')
    .optional()
    .isLength({ min: 3, max: 4 })
    .withMessage('La devise doit contenir entre 3 et 4 caractères.'),
];

const updateInvoiceValidationRules = [
  body('clientName')
    .optional()
    .notEmpty()
    .withMessage('Le nom du client ne peut pas être vide.')
    .isLength({ min: 2, max: 100 })
    .withMessage('Le nom du client doit contenir entre 2 et 100 caractères.'),
  body('clientEmail')
    .optional()
    .isEmail()
    .withMessage('Veuillez fournir une adresse email valide.'),
  body('number')
    .optional()
    .isString()
    .withMessage('Le numéro de facture doit être une chaîne de caractères.'),
  body('date')
    .optional()
    .isISO8601()
    .withMessage('La date doit être au format valide (YYYY-MM-DD).'),
  body('dueDate')
    .optional()
    .isISO8601()
    .withMessage('La date d\'échéance doit être au format valide (YYYY-MM-DD).'),
  body('status')
    .optional()
    .isIn(['draft', 'sent', 'paid', 'overdue'])
    .withMessage('Le statut doit être: draft, sent, paid ou overdue.'),
  body('items')
    .optional()
    .isArray()
    .withMessage('Les articles doivent être un tableau.')
    .custom((items) => {
      if (items && Array.isArray(items)) {
        items.forEach((item, index) => {
          if (!item.description || typeof item.description !== 'string') {
            throw new Error(`Article ${index + 1}: La description est requise.`);
          }
          if (!item.quantity || typeof item.quantity !== 'number' || item.quantity <= 0) {
            throw new Error(`Article ${index + 1}: La quantité doit être un nombre positif.`);
          }
          if (typeof item.unitPrice !== 'number' || item.unitPrice < 0) {
            throw new Error(`Article ${index + 1}: Le prix unitaire doit être un nombre positif ou nul.`);
          }
        });
      }
      return true;
    }),
  body('currency')
    .optional()
    .isLength({ min: 3, max: 4 })
    .withMessage('La devise doit contenir entre 3 et 4 caractères.'),
];

const statusValidationRules = [
  body('status')
    .isIn(['draft', 'sent', 'paid', 'overdue'])
    .withMessage('Le statut doit être: draft, sent, paid ou overdue.'),
];

// Routes publiques (pour consultation uniquement, avec authentification)

// Récupérer toutes les factures (accessible aux techniciens et admins)
router.get('/', authenticateToken, authorize(['admin', 'technician', 'administration']), getInvoices);

router.get('/stats', authenticateToken, authorize(['admin', 'technician', 'administration']), getInvoiceStats);

router.get('/download', authenticateToken, authorize(['admin', 'technician', 'administration']), downloadInvoices);

router.get('/download-pdf', authenticateToken, authorize(['admin', 'technician', 'administration']), downloadAllInvoicesPdf);

router.get('/download-docx', authenticateToken, authorize(['admin', 'technician', 'administration']), downloadAllInvoicesDocx);

// Récupérer une facture par ID
router.get('/:id', validateId('id'), getInvoiceById);

// Créer une nouvelle facture
router.post('/', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  createInvoiceValidationRules, 
  createInvoice
);

// Mettre à jour une facture
router.put('/:id', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  validateId('id'), 
  updateInvoiceValidationRules, 
  updateInvoice
);

// Changer uniquement le statut d'une facture
router.patch('/:id/status', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  validateId('id'), 
  statusValidationRules, 
  updateInvoiceStatus
);

// Supprimer une facture (admin uniquement)
router.delete('/:id', 
  authenticateToken, 
  authorize('admin'), 
  validateId('id'), 
  deleteInvoice
);

module.exports = router;
