const {
    Op
} = require('sequelize');
const User = require('../models/User');
const ArtisanProfile = require('../models/ArtisanProfile');
const PortfolioItem = require('../models/PortfolioItem');
const Review = require('../models/Review');
const Order = require('../models/Order');
const UserInteraction = require('../models/UserInteraction');
const FavoriteArtisan = require('../models/FavoriteArtisan');

// ─── GET Profile + Stats ────────────────────────────────────────────────
exports.getProfile = async (req, res) => {
    try {
        const {
            id
        } = req.params; // artisan user ID

        // 1. Fetch user + artisan profile
        const user = await User.findByPk(id, {
            include: [{
                model: ArtisanProfile,
                as: 'ArtisanProfile'
            }, ],
        });

        if (!user) {
            return res.status(404).json({
                error: 'User not found'
            });
        }

        // 2. Compute stats
        const artisanId = user.id;

        // Completed orders count & total earnings
        const completedOrders = await Order.findAll({
            where: {
                craftsmanId: artisanId,
                status: 'completed'
            },
        });
        const totalCompleted = completedOrders.length;
        const totalEarnings = completedOrders.reduce((sum, o) => sum + parseFloat(o.totalAmount || 0), 0);

        // Average rating
        const reviews = await Review.findAll({
            where: {
                artisanId: artisanId
            },
            attributes: ['rating'],
        });
        let avgRating = 0;
        if (reviews.length > 0) {
            const sum = reviews.reduce((s, r) => s + r.rating, 0);
            avgRating = parseFloat((sum / reviews.length).toFixed(1));
        }

        // Views: sum of scores from interactions on the artisan's products
        const products = await Product.findAll({
            where: {
                craftsmanId: artisanId
            },
            attributes: ['id'],
        });
        const productIds = products.map(p => p.id);
        let totalViews = 0;
        if (productIds.length > 0) {
            const interactions = await UserInteraction.findAll({
                where: {
                    productId: {
                        [Op.in]: productIds
                    },
                    interactionType: 'view',
                },
                attributes: ['score'],
            });
            totalViews = interactions.reduce((s, i) => s + (i.score || 0), 0);
        }

        // 3. Build response
        const profile = user.ArtisanProfile || {};
        res.json({
            id: user.id,
            name: user.name,
            email: user.email,
            city: user.city,
            profileImage: user.profileImage,
            bio: profile.bio || '',
            experienceYears: profile.experienceYears || 0,
            primaryCategory: profile.primaryCategory || '',
            additionalCategories: profile.additionalCategories || [],
            isVerified: profile.isVerified || false,
            trustedHands: profile.trustedHands || false,
            priceRange: profile.priceRange || '',
            specializations: profile.specializations || [],
            stats: {
                earnings: totalEarnings,
                rating: avgRating,
                completedOrders: totalCompleted,
                views: totalViews,
            },
            artisanProfileId: profile.id,
        });
    } catch (error) {
        console.error('Error in getProfile:', error);
        res.status(500).json({
            error: 'Failed to fetch profile'
        });
    }
};

