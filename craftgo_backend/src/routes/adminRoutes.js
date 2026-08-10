const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const exhibitionController = require('../controllers/exhibitionController');

const {
  verifyToken,
  requireRole
} = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/admin/stats:
 *   get:
 *     summary: Get overall platform statistics (For Admins)
 *     tags: [Admin]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Success
 */
router.get('/stats', verifyToken, requireRole('admin'), adminController.getStats);

/**
 * @swagger
 * /api/admin/reports/craftsman/{craftsmanId}:
 *   get:
 *     summary: Get sales and order report for a specific craftsman (Admin or Craftsman)
 *     tags: [Admin]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: craftsmanId
 *         required: true
 *         schema:
 *           type: string
 *       - in: query
 *         name: period
 *         schema:
 *           type: string
 *           enum: [monthly, yearly, all]
 *         description: Report period
 *     responses:
 *       200:
 *         description: Success
 */
router.get(
  '/reports/craftsman/:craftsmanId',
  verifyToken,
  requireRole('admin', 'craftsman'),
  (req, res, next) => {
    // A craftsman can only view their own report
    if (req.user.role === 'craftsman' && req.user.id !== req.params.craftsmanId) {
      return res.status(403).json({
        error: 'Forbidden: You can only view your own report'
      });
    }
    next();
  },
  adminController.getCraftsmanReport
);

// ─── Admin Exhibition Management ──────────────────────────────────────
/**
 * GET /api/admin/exhibitions
 * Get all exhibitions with filters (admin only)
 */
router.get(
  '/exhibitions',
  verifyToken,
  requireRole('admin'),
  exhibitionController.getAdminExhibitions
);

/**
 * GET /api/admin/exhibitions/analytics
 * Get platform analytics (admin only)
 */
router.get(
  '/exhibitions/analytics',
  verifyToken,
  requireRole('admin'),
  exhibitionController.getAdminAnalytics
);

/**
 * PATCH /api/admin/exhibitions/:id/feature
 * Toggle featured status
 */
router.patch(
  '/exhibitions/:id/feature',
  verifyToken,
  requireRole('admin'),
  exhibitionController.toggleFeatured
);

/**
 * PATCH /api/admin/exhibitions/:id/status
 * Admin override status (suspend/reactivate)
 */
router.patch(
  '/exhibitions/:id/status',
  verifyToken,
  requireRole('admin'),
  exhibitionController.adminOverrideStatus
);

/**
 * POST /api/admin/exhibitions/:id/approve
 * Approve a pending exhibition
 */
router.post(
  '/exhibitions/:id/approve',
  verifyToken,
  requireRole('admin'),
  exhibitionController.approveExhibition
);

/**
 * POST /api/admin/exhibitions/:id/reject
 * Reject a pending exhibition with reason
 */
router.post(
  '/exhibitions/:id/reject',
  verifyToken,
  requireRole('admin'),
  exhibitionController.rejectExhibition
);

// ─── Admin Delivery Operations Management ──────────────────────────────
const adminDeliveryController = require('../controllers/adminDeliveryController');

router.get('/delivery/stats', verifyToken, requireRole('admin'), adminDeliveryController.getDeliveryStats);
router.get('/delivery/orders', verifyToken, requireRole('admin'), adminDeliveryController.getDeliveryOrders);
router.patch('/delivery/orders/:id/assign', verifyToken, requireRole('admin'), adminDeliveryController.assignDriverToOrder);
router.patch('/delivery/orders/:id/cancel', verifyToken, requireRole('admin'), adminDeliveryController.cancelDeliveryOrder);
router.patch('/delivery/orders/:id/status', verifyToken, requireRole('admin'), adminDeliveryController.updateDeliveryOrderStatus);

router.get('/delivery/drivers', verifyToken, requireRole('admin'), adminDeliveryController.getDeliveryDrivers);
router.get('/delivery/drivers/:id', verifyToken, requireRole('admin'), adminDeliveryController.getDriverDetails);
router.patch('/delivery/drivers/:id/verify', verifyToken, requireRole('admin'), adminDeliveryController.verifyDriver);
router.patch('/delivery/drivers/:id/suspend', verifyToken, requireRole('admin'), adminDeliveryController.suspendDriver);

router.get('/delivery/issues', verifyToken, requireRole('admin'), adminDeliveryController.getDeliveryIssues);
router.patch('/delivery/issues/:id/resolve', verifyToken, requireRole('admin'), adminDeliveryController.resolveIssue);
router.patch('/delivery/issues/:id/dismiss', verifyToken, requireRole('admin'), adminDeliveryController.dismissIssue);

module.exports = router;