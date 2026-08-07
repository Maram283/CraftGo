const Product = require('../models/Product');
const User = require('../models/User');
const { Sequelize } = require('sequelize');

// POST /api/products
exports.createProduct = async (req, res) => {
  try {
    const { craftsmanId, titleAr, titleEn, description, price, category, imageUrl } = req.body;
    const product = await Product.create({ craftsmanId, titleAr, titleEn, description, price, category, imageUrl });
    res.status(201).json({ message: 'Product created successfully', product });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to create product' });
  }
};

// GET /api/products
exports.getAllProducts = async (req, res) => {
  try {
    const products = await Product.findAll({
      include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }]
    });
    res.json(products);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch products' });
  }
};

// GET /api/products/:id
exports.getProductById = async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id, {
      include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }]
    });
    if (!product) return res.status(404).json({ error: 'Product not found' });
    res.json(product);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch product' });
  }
};

// GET /api/products/craftsman/:craftsmanId — products of a specific craftsman
exports.getProductsByCraftsman = async (req, res) => {
  try {
    const products = await Product.findAll({
      where: { craftsmanId: req.params.craftsmanId },
      include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }]
    });
    res.json(products);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch craftsman products' });
  }
};

// PUT /api/products/:id
exports.updateProduct = async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id);
    if (!product) return res.status(404).json({ error: 'Product not found' });

    // Only the craftsman who owns it can update
    if (product.craftsmanId !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Forbidden: not your product' });
    }

    const fields = ['titleAr', 'titleEn', 'description', 'price', 'category', 'imageUrl', 'isAvailable'];
    fields.forEach(f => { if (req.body[f] !== undefined) product[f] = req.body[f]; });
    await product.save();
    res.json({ message: 'Product updated', product });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to update product' });
  }
};

// DELETE /api/products/:id
exports.deleteProduct = async (req, res) => {
  try {
    const product = await Product.findByPk(req.params.id);
    if (!product) return res.status(404).json({ error: 'Product not found' });

    if (product.craftsmanId !== req.user.id && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Forbidden: not your product' });
    }

    await product.destroy();
    res.json({ message: 'Product deleted' });
  } catch (error) {
    res.status(500).json({ error: 'Failed to delete product' });
  }
};

// GET /api/products/recommendations/:userId — 70/30 AI recommendations
exports.getRecommendations = async (req, res) => {
  try {
    const { userId } = req.params;
    const UserInteraction = require('../models/UserInteraction');

    // 1. Fetch user interactions
    const interactions = await UserInteraction.findAll({
      where: { userId },
      include: [{ model: Product, attributes: ['category'] }]
    });

    // 2. Aggregate scores by category
    const categoryScores = {};
    interactions.forEach(interaction => {
      const cat = interaction.Product?.category;
      if (cat) {
        categoryScores[cat] = (categoryScores[cat] || 0) + interaction.score;
      }
    });

    // 3. Sort categories by score (top 3)
    const topCategories = Object.keys(categoryScores)
      .sort((a, b) => categoryScores[b] - categoryScores[a])
      .slice(0, 3);

    let recommended = [];

    if (topCategories.length > 0) {
      // Personalized 70% — SQLite uses RANDOM() not RAND()
      const personalized = await Product.findAll({
        where: { category: { [Sequelize.Op.in]: topCategories }, isAvailable: true },
        include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }],
        limit: 10,
        order: Sequelize.literal('RANDOM()')
      });

      // Exploration 30% — trending from other categories
      const exploration = await Product.findAll({
        where: { category: { [Sequelize.Op.notIn]: topCategories }, isAvailable: true },
        include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }],
        limit: 4,
        order: Sequelize.literal('RANDOM()')
      });

      recommended = [...personalized, ...exploration];
      // Final shuffle
      recommended.sort(() => Math.random() - 0.5);
    } else {
      // Cold start: return newest products (trending)
      recommended = await Product.findAll({
        where: { isAvailable: true },
        include: [{ model: User, as: 'Craftsman', attributes: ['id', 'name', 'city'] }],
        limit: 14,
        order: [['createdAt', 'DESC']]
      });
    }

    res.json(recommended);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch recommendations' });
  }
};