// ─── UPDATE Profile ─────────────────────────────────────────────────────
exports.updateProfile = async (req, res) => {
    try {
        const {
            id
        } = req.params; // artisan user ID
        const {
            name,
            city,
            bio,
            experienceYears,
            primaryCategory,
            additionalCategories,
            priceRange,
            specializations,
            profileImage,
        } = req.body;

        // Only allow the user themselves or admin
        if (req.user.id !== id && req.user.role !== 'admin') {
            return res.status(403).json({
                error: 'Forbidden: You can only update your own profile'
            });
        }

        // Update User
        const user = await User.findByPk(id);
        if (!user) {
            return res.status(404).json({
                error: 'User not found'
            });
        }
        if (name) user.name = name;
        if (city) user.city = city;
        if (profileImage) user.profileImage = profileImage;
        await user.save();

        // Find or create ArtisanProfile
        let profile = await ArtisanProfile.findOne({
            where: {
                userId: id
            }
        });
        if (!profile) {
            profile = await ArtisanProfile.create({
                userId: id
            });
        }

        // Update fields
        if (bio !== undefined) profile.bio = bio;
        if (experienceYears !== undefined) profile.experienceYears = experienceYears;
        if (primaryCategory !== undefined) profile.primaryCategory = primaryCategory;
        if (additionalCategories !== undefined) profile.additionalCategories = additionalCategories;
        if (priceRange !== undefined) profile.priceRange = priceRange;
        if (specializations !== undefined) profile.specializations = specializations;
        await profile.save();

        // Fetch updated profile
        const updated = await User.findByPk(id, {
            include: [{
                model: ArtisanProfile,
                as: 'ArtisanProfile'
            }],
        });

        res.json({
            message: 'Profile updated successfully',
            profile: {
                id: updated.id,
                name: updated.name,
                city: updated.city,
                profileImage: updated.profileImage,
                ...updated.ArtisanProfile.toJSON(),
            },
        });
    } catch (error) {
        console.error('Error in updateProfile:', error);
        res.status(500).json({
            error: 'Failed to update profile'
        });
    }
};

// ─── GET Portfolio ──────────────────────────────────────────────────────
exports.getPortfolio = async (req, res) => {
    try {
        const {
            id
        } = req.params; // artisan user ID

        // Get the artisan profile
        const profile = await ArtisanProfile.findOne({
            where: {
                userId: id
            }
        });
        if (!profile) {
            return res.json([]); // no portfolio yet
        }

        const items = await PortfolioItem.findAll({
            where: {
                artisanProfileId: profile.id
            },
            order: [
                ['createdAt', 'DESC']
            ],
        });
        res.json(items);
    } catch (error) {
        console.error('Error in getPortfolio:', error);
        res.status(500).json({
            error: 'Failed to fetch portfolio'
        });
    }
};

// ─── ADD Portfolio Item ────────────────────────────────────────────────
exports.addPortfolioItem = async (req, res) => {
    console.log('✅ addPortfolioItem called');
    try {
        const {
            userId,
            titleAr,
            titleEn,
            descriptionAr,
            descriptionEn,
            imageUrl
        } = req.body; // change to userId
        console.log('📦 Received data:', {
            userId,
            titleAr,
            titleEn
        });

        if (!userId) {
            return res.status(400).json({
                error: 'userId is required'
            });
        }

        // Find the artisan profile by userId
        const profile = await ArtisanProfile.findOne({
            where: {
                userId
            }
        });
        if (!profile) {
            return res.status(404).json({
                error: 'Artisan profile not found for this user'
            });
        }
        if (profile.userId !== req.user.id && req.user.role !== 'admin') {
            return res.status(403).json({
                error: 'Forbidden'
            });
        }

        const item = await PortfolioItem.create({
            artisanProfileId: profile.id,
            titleAr,
            titleEn,
            descriptionAr,
            descriptionEn,
            imageUrl,
        });
        console.log('✅ Portfolio item created:', item.id);
        return res.status(201).json(item);
    } catch (error) {
        console.error('❌ Error in addPortfolioItem:', error);
        return res.status(500).json({
            error: 'Failed to add portfolio item',
            details: error.message
        });
    }
};
// ─── DELETE Portfolio Item ─────────────────────────────────────────────
exports.deletePortfolioItem = async (req, res) => {
    try {
        const {
            itemId
        } = req.params;

        const item = await PortfolioItem.findByPk(itemId, {
            include: [{
                model: ArtisanProfile,
                attributes: ['userId']
            }],
        });
        if (!item) {
            return res.status(404).json({
                error: 'Portfolio item not found'
            });
        }

        // Check ownership
        if (item.ArtisanProfile.userId !== req.user.id && req.user.role !== 'admin') {
            return res.status(403).json({
                error: 'Forbidden: You can only delete your own items'
            });
        }

        await item.destroy();
        res.json({
            message: 'Portfolio item deleted successfully'
        });
    } catch (error) {
        console.error('Error in deletePortfolioItem:', error);
        res.status(500).json({
            error: 'Failed to delete portfolio item'
        });
    }
};

