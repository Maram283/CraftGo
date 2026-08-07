const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const Product = sequelize.define('Product', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  craftsmanId: { type: DataTypes.UUID, allowNull: false, references: { model: User, key: 'id' } },
  titleAr: { type: DataTypes.STRING, allowNull: false },
  titleEn: { type: DataTypes.STRING, allowNull: false },
  description: { type: DataTypes.TEXT },
  price: { type: DataTypes.DECIMAL(10, 2), allowNull: false },
  category: { type: DataTypes.STRING },
  imageUrl: { type: DataTypes.STRING },
  isAvailable: { type: DataTypes.BOOLEAN, defaultValue: true },
});

User.hasMany(Product, { foreignKey: 'craftsmanId' });
Product.belongsTo(User, { foreignKey: 'craftsmanId', as: 'Craftsman' });

module.exports = Product;