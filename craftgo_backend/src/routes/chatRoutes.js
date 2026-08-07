const express = require('express');
const router = express.Router();
const chatController = require('../controllers/chatController');
const { verifyToken } = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/chats:
 *   post:
 *     summary: Create a new chat room between a customer and craftsman
 *     tags: [Chat]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               customerId:
 *                 type: string
 *               craftsmanId:
 *                 type: string
 *     responses:
 *       201:
 *         description: Chat created or retrieved
 */
router.post('/', verifyToken, chatController.createChat);

/**
 * @swagger
 * /api/chats/user/{userId}:
 *   get:
 *     summary: Get all chats for a specific user
 *     tags: [Chat]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: userId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: List of chats
 */
router.get('/user/:userId', verifyToken, chatController.getChatsByUser);

/**
 * @swagger
 * /api/chats/{chatId}/messages:
 *   get:
 *     summary: Get all messages for a specific chat
 *     tags: [Chat]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: chatId
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: List of messages
 */
router.get('/:chatId/messages', verifyToken, chatController.getMessagesByChat);

module.exports = router;