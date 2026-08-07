const express = require('express');
const router = express.Router();
const productController = require('../controllers/productController');
const { verifyToken } = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/products:
 *   post:
 *     summary: Add a new product (Craftsmen only)
 *     tags: [Products]
 *     security:
 *       - bearerAuth: []
 */
router.post('/', verifyToken, productController.createProduct);

/**
 * @swagger
 * /api/products:
 *   get:
 *     summary: Get all available products
 *     tags: [Products]
 */
router.get('/', productController.getAllProducts);

/**
 * @swagger
 * /api/products/recommendations/{userId}:
 *   get:
 *     summary: Get AI personalized recommendations for a user (70/30 algorithm)
 *     tags: [Products]
 */
router.get('/recommendations/:userId', productController.getRecommendations);

/**
 * @swagger
 * /api/products/craftsman/{craftsmanId}:
 *   get:
 *     summary: Get all products by a specific craftsman
 *     tags: [Products]
 */
router.get('/craftsman/:craftsmanId', productController.getProductsByCraftsman);

/**
 * @swagger
 * /api/products/{id}:
 *   get:
 *     summary: Get a single product by ID
 *     tags: [Products]
 */
router.get('/:id', productController.getProductById);

/**
 * @swagger
 * /api/products/{id}:
 *   put:
 *     summary: Update a product (owner craftsman or admin)
 *     tags: [Products]
 *     security:
 *       - bearerAuth: []
 */
router.put('/:id', verifyToken, productController.updateProduct);

/**
 * @swagger
 * /api/products/{id}:
 *   delete:
 *     summary: Delete a product (owner craftsman or admin)
 *     tags: [Products]
 *     security:
 *       - bearerAuth: []
 */
router.delete('/:id', verifyToken, productController.deleteProduct);

module.exports = router;