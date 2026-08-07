const Order = require('../models/Order');
const Product = require('../models/Product');
const User = require('../models/User');

// POST /api/orders
exports.createOrder = async (req, res) => {
  try {
    const { customerId, productId, deliveryAddress } = req.body;

    const product = await Product.findByPk(productId);
    if (!product) return res.status(404).json({ error: 'Product not found' });

    const order = await Order.create({
      customerId,
      productId,
      totalPrice: product.price,
      deliveryAddress
    });

    res.status(201).json({ message: 'Order placed successfully', order });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to create order' });
  }
};

// GET /api/orders/customer/:userId
exports.getOrdersByUser = async (req, res) => {
  try {
    const { userId } = req.params;
    const orders = await Order.findAll({
      where: { customerId: userId },
      include: [
        { model: Product, include: [{ model: User, as: 'Craftsman', attributes: ['name', 'city'] }] }
      ],
      order: [['createdAt', 'DESC']]
    });
    res.json(orders);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch orders' });
  }
};

// GET /api/orders/craftsman/:craftsmanId — orders for a craftsman's products
exports.getOrdersByCraftsman = async (req, res) => {
  try {
    const { craftsmanId } = req.params;
    const orders = await Order.findAll({
      include: [
        {
          model: Product,
          where: { craftsmanId },
          include: [{ model: User, as: 'Craftsman', attributes: ['name'] }]
        },
        { model: User, as: 'Customer', attributes: ['name', 'email', 'city'] }
      ],
      order: [['createdAt', 'DESC']]
    });
    res.json(orders);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to fetch craftsman orders' });
  }
};

// PATCH /api/orders/:id/status — update order status
exports.updateOrderStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatuses = ['pending', 'accepted', 'in_progress', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ error: `Invalid status. Must be one of: ${validStatuses.join(', ')}` });
    }

    const order = await Order.findByPk(id, {
      include: [{ model: Product }]
    });
    if (!order) return res.status(404).json({ error: 'Order not found' });

    // Only the craftsman of the product or admin can change status
    if (req.user.role !== 'admin' && order.Product.craftsmanId !== req.user.id) {
      return res.status(403).json({ error: 'Forbidden: not your order to manage' });
    }

    order.status = status;
    await order.save();
    res.json({ message: `Order status updated to '${status}'`, order });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to update order status' });
  }
};

// GET /api/orders/:id — single order detail
exports.getOrderById = async (req, res) => {
  try {
    const order = await Order.findByPk(req.params.id, {
      include: [
        { model: Product, include: [{ model: User, as: 'Craftsman', attributes: ['name', 'city'] }] },
        { model: User, as: 'Customer', attributes: ['name', 'email'] }
      ]
    });
    if (!order) return res.status(404).json({ error: 'Order not found' });
    res.json(order);
  } catch (error) {
    res.status(500).json({ error: 'Failed to fetch order' });
  }
};