// const {
//   DataTypes
// } = require('sequelize');
// const sequelize = require('../config/database');

// const User = sequelize.define('User', {
//   id: {
//     type: DataTypes.UUID,
//     defaultValue: DataTypes.UUIDV4,
//     primaryKey: true,
//   },
//   name: {
//     type: DataTypes.STRING,
//     allowNull: false,
//   },
//   email: {
//     type: DataTypes.STRING,
//     allowNull: false,
//     unique: true,
//   },
//   password: {
//     type: DataTypes.STRING,
//     allowNull: false,
//   },
//   city: DataTypes.STRING,
//   profileImage: DataTypes.STRING,
//   otpCode: DataTypes.STRING,
//   otpExpiresAt: DataTypes.BIGINT,
// });

// module.exports = User;
// craftgo_backend/src/models/User.js
const {
  DataTypes
} = require('sequelize');
const sequelize = require('../config/database');

const User = sequelize.define('User', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  name: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  email: {
    type: DataTypes.STRING,
    allowNull: false,
    unique: true,
  },
  password: {
    type: DataTypes.STRING,
    allowNull: false,
  },
  city: DataTypes.STRING,
  profileImage: DataTypes.STRING,
  phone: {
    type: DataTypes.STRING,
    allowNull: true
  },
  otpCode: DataTypes.STRING,
  otpExpiresAt: DataTypes.BIGINT,
});

module.exports = User;