const express = require('express');
const router = express.Router();
const aiController = require('../controllers/aiController');
const {
    verifyToken
} = require('../middlewares/authMiddleware');

/**
 * @swagger
 * /api/ai/generate-apology:
 *   post:
 *     summary: Generate a professional apology letter using AI
 *     tags: [AI Services]
 */
router.post('/generate-apology', verifyToken, aiController.generateApology);

/**
 * @swagger
 * /api/ai/predict-exhibition/{exhibitionId}:
 *   get:
 *     summary: Predict exhibition attendance and sales forecast using AI
 *     tags: [AI Services]
 */
router.get('/predict-exhibition/:exhibitionId', verifyToken, aiController.predictExhibition);

/**
 * @swagger
 * /api/ai/trust-score/{exhibitionId}:
 *   get:
 *     summary: Analyze trust score and verification details for an exhibition
 *     tags: [AI Services]
 */
router.get('/trust-score/:exhibitionId', verifyToken, aiController.analyzeTrustScore);

/**
 * @swagger
 * /api/ai/match-standby/{exhibitionId}:
 *   get:
 *     summary: AI match the best replacement from standby list
 *     tags: [AI Services]
 */
router.get('/match-standby/:exhibitionId', verifyToken, aiController.matchStandby);

/**
 * @swagger
 * /api/ai/validate-bio:
 *   post:
 *     summary: Validate a craftsman's bio for professionalism using AI
 *     tags: [AI Services]
 */
router.post('/validate-bio', aiController.validateBio);

/**
 * @swagger
 * /api/ai/suggest-capacities:
 *   post:
 *     summary: Suggest capacity distribution based on exhibition description
 *     tags: [AI Services]
 */
router.post('/suggest-capacities', verifyToken, aiController.suggestCapacities);

/**
 * @swagger
 * /api/ai/analyze-demand:
 *   post:
 *     summary: Analyze real market demand using interaction data from DB
 *     tags: [AI Services]
 */
router.post('/analyze-demand', verifyToken, aiController.analyzeDemand);

/**
 * @swagger
 * /api/ai/screen-candidates:
 *   post:
 *     summary: Screen and rank craftsmen applying for a specific category
 *     tags: [AI Services]
 */
router.post('/screen-candidates', verifyToken, aiController.screenCandidates);

/**
 * @swagger
 * /api/ai/analyze-order:
 *   post:
 *     summary: Analyze a custom order request using AI — suggests category, price range, and suitable artisans
 *     tags: [AI Services]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               text:
 *                 type: string
 *                 description: Customer's textual description of the product they want
 *               hasImage:
 *                 type: boolean
 *                 description: Whether a reference image was uploaded
 *               hasDrawing:
 *                 type: boolean
 *                 description: Whether the customer provided a hand drawing
 *               imageDescription:
 *                 type: string
 *                 description: AI-extracted description of the uploaded image (optional)
 *     responses:
 *       200:
 *         description: AI analysis result with category, price range, artisans, and products
 */
router.post('/analyze-order', aiController.analyzeOrder);

/**
 * @swagger
 * /api/ai/generate-bio:
 *   post:
 *     summary: Generate a professional bio for a craftsman using AI
 *     tags: [AI Services]
 */
router.post('/generate-bio', aiController.generateBio);

/**
 * @swagger
 * /api/ai/estimate-delivery:
 *   post:
 *     summary: Estimate delivery time and cost for a given order using AI
 *     tags: [AI Services]
 */
router.post('/estimate-delivery', aiController.estimateDeliveryInfo);

module.exports = router;