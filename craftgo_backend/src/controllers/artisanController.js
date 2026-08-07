const {
    Op
} = require('sequelize');
const User = require('../models/User');
const ArtisanProfile = require('../models/ArtisanProfile');
const PortfolioItem = require('../models/PortfolioItem');
const Review = require('../models/Review');

// ── GET /api/artisan/all ──
exports.getAllCraftsmen = async (req, res) => {
    try {
        const artisans = await User.findAll({
            include: [{
                    model: ArtisanProfile,
                    as: 'ArtisanProfile',
                    include: [{
                        model: PortfolioItem,
                        as: 'PortfolioItems'
                    }],
                },
                {
                    model: Review,
                    as: 'artisanReviews',
                    include: [{
                        model: User,
                        as: 'customer',
                        attributes: ['id', 'name']
                    }], // ✅ include reviewer name
                },
            ],
        });
        const filtered = artisans.filter(u => u.ArtisanProfile !== null);
        res.json(filtered);
    } catch (error) {
        console.error(error);
        res.status(500).json({
            error: 'Failed to fetch craftsmen'
        });
    }
};

// ── GET /api/artisan/profile/:id ──
exports.getCraftsmanProfile = async (req, res) => {
    try {
        const {
            id
        } = req.params;
        const user = await User.findByPk(id, {
            include: [{
                    model: ArtisanProfile,
                    as: 'ArtisanProfile',
                    include: [{
                        model: PortfolioItem,
                        as: 'PortfolioItems'
                    }],
                },
                {
                    model: Review,
                    as: 'artisanReviews',
                    include: [{
                        model: User,
                        as: 'customer',
                        attributes: ['id', 'name']
                    }], // ✅ include reviewer name
                },
            ],
        });
        if (!user) return res.status(404).json({
            error: 'Craftsman not found'
        });
        res.json(user);
    } catch (error) {
        console.error(error);
        res.status(500).json({
            error: 'Failed to fetch craftsman profile'
        });
    }
};