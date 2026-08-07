const express = require('express');
const router = express.Router();
const artisanController = require('../controllers/artisanController');
const {
    verifyToken
} = require('../middlewares/authMiddleware');

// ── Public routes (or protected – decide) ───────────────────────────
router.get('/all', artisanController.getAllCraftsmen);
router.get('/profile/:id', artisanController.getCraftsmanProfile);

module.exports = router;