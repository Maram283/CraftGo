const express = require('express');
const router = express.Router();
const interactionController = require('../controllers/interactionController');
const { verifyToken } = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/interactions:
 *   post:
 *     summary: Log a user interaction with a product
 *     tags: [Interactions]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               productId:
 *                 type: string
 *               interactionType:
 *                 type: string
 *                 enum: [view, like, cart, purchase]
 */
router.post('/', verifyToken, interactionController.logInteraction);

/**
 * @swagger
 * /api/interactions:
 *   get:
 *     summary: Get all interactions for the logged in user
 *     tags: [Interactions]
 *     security:
 *       - bearerAuth: []
 */
router.get('/', verifyToken, interactionController.getUserInteractions);

module.exports = router;
