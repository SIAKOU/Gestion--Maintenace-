const express = require("express");
const { body } = require('express-validator');
const { login, getProfile, logout } = require("../controllers/authController");
const { createUser } = require('../controllers/userController');
const { authenticateToken } = require("../middleware/auth");
const { authRateLimiter } = require("../middleware/rateLimiter");

const router = express.Router();

// Validation rules
const loginValidationRules = [
    body('email').isEmail().withMessage('Veuillez fournir une adresse email valide.'),
    body('password').notEmpty().withMessage('Le mot de passe est requis.')
];

// As the validation is handled in the userController via routes/users.js, 
// we can directly use the createUser controller which has its own validation.
// However, for clarity and consistency, we can redefine it here if needed,
// or ensure the one in routes/users.js is sufficient.
const registerValidationRules = [
    body('email').isEmail().withMessage('Veuillez fournir une adresse email valide.'),
    body('password').isLength({ min: 8 }).withMessage('Le mot de passe doit contenir au moins 8 caractères.'),
    body('username').notEmpty().withMessage('Le nom d\'utilisateur est requis.')
];

// Route de login avec rate limiting
router.post("/login", authRateLimiter, loginValidationRules, login);

// Route pour l\'inscription
router.post('/register', authRateLimiter, registerValidationRules, createUser);

// Routes protégées nécessitant un token valide
router.get("/profile", authenticateToken, getProfile);

// Alias pour /profile
router.get("/me", authenticateToken, getProfile);

// Route de logout
router.post("/logout", authenticateToken, logout);

module.exports = router;

