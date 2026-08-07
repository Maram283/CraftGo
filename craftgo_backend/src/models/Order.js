const {
  DataTypes
} = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');
const Product = require('./Product');

const Order = sequelize.define('Order', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  customerId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: User,
      key: 'id'
    },
  },
  craftsmanId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: User,
      key: 'id'
    },
  },
  productId: {
    type: DataTypes.UUID,
    allowNull: false,
    references: {
      model: Product,
      key: 'id'
    },
  },
  status: {
    type: DataTypes.ENUM('pending', 'accepted', 'in_progress', 'completed', 'cancelled'),
    defaultValue: 'pending',
  },
  totalAmount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
  },
  shippingAddress: {
    type: DataTypes.STRING,
  },
});

// ── Associations ──────────────────────────────────────────────
User.hasMany(Order, {
  foreignKey: 'customerId',
  as: 'customerOrders'
});
Order.belongsTo(User, {
  foreignKey: 'customerId',
  as: 'customer'
});

User.hasMany(Order, {
  foreignKey: 'craftsmanId',
  as: 'craftsmanOrders'
});
Order.belongsTo(User, {
  foreignKey: 'craftsmanId',
  as: 'craftsman'
});

Product.hasMany(Order, {
  foreignKey: 'productId'
});
Order.belongsTo(Product, {
  foreignKey: 'productId'
});

module.exports = Order;