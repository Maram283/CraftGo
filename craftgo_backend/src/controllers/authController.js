const User = require('../models/User');
const Role = require('../models/Role');
const UserRole = require('../models/UserRole');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const nodemailer = require('nodemailer');
require('dotenv').config();


const JWT_SECRET = process.env.JWT_SECRET;
console.log('JWT_SECRET used in authController:', JWT_SECRET);
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  },
});

exports.signup = async (req, res) => {
  try {
    const {
      name,
      email,
      password,
      roles,
      city
    } = req.body;

    if (!roles || !Array.isArray(roles) || roles.length === 0) {
      return res.status(400).json({
        error: 'At least one role is required'
      });
    }

    const foundRoles = await Role.findAll({
      where: {
        name: roles
      }
    });
    if (foundRoles.length !== roles.length) {
      return res.status(400).json({
        error: 'One or more roles are invalid'
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    let existingUser = await User.findOne({
      where: {
        email
      }
    });

    if (existingUser) {
      if (existingUser.name !== 'pending') {
        return res.status(400).json({
          error: 'Email is already in use'
        });
      }
      await existingUser.update({
        name,
        password: hashedPassword,
        city,
        otpCode: null,
        otpExpiresAt: null,
      });
      await UserRole.destroy({
        where: {
          userId: existingUser.id
        }
      });
      await UserRole.bulkCreate(
        foundRoles.map(r => ({
          userId: existingUser.id,
          roleId: r.id
        }))
      );
      const token = jwt.sign({
        id: existingUser.id
      }, JWT_SECRET, {
        expiresIn: '7d'
      });
      const userWithRoles = await User.findByPk(existingUser.id, {
        include: [{
          model: Role,
          attributes: ['name']
        }],
      });
      return res.status(201).json({
        message: 'User created successfully',
        token,
        user: {
          id: userWithRoles.id,
          name: userWithRoles.name,
          email: userWithRoles.email,
          roles: userWithRoles.Roles.map(r => r.name),
        },
      });
    }

    const newUser = await User.create({
      name,
      email,
      password: hashedPassword,
      city,
    });

    await UserRole.bulkCreate(
      foundRoles.map(r => ({
        userId: newUser.id,
        roleId: r.id
      }))
    );

    const token = jwt.sign({
      id: newUser.id
    }, JWT_SECRET, {
      expiresIn: '7d'
    });

    const userWithRoles = await User.findByPk(newUser.id, {
      include: [{
        model: Role,
        attributes: ['name']
      }],
    });

    return res.status(201).json({
      message: 'User created successfully',
      token,
      user: {
        id: userWithRoles.id,
        name: userWithRoles.name,
        email: userWithRoles.email,
        roles: userWithRoles.Roles.map(r => r.name),
      },
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Server error during signup'
    });
  }
};

exports.login = async (req, res) => {
  try {
    const {
      email,
      password
    } = req.body;

    const user = await User.findOne({
      where: {
        email
      },
      include: [{
        model: Role,
        attributes: ['name']
      }],
    });
    if (!user) {
      return res.status(404).json({
        error: 'User not found'
      });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        error: 'Invalid credentials'
      });
    }

    const token = jwt.sign({
      id: user.id
    }, JWT_SECRET, {
      expiresIn: '7d'
    });

    // ── Debug logs ──────────────────────────────────────────────────────
    console.log('Login successful for:', user.email);
    console.log('Token generated:', token.substring(0, 30) + '...');
    console.log('User roles:', user.Roles.map(r => r.name));

    res.json({
      message: 'Login successful',
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        roles: user.Roles.map(r => r.name),
      },
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Server error during login'
    });
  }
};

// ── Send OTP ─────────────────────────────────────────────────────────────
exports.sendOtp = async (req, res) => {
  try {
    const {
      email
    } = req.body;
    if (!email) {
      return res.status(400).json({
        error: 'Email is required'
      });
    }

    const otp = Math.floor(1000 + Math.random() * 9000).toString();
    const expiresAt = Date.now() + 1 * 60 * 1000;

    let user = await User.findOne({
      where: {
        email
      }
    });
    if (user) {
      await user.update({
        otpCode: otp,
        otpExpiresAt: expiresAt
      });
    } else {
      const tempPassword = await bcrypt.hash('TEMP_' + otp, 10);
      user = await User.create({
        name: 'pending',
        email,
        password: tempPassword,
        role: 'craftsman',
        otpCode: otp,
        otpExpiresAt: expiresAt,
      });
    }

    await transporter.sendMail({
      from: `"CraftGo" <${process.env.EMAIL_USER}>`,
      to: email,
      subject: 'CraftGo – رمز التحقق / Verification Code',
      html: `
        <div style="font-family:sans-serif;max-width:400px;margin:auto;padding:32px;
                    background:#0D1420;color:#fff;border-radius:16px;text-align:center;">
          <h2 style="color:#F7B500;letter-spacing:4px;">C R A F T G O</h2>
          <p style="font-size:16px;">رمز التحقق الخاص بك / Your verification code:</p>
          <h1 style="font-size:48px;letter-spacing:12px;color:#F7B500;margin:24px 0;">
            ${otp}
          </h1>
          <p style="color:#aaa;font-size:13px;">صالح لمدة دقيقة واحدة • Valid for 1 minute</p>
        </div>
      `,
    });

    res.json({
      message: 'OTP sent successfully to ' + email
    });
  } catch (error) {
    console.error('Send OTP Error:', error);
    res.status(500).json({
      error: 'Failed to send OTP email.'
    });
  }
};

