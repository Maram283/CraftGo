const express = require('express');
const router = express.Router();
const deliveryController = require('../controllers/deliveryController');
const {
    verifyToken
} = require('../middlewares/authMiddleware');

// ── Dashboard & Status ───────────────────────────────────────────────────────
router.get('/dashboard/:driverId', verifyToken, deliveryController.getDashboard);
router.patch('/status/:driverId', verifyToken, deliveryController.toggleAvailability);
router.post('/sos', verifyToken, deliveryController.triggerSOS);

// ── Delivery Orders ─────────────────────────────────────────────────────────
router.get('/orders/available', verifyToken, deliveryController.getAvailableOrders);
router.get('/orders/driver/:driverId', verifyToken, deliveryController.getDriverOrders);
router.get('/orders/:id', verifyToken, deliveryController.getOrderById);
router.post('/orders/:id/accept', verifyToken, deliveryController.acceptOrder);
router.patch('/orders/:id/status', verifyToken, deliveryController.updateOrderStatus);

// ── Earnings & Financials ────────────────────────────────────────────────────
router.get('/earnings/:driverId', verifyToken, deliveryController.getEarnings);

// ── Vehicle Management ───────────────────────────────────────────────────────
router.get('/vehicle/:driverId', verifyToken, deliveryController.getVehicle);
router.put('/vehicle/:driverId', verifyToken, deliveryController.updateVehicle);

// ── Profile Management ───────────────────────────────────────────────────────
router.get('/profile/:driverId', verifyToken, deliveryController.getProfile);
router.put('/profile/:driverId', verifyToken, deliveryController.updateProfile);

// ── Notifications ───────────────────────────────────────────────────────────
router.get('/notifications/:userId', verifyToken, deliveryController.getUserNotifications);
router.patch('/notifications/:id/read', verifyToken, deliveryController.markAsRead);

module.exports = router;