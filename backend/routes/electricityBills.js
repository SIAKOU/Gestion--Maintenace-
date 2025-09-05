const express = require('express');
const { body } = require('express-validator');
const {
  createElectricityBill,
  getElectricityBills,
  getElectricityBillById,
  updateElectricityBill,
  deleteElectricityBill,
  getElectricityStats,
  downloadElectricityBills,
  downloadElectricityBillReceipt, // Add this line
} = require('../controllers/electricityBillController');
const { authenticateToken, authorize } = require('../middleware/auth');
const validateId = require('../middleware/validateId');

const router = express.Router();

const electricityBillValidationRules = [
  body('provider').notEmpty().withMessage('Provider is required.'),
  body('billDate').isISO8601().withMessage('Invalid date format.'),
  body('periodStart').isISO8601().withMessage('Invalid date format.'),
  body('periodEnd').isISO8601().withMessage('Invalid date format.'),
  body('consumptionKwh').isNumeric().withMessage('Consumption must be a number.'),
  body('amount').isNumeric().withMessage('Amount must be a number.'),
  body('isPaid').isBoolean().withMessage('isPaid must be a boolean.'),
];

router.get('/', authenticateToken, authorize(['admin', 'technician', 'administration']), getElectricityBills);
router.get('/stats', authenticateToken, authorize(['admin', 'technician', 'administration']), getElectricityStats);
router.get('/download', authenticateToken, authorize(['admin', 'technician', 'administration']), downloadElectricityBills);
router.get('/:id/download-receipt', authenticateToken, authorize(['admin', 'technician', 'administration']), validateId('id'), downloadElectricityBillReceipt);
router.get('/:id', authenticateToken, authorize(['admin', 'technician', 'administration']), validateId('id'), getElectricityBillById);

router.post('/', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  electricityBillValidationRules, 
  createElectricityBill
);

router.put('/:id', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  validateId('id'), 
  electricityBillValidationRules, 
  updateElectricityBill
);

router.delete('/:id', 
  authenticateToken, 
  authorize(['admin', 'technician']), 
  validateId('id'), 
  deleteElectricityBill
);

module.exports = router;