exports.verifyOtp = async (req, res) => {
  try {
    const {
      email,
      otp
    } = req.body;

    if (!email || !otp) {
      return res.status(400).json({
        error: 'Email and OTP are required'
      });
    }

    const user = await User.findOne({
      where: {
        email
      }
    });

    if (!user || !user.otpCode) {
      return res.status(400).json({
        error: 'No OTP found for this email. Please request a new one.'
      });
    }

    if (Date.now() > Number(user.otpExpiresAt)) {
      await user.update({
        otpCode: null,
        otpExpiresAt: null
      });
      return res.status(400).json({
        error: 'OTP has expired. Please request a new one.'
      });
    }

    if (user.otpCode !== otp.toString().trim()) {
      return res.status(400).json({
        error: 'Invalid OTP'
      });
    }

    await user.update({
      otpCode: null,
      otpExpiresAt: null
    });
    res.json({
      message: 'OTP verified successfully'
    });
  } catch (error) {
    console.error('Verify OTP Error:', error);
    res.status(500).json({
      error: 'Server error during OTP verification'
    });
  }
};
// const User = require('../models/User');
// const bcrypt = require('bcryptjs');
// const jwt = require('jsonwebtoken');
// const nodemailer = require('nodemailer');

// // Secret key for JWT
// const JWT_SECRET = process.env.JWT_SECRET || 'super_secret_key_craftgo';

// // ── Nodemailer transporter (reuse one instance) ──────────────────────────────
// const transporter = nodemailer.createTransport({
//   service: 'gmail',
//   auth: {
//     user: process.env.EMAIL_USER,
//     pass: process.env.EMAIL_PASS,
//   },
// });

// exports.signup = async (req, res) => {
//   try {
//     const {
//       name,
//       email,
//       password,
//       roles,
//       city
//     } = req.body;

//     // roles is an array, e.g. ['customer', 'artisan']
//     if (!roles || !Array.isArray(roles) || roles.length === 0) {
//       return res.status(400).json({
//         error: 'At least one role is required'
//       });
//     }

//     // Validate that all provided roles exist
//     const foundRoles = await Role.findAll({
//       where: {
//         name: roles
//       }
//     });
//     if (foundRoles.length !== roles.length) {
//       return res.status(400).json({
//         error: 'One or more roles are invalid'
//       });
//     }

//     const hashedPassword = await bcrypt.hash(password, 10);

//     // Check for existing user (temp or permanent)
//     let existingUser = await User.findOne({
//       where: {
//         email
//       }
//     });

//     if (existingUser) {
//       // If temporary user (name === 'pending'), update; else reject
//       if (existingUser.name !== 'pending') {
//         return res.status(400).json({
//           error: 'Email is already in use'
//         });
//       }
//       // Update temp user
//       await existingUser.update({
//         name,
//         password: hashedPassword,
//         city,
//         otpCode: null,
//         otpExpiresAt: null,
//       });
//       // Remove any old roles (if any) and assign new ones
//       await UserRole.destroy({
//         where: {
//           userId: existingUser.id
//         }
//       });
//       await UserRole.bulkCreate(
//         foundRoles.map(r => ({
//           userId: existingUser.id,
//           roleId: r.id
//         }))
//       );
//       const token = jwt.sign({
//         id: existingUser.id
//       }, JWT_SECRET, {
//         expiresIn: '7d'
//       });
//       // Fetch user with roles
//       const userWithRoles = await User.findByPk(existingUser.id, {
//         include: [{
//           model: Role,
//           attributes: ['name']
//         }],
//       });
//       return res.status(201).json({
//         message: 'User created successfully',
//         token,
//         user: {
//           id: userWithRoles.id,
//           name: userWithRoles.name,
//           email: userWithRoles.email,
//           roles: userWithRoles.Roles.map(r => r.name),
//         },
//       });
//     }

//     // Brand new user
//     const newUser = await User.create({
//       name,
//       email,
//       password: hashedPassword,
//       city,
//     });

//     await UserRole.bulkCreate(
//       foundRoles.map(r => ({
//         userId: newUser.id,
//         roleId: r.id
//       }))
//     );

//     const token = jwt.sign({
//       id: newUser.id
//     }, JWT_SECRET, {
//       expiresIn: '7d'
//     });

//     const userWithRoles = await User.findByPk(newUser.id, {
//       include: [{
//         model: Role,
//         attributes: ['name']
//       }],
//     });

