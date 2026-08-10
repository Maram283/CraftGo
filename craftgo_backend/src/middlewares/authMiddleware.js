// authMiddleware.js
require('dotenv').config();
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Role = require('../models/Role');
const JWT_SECRET = (process.env.JWT_SECRET || 'super_secret_key_craftgo').trim();

console.log('JWT_SECRET used in middleware:', JWT_SECRET);

const verifyToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  console.log('Auth Header:', authHeader);

  const token = authHeader && authHeader.split(' ')[1];
  console.log('Token extracted:', token ? token.substring(0, 30) + '...' : 'null');

  if (!token) {
    console.log('No token provided');
    return res.status(401).json({
      error: 'Access denied. No token provided.'
    });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    console.log('Token verified, user:', decoded);
    req.user = decoded;
    next();
  } catch (err) {
    console.log('Invalid token:', err.message);
    return res.status(403).json({
      error: 'Invalid or expired token.'
    });
  }
};

const requireRole = (...roles) => {
  return async (req, res, next) => {
    if (!req.user || !req.user.id) {
      return res.status(401).json({
        error: 'Unauthorized'
      });
    }

    try {
      // Fetch user with roles (associations must be defined in server.js)
      const user = await User.findByPk(req.user.id, {
        include: [{
          model: Role,
          through: {
            attributes: []
          }
        }]
      });
      if (!user) {
        return res.status(401).json({
          error: 'User not found'
        });
      }
      const roleNames = user.Roles.map(r => r.name);
      const hasRole = roles.some(role => roleNames.includes(role));
      if (!hasRole) {
        return res.status(403).json({
          error: `Access denied. Required role: ${roles.join(' or ')}.`
        });
      }
      next();
    } catch (err) {
      console.error('Role check error:', err);
      return res.status(500).json({
        error: 'Server error'
      });
    }
  };
};

module.exports = {
  verifyToken,
  requireRole
};

// // Load environment variables
// require('dotenv').config();
// // authMiddleware.js
// const {
//   UserRole
// } = require('../models/UserRole');
// const {
//   Role
// } = require('../models/Role');
// const jwt = require('jsonwebtoken');
// const JWT_SECRET = (process.env.JWT_SECRET || 'super_secret_key_craftgo').trim();

// console.log('JWT_SECRET used in middleware:', JWT_SECRET); // Debug

// const verifyToken = (req, res, next) => {
//   const authHeader = req.headers['authorization'];
//   console.log('Auth Header:', authHeader);

//   const token = authHeader && authHeader.split(' ')[1];
//   console.log('Token extracted:', token ? token.substring(0, 30) + '...' : 'null');

//   if (!token) {
//     console.log('No token provided');
//     return res.status(401).json({
//       error: 'Access denied. No token provided.'
//     });
//   }

//   try {
//     const decoded = jwt.verify(token, JWT_SECRET);
//     console.log('Token verified, user:', decoded);
//     req.user = decoded;
//     next();
//   } catch (err) {
//     console.log('Invalid token:', err.message);
//     return res.status(403).json({
//       error: 'Invalid or expired token.'
//     });
//   }
// };


// const requireRole = (...roles) => {
//   return async (req, res, next) => {
//     if (!req.user || !req.user.id) {
//       return res.status(401).json({
//         error: 'Unauthorized'
//       });
//     }

//     try {
//       // Fetch user's roles from DB
//       const userRoles = await UserRole.findAll({
//         where: {
//           userId: req.user.id
//         },
//         include: [{
//           model: Role,
//           attributes: ['name']
//         }]
//       });

//       const roleNames = userRoles.map(ur => ur.Role.name);
//       const hasRole = roles.some(role => roleNames.includes(role));

//       if (!hasRole) {
//         return res.status(403).json({
//           error: `Access denied. Required role: ${roles.join(' or ')}.`
//         });
//       }

//       next();
//     } catch (err) {
//       console.error('Role check error:', err);
//       return res.status(500).json({
//         error: 'Server error'
//       });
//     }
//   };
// };
// module.exports = {
//   verifyToken,
//   requireRole
// };