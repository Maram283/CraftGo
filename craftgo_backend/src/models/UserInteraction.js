const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');
const Product = require('./Product');

const UserInteraction = sequelize.define('UserInteraction', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  userId: { type: DataTypes.UUID, allowNull: false, references: { model: User, key: 'id' } },
  productId: { type: DataTypes.UUID, allowNull: false, references: { model: Product, key: 'id' } },
  interactionType: { type: DataTypes.ENUM('view', 'like', 'cart', 'purchase'), allowNull: false },
  score: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 1 },
});

// Relationships
User.hasMany(UserInteraction, { foreignKey: 'userId' });
UserInteraction.belongsTo(User, { foreignKey: 'userId' });

Product.hasMany(UserInteraction, { foreignKey: 'productId' });
UserInteraction.belongsTo(Product, { foreignKey: 'productId' });

module.exports = UserInteraction;
