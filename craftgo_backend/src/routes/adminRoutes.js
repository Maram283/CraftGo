const express = require('express');
const router = express.Router();
const adminController = require('../controllers/adminController');
const { verifyToken, requireRole } = require('../middlewares/authMiddleware');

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
      return res.status(403).json({ error: 'Forbidden: You can only view your own report' });
    }
    next();
  },
  adminController.getCraftsmanReport
);

module.exports = router;
