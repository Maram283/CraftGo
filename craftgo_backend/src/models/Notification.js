const {
    DataTypes
} = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const Notification = sequelize.define('Notification', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    userId: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: User,
            key: 'id'
        },
    },
    title: {
        type: DataTypes.STRING,
        allowNull: false,
    },
    titleEn: {
        type: DataTypes.STRING,
        allowNull: true,
    },
    body: {
        type: DataTypes.TEXT,
        allowNull: false,
    },
    bodyEn: {
        type: DataTypes.TEXT,
        allowNull: true,
    },
    type: {
        type: DataTypes.ENUM('order_update', 'delivery', 'system', 'earnings'),
        defaultValue: 'system',
    },
    isRead: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
    },
    metadata: {
        type: DataTypes.JSON, // Can store extra context like { orderId: '123' }
        allowNull: true,
    },
});

User.hasMany(Notification, {
    foreignKey: 'userId',
    as: 'notifications'
});
Notification.belongsTo(User, {
    foreignKey: 'userId',
    as: 'user'
});

module.exports = Notification;