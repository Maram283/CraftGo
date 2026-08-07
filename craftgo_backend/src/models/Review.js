const {
    DataTypes
} = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');
const Order = require('./Order'); // optional

const Review = sequelize.define('Review', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    artisanId: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: User,
            key: 'id'
        },
    },
    customerId: {
        type: DataTypes.UUID,
        allowNull: false,
        references: {
            model: User,
            key: 'id'
        },
    },
    orderId: {
        type: DataTypes.UUID,
        allowNull: true,
        references: {
            model: Order,
            key: 'id'
        },
    },
    rating: {
        type: DataTypes.INTEGER,
        allowNull: false,
        validate: {
            min: 1,
            max: 5
        },
    },
    commentAr: {
        type: DataTypes.TEXT,
    },
    commentEn: {
        type: DataTypes.TEXT,
    },
    createdAt: {
        type: DataTypes.DATE,
        defaultValue: DataTypes.NOW,
    },
});

// Associations
User.hasMany(Review, {
    foreignKey: 'artisanId',
    as: 'artisanReviews'
});
Review.belongsTo(User, {
    foreignKey: 'artisanId',
    as: 'artisan'
});

User.hasMany(Review, {
    foreignKey: 'customerId',
    as: 'customerReviews'
});
Review.belongsTo(User, {
    foreignKey: 'customerId',
    as: 'customer'
});

Order.hasMany(Review, {
    foreignKey: 'orderId'
});
Review.belongsTo(Order, {
    foreignKey: 'orderId'
});

module.exports = Review;