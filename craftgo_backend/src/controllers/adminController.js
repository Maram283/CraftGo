const User = require('../models/User');
const Exhibition = require('../models/Exhibition');
const Product = require('../models/Product');
const Order = require('../models/Order');

exports.getStats = async (req, res) => {
  try {
    const totalUsers = await User.count();
    
    // Count roles
    const customers = await User.count({ where: { role: 'customer' } });
    const craftsmen = await User.count({ where: { role: 'craftsman' } });
    const exhibitionOwners = await User.count({ where: { role: 'exhibition_owner' } });
    const admins = await User.count({ where: { role: 'admin' } });

    const totalExhibitions = await Exhibition.count();
    const totalProducts = await Product.count();
    const totalOrders = await Order.count();

    // Calculate total revenue
    const orders = await Order.findAll();
    const revenue = orders.reduce((sum, o) => sum + (o.totalPrice || 0), 0);

    res.json({
      stats: {
        totalUsers,
        roles: {
          customer: customers,
          craftsman: craftsmen,
          exhibition_owner: exhibitionOwners,
          admin: admins
        },
        totalExhibitions,
        totalProducts,
        totalOrders,
        revenue
      }
    });
  } catch (error) {
    console.error('Error fetching admin stats:', error);
    res.status(500).json({ error: 'Failed to retrieve system statistics' });
  }
};

exports.getCraftsmanReport = async (req, res) => {
  try {
    const { craftsmanId } = req.params;
    const { period = 'all' } = req.query; // 'monthly', 'yearly', 'all'
    const { Op } = require('sequelize');

    const craftsman = await User.findByPk(craftsmanId);
    if (!craftsman || craftsman.role !== 'craftsman') {
      return res.status(404).json({ error: 'Craftsman not found' });
    }

    let dateFilter = {};
    const now = new Date();
    if (period === 'monthly') {
      const firstDay = new Date(now.getFullYear(), now.getMonth(), 1);
      dateFilter = { createdAt: { [Op.gte]: firstDay } };
    } else if (period === 'yearly') {
      const firstDay = new Date(now.getFullYear(), 0, 1);
      dateFilter = { createdAt: { [Op.gte]: firstDay } };
    }

    const products = await Product.findAll({ where: { craftsmanId } });
    const productIds = products.map(p => p.id);

    const orders = await Order.findAll({
      where: {
        productId: { [Op.in]: productIds },
        ...dateFilter
      }
    });

    const totalSales = orders.reduce((sum, o) => sum + (o.totalPrice || 0), 0);
    const completedOrders = orders.filter(o => o.status === 'completed').length;
    const pendingOrders = orders.filter(o => o.status === 'pending').length;
    const cancelledOrders = orders.filter(o => o.status === 'cancelled').length;

    res.json({
      success: true,
      craftsman: {
        id: craftsman.id,
        name: craftsman.name,
        email: craftsman.email,
        city: craftsman.city
      },
      period,
      report: {
        totalProducts: products.length,
        totalOrders: orders.length,
        completedOrders,
        pendingOrders,
        cancelledOrders,
        totalSales
      }
    });
  } catch (error) {
    console.error('Error generating craftsman report:', error);
    res.status(500).json({ error: 'Failed to generate report' });
  }
};
