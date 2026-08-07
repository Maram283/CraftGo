const { DataTypes } = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const Chat = sequelize.define('Chat', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  customerId: { type: DataTypes.UUID, allowNull: false, references: { model: User, key: 'id' } },
  craftsmanId: { type: DataTypes.UUID, allowNull: false, references: { model: User, key: 'id' } },
  lastMessage: { type: DataTypes.STRING },
});

// Relationships
User.hasMany(Chat, { foreignKey: 'customerId', as: 'CustomerChats' });
Chat.belongsTo(User, { foreignKey: 'customerId', as: 'Customer' });

User.hasMany(Chat, { foreignKey: 'craftsmanId', as: 'CraftsmanChats' });
Chat.belongsTo(User, { foreignKey: 'craftsmanId', as: 'Craftsman' });

module.exports = Chat;