//     return res.status(201).json({
//       message: 'User created successfully',
//       token,
//       user: {
//         id: userWithRoles.id,
//         name: userWithRoles.name,
//         email: userWithRoles.email,
//         roles: userWithRoles.Roles.map(r => r.name),
//       },
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Server error during signup'
//     });
//   }
// };

// exports.login = async (req, res) => {
//   try {
//     const {
//       email,
//       password
//     } = req.body;

//     const user = await User.findOne({
//       where: {
//         email
//       },
//       include: [{
//         model: Role,
//         attributes: ['name']
//       }],
//     });
//     if (!user) {
//       return res.status(404).json({
//         error: 'User not found'
//       });
//     }

//     const isMatch = await bcrypt.compare(password, user.password);
//     if (!isMatch) {
//       return res.status(401).json({
//         error: 'Invalid credentials'
//       });
//     }

//     const token = jwt.sign({
//       id: user.id
//     }, JWT_SECRET, {
//       expiresIn: '7d'
//     });

//     res.json({
//       message: 'Login successful',
//       token,
//       user: {
//         id: user.id,
//         name: user.name,
//         email: user.email,
//         roles: user.Roles.map(r => r.name),
//       },
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Server error during login'
//     });
//   }
// };

// // ── Send OTP — saves to DB so survives server restarts ───────────────────────
// exports.sendOtp = async (req, res) => {
//   try {
//     const {
//       email
//     } = req.body;
//     if (!email) {
//       return res.status(400).json({
//         error: 'Email is required'
//       });
//     }

//     // Generate a 4-digit OTP
//     const otp = Math.floor(1000 + Math.random() * 9000).toString();
//     const expiresAt = Date.now() + 1 * 60 * 1000; // 1 minute

//     // Find or create a temp user placeholder to store the OTP
//     // We use a dummy password so the record is valid
//     let user = await User.findOne({
//       where: {
//         email
//       }
//     });
//     if (user) {
//       // Existing user — just update OTP fields
//       await user.update({
//         otpCode: otp,
//         otpExpiresAt: expiresAt
//       });
//     } else {
//       // New registration flow — create a temporary record
//       const tempPassword = await bcrypt.hash('TEMP_' + otp, 10);
//       user = await User.create({
//         name: 'pending',
//         email,
//         password: tempPassword,
//         role: 'craftsman',
//         otpCode: otp,
//         otpExpiresAt: expiresAt,
//       });
//     }

//     // Send the email
//     await transporter.sendMail({
//       from: `"CraftGo" <${process.env.EMAIL_USER}>`,
//       to: email,
//       subject: 'CraftGo – رمز التحقق / Verification Code',
//       html: `
//         <div style="font-family:sans-serif;max-width:400px;margin:auto;padding:32px;
//                     background:#0D1420;color:#fff;border-radius:16px;text-align:center;">
//           <h2 style="color:#F7B500;letter-spacing:4px;">C R A F T G O</h2>
//           <p style="font-size:16px;">رمز التحقق الخاص بك / Your verification code:</p>
//           <h1 style="font-size:48px;letter-spacing:12px;color:#F7B500;margin:24px 0;">
//             ${otp}
//           </h1>
//           <p style="color:#aaa;font-size:13px;">صالح لمدة دقيقة واحدة • Valid for 1 minute</p>
//         </div>
//       `,
//     });

//     res.json({
//       message: 'OTP sent successfully to ' + email
//     });
//   } catch (error) {
//     console.error('Send OTP Error:', error);
//     res.status(500).json({
//       error: 'Failed to send OTP email.'
//     });
//   }
// };

// // ── Verify OTP — reads from DB ────────────────────────────────────────────────
// exports.verifyOtp = async (req, res) => {
//   try {
//     const {
//       email,
//       otp
//     } = req.body;

//     if (!email || !otp) {
//       return res.status(400).json({
//         error: 'Email and OTP are required'
//       });
//     }

//     const user = await User.findOne({
//       where: {
//         email
//       }
//     });

//     if (!user || !user.otpCode) {
//       return res.status(400).json({
//         error: 'No OTP found for this email. Please request a new one.'
//       });
//     }

//     if (Date.now() > Number(user.otpExpiresAt)) {
//       await user.update({
//         otpCode: null,
//         otpExpiresAt: null
//       });
//       return res.status(400).json({
//         error: 'OTP has expired. Please request a new one.'
//       });
//     }

//     if (user.otpCode !== otp.toString().trim()) {
//       return res.status(400).json({
//         error: 'Invalid OTP'
//       });
//     }

//     // OTP is correct — clear it
//     await user.update({
//       otpCode: null,
//       otpExpiresAt: null
//     });
//     res.json({
//       message: 'OTP verified successfully'
//     });

//   } catch (error) {
//     console.error('Verify OTP Error:', error);
//     res.status(500).json({
//       error: 'Server error during OTP verification'
//     });
//   }
// };