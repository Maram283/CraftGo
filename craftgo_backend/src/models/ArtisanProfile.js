const {
    DataTypes
} = require('sequelize');
const sequelize = require('../config/database');
const User = require('./User');

const ArtisanProfile = sequelize.define('ArtisanProfile', {
    id: {
        type: DataTypes.UUID,
        defaultValue: DataTypes.UUIDV4,
        primaryKey: true,
    },
    userId: {
        type: DataTypes.UUID,
        allowNull: false,
        unique: true,
        references: {
            model: User,
            key: 'id'
        },
    },
    bio: {
        type: DataTypes.TEXT,
    },
    experienceYears: {
        type: DataTypes.INTEGER,
        defaultValue: 0,
    },
    primaryCategory: {
        type: DataTypes.STRING,
    },
    additionalCategories: {
        type: DataTypes.JSON, // array of strings
        defaultValue: [],
    },
    isVerified: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
    },
    trustedHands: {
        type: DataTypes.BOOLEAN,
        defaultValue: false,
    },
    priceRange: {
        type: DataTypes.STRING, // e.g., "50-200"
    },
    specializations: {
        type: DataTypes.JSON, // array of strings
        defaultValue: [],
    },
});

// Associations
User.hasOne(ArtisanProfile, {
    foreignKey: 'userId'
});
ArtisanProfile.belongsTo(User, {
    foreignKey: 'userId'
});

module.exports = ArtisanProfile;