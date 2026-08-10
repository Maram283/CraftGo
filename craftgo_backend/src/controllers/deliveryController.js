const DeliveryProfile = require('../models/DeliveryProfile');
const DeliveryVehicle = require('../models/DeliveryVehicle');
const DeliveryOrder = require('../models/DeliveryOrder');
const Notification = require('../models/Notification');
const User = require('../models/User');
const Product = require('../models/Product');

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/dashboard/:driverId
// Fetch driver statistics, availability status, vehicle info, and active order
// ─────────────────────────────────────────────────────────────────────────────
exports.getDashboard = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;

    // Find or create profile
    let profile = await DeliveryProfile.findOne({
      where: {
        driverId
      }
    });
    if (!profile) {
      profile = await DeliveryProfile.create({
        driverId
      });
    }

    // Find vehicle
    let vehicle = await DeliveryVehicle.findOne({
      where: {
        driverId
      }
    });
    if (!vehicle) {
      vehicle = await DeliveryVehicle.create({
        driverId
      });
    }

    // Counts & Stats
    const totalCompleted = await DeliveryOrder.count({
      where: {
        driverId,
        status: 'completed'
      },
    });

    const activeOrder = await DeliveryOrder.findOne({
      where: {
        driverId,
        status: 'active'
      },
      order: [
        ['updatedAt', 'DESC']
      ],
    });

    res.json({
      isOnline: profile.isOnline,
      isSuspended: profile.isSuspended || false,
      rating: profile.rating,
      stats: {
        totalCompleted: totalCompleted || profile.totalDeliveries,
        todayTasks: profile.todayDeliveries,
        todayEarnings: parseFloat(profile.todayEarnings),
        totalEarnings: parseFloat(profile.totalEarnings),
      },
      vehicle: {
        make: vehicle.make,
        model: vehicle.model,
        year: vehicle.year,
        color: vehicle.color,
        colorEn: vehicle.colorEn,
        licensePlate: vehicle.licensePlate,
        type: vehicle.type,
        typeEn: vehicle.typeEn,
        capacity: vehicle.capacity,
        capacityEn: vehicle.capacityEn,
        photoUrl: vehicle.photoUrl,
      },
      hasActiveOrder: !!activeOrder,
      activeOrder,
    });
  } catch (error) {
    console.error('getDashboard error:', error);
    res.status(500).json({
      error: 'Failed to fetch delivery dashboard data'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// PATCH /api/delivery/status/:driverId
// Toggle driver online/offline availability state
// ─────────────────────────────────────────────────────────────────────────────
exports.toggleAvailability = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;
    const {
      isOnline
    } = req.body;

    let profile = await DeliveryProfile.findOne({
      where: {
        driverId
      }
    });
    if (!profile) {
      profile = await DeliveryProfile.create({
        driverId,
        isOnline: !!isOnline
      });
    } else {
      await profile.update({
        isOnline: isOnline !== undefined ? isOnline : !profile.isOnline
      });
    }

    res.json({
      message: `Driver status set to ${profile.isOnline ? 'Online' : 'Offline'}`,
      isOnline: profile.isOnline,
    });
  } catch (error) {
    console.error('toggleAvailability error:', error);
    res.status(500).json({
      error: 'Failed to toggle status'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/orders/available
// Get list of orders available for pickup by drivers
// ─────────────────────────────────────────────────────────────────────────────
exports.getAvailableOrders = async (req, res) => {
  try {
    const orders = await DeliveryOrder.findAll({
      where: {
        status: 'available'
      },
      order: [
        ['postedAt', 'DESC']
      ],
    });
    res.json(orders);
  } catch (error) {
    console.error('getAvailableOrders error:', error);
    res.status(500).json({
      error: 'Failed to fetch available delivery orders'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/orders/driver/:driverId
// Get delivery orders for a specific driver filtered optional by status
// ─────────────────────────────────────────────────────────────────────────────
exports.getDriverOrders = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;
    const {
      status
    } = req.query;

    const whereClause = {
      driverId
    };
    if (status) {
      whereClause.status = status;
    }

    const orders = await DeliveryOrder.findAll({
      where: whereClause,
      order: [
        ['createdAt', 'DESC']
      ],
    });

    res.json(orders);
  } catch (error) {
    console.error('getDriverOrders error:', error);
    res.status(500).json({
      error: 'Failed to fetch driver delivery orders'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/orders/:id
// Get details of a single delivery order
// ─────────────────────────────────────────────────────────────────────────────
exports.getOrderById = async (req, res) => {
  try {
    const {
      id
    } = req.params;

    const order = await DeliveryOrder.findByPk(id, {
      include: [{
          model: User,
          as: 'customer',
          attributes: ['id', 'name', 'phone', 'city', 'email'],
        },
        {
          model: User,
          as: 'craftsman',
          attributes: ['id', 'name', 'phone', 'city', 'email'],
        },
        {
          model: Product,
          as: 'product',
          attributes: ['id', 'titleAr', 'titleEn', 'imageUrl', 'price'],
        },
      ],
    });

    if (!order) {
      return res.status(404).json({
        message: 'Delivery order not found'
      });
    }

    res.status(200).json(order);
  } catch (error) {
    console.error('Error fetching order details:', error);
    res.status(500).json({
      message: 'Failed to fetch order details',
      error: error.message
    });
  }
};




// ─────────────────────────────────────────────────────────────────────────────
// POST /api/delivery/orders/:id/accept
// Accept an available delivery order
// ─────────────────────────────────────────────────────────────────────────────
exports.acceptOrder = async (req, res) => {
  try {
    const {
      id
    } = req.params;
    const {
      driverId
    } = req.body;

    const order = await DeliveryOrder.findByPk(id);
    if (!order) {
      return res.status(404).json({
        error: 'Delivery order not found'
      });
    }

    if (order.status !== 'available') {
      return res.status(400).json({
        error: 'Order is no longer available'
      });
    }

    await order.update({
      driverId,
      status: 'active',
    });

    res.json({
      message: 'Order accepted successfully',
      order
    });
  } catch (error) {
    console.error('acceptOrder error:', error);
    res.status(500).json({
      error: 'Failed to accept order'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// PATCH /api/delivery/orders/:id/status
// Update delivery order status (active, completed, cancelled)
// ─────────────────────────────────────────────────────────────────────────────
// PATCH /api/delivery/orders/:id/status
exports.updateOrderStatus = async (req, res) => {
  try {
    const {
      id
    } = req.params;
    const {
      status,
      issueType,
      issueNotes,
      issuePhotoUrl,
      cancelReason,
      cancelledBy
    } = req.body;

    const order = await DeliveryOrder.findByPk(id);
    if (!order) {
      return res.status(404).json({
        error: 'Delivery order not found'
      });
    }

    const updates = {
      status
    };

    if (status === 'delivered') {
      updates.deliveredAt = new Date();
    } else if (status === 'undelivered' || status === 'returned') {
      if (issueType) updates.issueType = issueType;
      if (issueNotes) updates.issueNotes = issueNotes;
      if (issuePhotoUrl) updates.issuePhotoUrl = issuePhotoUrl;
    } else if (status === 'cancelled') {
      // Map cancelReason or fallback to issueNotes/issueType
      updates.cancelReason = cancelReason || issueNotes || issueType || 'Cancelled by driver';
      updates.cancelledBy = cancelledBy || 'driver';
      if (issueType) updates.issueType = issueType;
      if (issueNotes) updates.issueNotes = issueNotes;
    }

    await order.update(updates);

    res.json({
      message: `Order status updated to ${status}`,
      order,
    });
  } catch (error) {
    console.error('updateOrderStatus error:', error);
    res.status(500).json({
      error: 'Failed to update order status'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/earnings/:driverId
// Get delivery earnings summary, weekly history, breakdown, and payouts
// ─────────────────────────────────────────────────────────────────────────────
exports.getEarnings = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;

    let profile = await DeliveryProfile.findOne({
      where: {
        driverId
      }
    });
    if (!profile) {
      profile = await DeliveryProfile.create({
        driverId
      });
    }

    const weeklyEarnings = [{
        day: 'Mon',
        amount: 45
      },
      {
        day: 'Tue',
        amount: 62
      },
      {
        day: 'Wed',
        amount: 38
      },
      {
        day: 'Thu',
        amount: 75
      },
      {
        day: 'Fri',
        amount: 55
      },
      {
        day: 'Sat',
        amount: 40
      },
      {
        day: 'Sun',
        amount: 30
      },
    ];

    const breakdown = [{
        label: 'الأساسي',
        labelEn: 'Base Pay',
        amount: parseFloat(profile.totalEarnings) * 0.8
      },
      {
        label: 'المكافآت',
        labelEn: 'Bonuses',
        amount: 45
      },
      {
        label: 'الخصومات',
        labelEn: 'Deductions',
        amount: -15
      },
    ];

    const payoutHistory = [{
        date: '2026-07-25',
        amount: 150,
        status: 'Completed'
      },
      {
        date: '2026-07-18',
        amount: 120,
        status: 'Completed'
      },
      {
        date: '2026-07-11',
        amount: 180,
        status: 'Pending'
      },
    ];

    res.json({
      balance: parseFloat(profile.totalEarnings),
      todayEarnings: parseFloat(profile.todayEarnings),
      weeklyEarnings,
      breakdown,
      payoutHistory,
    });
  } catch (error) {
    console.error('getEarnings error:', error);
    res.status(500).json({
      error: 'Failed to fetch earnings'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/vehicle/:driverId
// Get driver vehicle details
// ─────────────────────────────────────────────────────────────────────────────
exports.getVehicle = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;

    let vehicle = await DeliveryVehicle.findOne({
      where: {
        driverId
      }
    });
    if (!vehicle) {
      vehicle = await DeliveryVehicle.create({
        driverId
      });
    }

    res.json(vehicle);
  } catch (error) {
    console.error('getVehicle error:', error);
    res.status(500).json({
      error: 'Failed to fetch vehicle information'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// PUT /api/delivery/vehicle/:driverId
// Update driver vehicle details
// ─────────────────────────────────────────────────────────────────────────────
exports.updateVehicle = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;
    const {
      make,
      model,
      year,
      color,
      colorEn,
      licensePlate,
      type,
      typeEn,
      capacity,
      capacityEn,
      photoUrl,
    } = req.body;

    let vehicle = await DeliveryVehicle.findOne({
      where: {
        driverId
      }
    });
    if (!vehicle) {
      vehicle = await DeliveryVehicle.create({
        driverId,
        ...req.body
      });
    } else {
      await vehicle.update({
        ...(make !== undefined && {
          make
        }),
        ...(model !== undefined && {
          model
        }),
        ...(year !== undefined && {
          year
        }),
        ...(color !== undefined && {
          color
        }),
        ...(colorEn !== undefined && {
          colorEn
        }),
        ...(licensePlate !== undefined && {
          licensePlate
        }),
        ...(type !== undefined && {
          type
        }),
        ...(typeEn !== undefined && {
          typeEn
        }),
        ...(capacity !== undefined && {
          capacity
        }),
        ...(capacityEn !== undefined && {
          capacityEn
        }),
        ...(photoUrl !== undefined && {
          photoUrl
        }),
      });
    }

    res.json({
      message: 'Vehicle details updated successfully',
      vehicle
    });
  } catch (error) {
    console.error('updateVehicle error:', error);
    res.status(500).json({
      error: 'Failed to update vehicle details'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// GET /api/delivery/profile/:driverId
// Get delivery driver profile info
// ─────────────────────────────────────────────────────────────────────────────
exports.getProfile = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;

    const user = await User.findByPk(driverId, {
      attributes: ['id', 'name', 'email', 'city', 'profileImage'],
    });

    if (!user) {
      return res.status(404).json({
        error: 'Driver user not found'
      });
    }

    let profile = await DeliveryProfile.findOne({
      where: {
        driverId
      }
    });
    if (!profile) {
      profile = await DeliveryProfile.create({
        driverId
      });
    }

    res.json({
      user,
      profile,
    });
  } catch (error) {
    console.error('getProfile error:', error);
    res.status(500).json({
      error: 'Failed to fetch driver profile'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// PUT /api/delivery/profile/:driverId
// Update delivery driver profile info
// ─────────────────────────────────────────────────────────────────────────────
exports.updateProfile = async (req, res) => {
  try {
    const {
      driverId
    } = req.params;
    const {
      name,
      city,
      profileImage
    } = req.body;

    const user = await User.findByPk(driverId);
    if (!user) {
      return res.status(404).json({
        error: 'Driver user not found'
      });
    }

    await user.update({
      ...(name !== undefined && {
        name
      }),
      ...(city !== undefined && {
        city
      }),
      ...(profileImage !== undefined && {
        profileImage
      }),
    });

    res.json({
      message: 'Driver profile updated',
      user
    });
  } catch (error) {
    console.error('updateProfile error:', error);
    res.status(500).json({
      error: 'Failed to update driver profile'
    });
  }
};


// GET /api/delivery/notifications/:userId
exports.getUserNotifications = async (req, res) => {
  try {
    const {
      userId
    } = req.params;

    const notifications = await Notification.findAll({
      where: {
        userId
      },
      order: [
        ['createdAt', 'DESC']
      ],
    });

    res.json(notifications);
  } catch (error) {
    console.error('getUserNotifications error:', error);
    res.status(500).json({
      error: 'Failed to fetch notifications'
    });
  }
};

// PATCH /api/delivery/notifications/:id/read
exports.markAsRead = async (req, res) => {
  try {
    const {
      id
    } = req.params;

    const notification = await Notification.findByPk(id);
    if (!notification) {
      return res.status(404).json({
        error: 'Notification not found'
      });
    }

    await notification.update({
      isRead: true
    });

    res.json({
      message: 'Notification marked as read',
      notification
    });
  } catch (error) {
    console.error('markAsRead error:', error);
    res.status(500).json({
      error: 'Failed to update notification status'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// POST /api/delivery/sos
// Driver triggers emergency SOS alert
// ─────────────────────────────────────────────────────────────────────────────
const DeliveryIssue = require('../models/DeliveryIssue');

exports.triggerSOS = async (req, res) => {
  try {
    const { driverId, location, orderId, notes } = req.body;

    const issue = await DeliveryIssue.create({
      driverId: driverId || req.user?.id,
      orderId: orderId || null,
      issueType: 'sos',
      description: `Emergency SOS Alert! Location: ${location || 'Unknown Location'}`,
      status: 'new',
      reportedBy: 'driver',
      notes: notes || 'Driver pressed emergency SOS button',
    });

    res.status(201).json({
      message: 'SOS Alert triggered successfully',
      issue,
    });
  } catch (error) {
    console.error('triggerSOS error:', error);
    res.status(500).json({ error: 'Failed to trigger SOS alert' });
  }
};