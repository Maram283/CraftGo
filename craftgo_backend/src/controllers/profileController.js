const User = require('../models/User');

// GET /api/auth/me — get current user's profile
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: {
        exclude: ['password']
      }
    });
    if (!user) return res.status(404).json({
      error: 'User not found'
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({
      error: 'Failed to fetch profile'
    });
  }
};


// GET /api/auth/me — get current user's profile
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findByPk(req.user.id, {
      attributes: {
        exclude: ['password']
      }
    });
    if (!user) return res.status(404).json({
      error: 'User not found'
    });
    res.json(user);
  } catch (err) {
    res.status(500).json({
      error: 'Failed to fetch profile'
    });
  }
};

// PUT /api/auth/profile — update name, city, profileImage, phone
exports.updateProfile = async (req, res) => {
  try {
    const {
      name,
      city,
      profileImage,
      phone
    } = req.body;
    const user = await User.findByPk(req.user.id);
    if (!user) return res.status(404).json({
      error: 'User not found'
    });

    if (name) user.name = name;
    if (city) user.city = city;
    if (profileImage) user.profileImage = profileImage;
    if (phone) user.phone = phone;

    await user.save();
    const {
      password: _pw,
      ...safe
    } = user.toJSON();
    res.json({
      message: 'Profile updated successfully',
      user: safe
    });
  } catch (err) {
    res.status(500).json({
      error: 'Failed to update profile'
    });
  }
};



// // PUT /api/auth/profile — update name, city, profileImage
// exports.updateProfile = async (req, res) => {
//   try {
//     const { name, city, profileImage } = req.body;
//     const user = await User.findByPk(req.user.id);
//     if (!user) return res.status(404).json({ error: 'User not found' });

//     if (name)         user.name         = name;
//     if (city)         user.city         = city;
//     if (profileImage) user.profileImage = profileImage;

//     await user.save();
//     const { password: _pw, ...safe } = user.toJSON();
//     res.json({ message: 'Profile updated successfully', user: safe });
//   } catch (err) {
//     res.status(500).json({ error: 'Failed to update profile' });
//   }
// };