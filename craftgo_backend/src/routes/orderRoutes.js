const express = require('express');
const router = express.Router();
const orderController = require('../controllers/orderController');
const { verifyToken } = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/orders:
 *   post:
 *     summary: Place a new order
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 */
router.post('/', verifyToken, orderController.createOrder);

/**
 * @swagger
 * /api/orders/customer/{userId}:
 *   get:
 *     summary: Get all orders for a specific customer
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 */
router.get('/customer/:userId', verifyToken, orderController.getOrdersByUser);

/**
 * @swagger
 * /api/orders/craftsman/{craftsmanId}:
 *   get:
 *     summary: Get all orders for a craftsman's products
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 */
router.get('/craftsman/:craftsmanId', verifyToken, orderController.getOrdersByCraftsman);

/**
 * @swagger
 * /api/orders/{id}:
 *   get:
 *     summary: Get a single order by ID
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 */
router.get('/:id', verifyToken, orderController.getOrderById);

/**
 * @swagger
 * /api/orders/{id}/status:
 *   patch:
 *     summary: Update order status (craftsman or admin only)
 *     tags: [Orders]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               status:
 *                 type: string
 *                 enum: [pending, accepted, in_progress, completed, cancelled]
 */
router.patch('/:id/status', verifyToken, orderController.updateOrderStatus);

module.exports = router;