// ─── GET Reviews (with pagination) ────────────────────────────────────
exports.getReviews = async (req, res) => {
    try {
        const {
            id
        } = req.params; // artisan user ID
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 10;
        const offset = (page - 1) * limit;

        const {
            count,
            rows
        } = await Review.findAndCountAll({
            where: {
                artisanId: id
            },
            include: [{
                model: User,
                as: 'customer',
                attributes: ['id', 'name']
            }, ],
            order: [
                ['createdAt', 'DESC']
            ],
            limit,
            offset,
        });

        res.json({
            reviews: rows,
            total: count,
            page,
            totalPages: Math.ceil(count / limit),
        });
    } catch (error) {
        console.error('Error in getReviews:', error);
        res.status(500).json({
            error: 'Failed to fetch reviews'
        });
    }
};

// ─── GET All Craftsmen ──────────────────────────────────────────────────
exports.getAllCraftsmen = async (req, res) => {
    try {
        const users = await User.findAll({
            include: [{
                model: ArtisanProfile,
                as: 'ArtisanProfile'
            }],
            attributes: ['id', 'name', 'email', 'phone', 'city']
        });

        res.json(users.filter(u => u.ArtisanProfile != null));
    } catch (error) {
        console.error('Failed to fetch craftsmen:', error);
        res.status(500).json({ error: 'Failed to fetch craftsmen' });
    }
};

// ─── ADD Favorite Artisan ────────────────────────────────────────────────
exports.addFavoriteArtisan = async (req, res) => {
    try {
        const userId = req.user.id;
        const { artisanId } = req.body;
        if (!artisanId) {
            return res.status(400).json({ error: 'artisanId is required' });
        }
        const [favorite, created] = await FavoriteArtisan.findOrCreate({
            where: { userId, artisanId },
            defaults: { userId, artisanId },
        });
        res.status(201).json({ message: 'Artisan favorited', favorite, created });
    } catch (error) {
        console.error('Error in addFavoriteArtisan:', error);
        res.status(500).json({ error: 'Failed to favorite artisan' });
    }
};

// ─── REMOVE Favorite Artisan ─────────────────────────────────────────────
exports.removeFavoriteArtisan = async (req, res) => {
    try {
        const userId = req.user.id;
        const { artisanId } = req.params;
        await FavoriteArtisan.destroy({
            where: { userId, artisanId },
        });
        res.json({ message: 'Artisan removed from favorites' });
    } catch (error) {
        console.error('Error in removeFavoriteArtisan:', error);
        res.status(500).json({ error: 'Failed to remove favorite artisan' });
    }
};

// ─── GET Favorite Artisans ───────────────────────────────────────────────
exports.getFavoriteArtisans = async (req, res) => {
    try {
        const userId = req.user.id;
        const favorites = await FavoriteArtisan.findAll({
            where: { userId },
            include: [
                {
                    model: User,
                    as: 'artisan',
                    attributes: ['id', 'name', 'email', 'city', 'profileImage'],
                    include: [
                        {
                            model: ArtisanProfile,
                            as: 'ArtisanProfile',
                        },
                    ],
                },
            ],
        });
        const result = favorites.map(f => {
            const a = f.artisan;
            if (!a) return null;
            const profile = a.ArtisanProfile || {};
            return {
                id: a.id,
                name: a.name,
                city: a.city,
                phone: a.phone,
                email: a.email,
                craft: profile.primaryCategory || 'حرفي',
                craftEn: profile.primaryCategory || 'Artisan',
                categoryAr: profile.primaryCategory || 'حرفي',
                categoryEn: profile.primaryCategory || 'Artisan',
                rating: 5.0,
                jobs: profile.experienceYears || 0,
                bio: profile.bio || '',
                isAvailable: true,
                specializations: profile.specializations || [],
            };
        }).filter(Boolean);

        res.json(result);
    } catch (error) {
        console.error('Error in getFavoriteArtisans:', error);
        res.status(500).json({ error: 'Failed to fetch favorite artisans' });
    }
};