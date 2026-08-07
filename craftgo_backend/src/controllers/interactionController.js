const UserInteraction = require('../models/UserInteraction');
const Product = require('../models/Product');
const User = require('../models/User');

exports.logInteraction = async (req, res) => {
  try {
    const { productId, interactionType } = req.body;
    const userId = req.user.id;

    if (!productId || !interactionType) {
      return res.status(400).json({ error: 'Missing required fields' });
    }

    let score = 1;
    switch (interactionType) {
      case 'view': score = 1; break;
      case 'like': score = 5; break;
      case 'cart': score = 10; break;
      case 'purchase': score = 20; break;
      default: return res.status(400).json({ error: 'Invalid interaction type' });
    }

    const interaction = await UserInteraction.create({
      userId,
      productId,
      interactionType,
      score,
    });

    res.status(201).json(interaction);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

exports.getUserInteractions = async (req, res) => {
  try {
    const userId = req.user.id;
    const interactions = await UserInteraction.findAll({
      where: { userId },
      include: [
        { model: Product, include: [{ model: User, as: 'Craftsman', attributes: ['name'] }] }
      ],
      order: [['createdAt', 'DESC']]
    });
    res.json(interactions);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch interactions' });
  }
};
