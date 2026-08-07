const Exhibition = require('../models/Exhibition');
const User = require('../models/User');
const ExhibitionCraftsman = require('../models/ExhibitionCraftsman');
const ExhibitionDayAttendance = require('../models/ExhibitionDayAttendance');
// ── POST /api/exhibitions ──
exports.createExhibition = async (req, res) => {
  try {
    const {
      ownerId,
      name,
      nameEn,
      description,
      descriptionEn,
      location,
      locationEn,
      eventType,
      eventTheme,
      targetAudience,
      priceRange,
      isPublic,
      country,
      city,
      street,
      building,
      extraDetails,
      latitude,
      longitude,
      manualLocation,
      startDate,
      endDate,
      selectedDates,
      crafts,
      boothRows,
      boothColumns,
      boothPrice,
      venueType,
      hasPermit,
      hasBusinessLicense,
      permitNumber,
      issuerName,
      issuerPhone,
      issueDate,
      expiryDate,
      capacity,
      categoryCapacities,
      status,
      boothLayout,
      gradient,
      imageUrl,
    } = req.body;

    const exhibition = await Exhibition.create({
      ownerId,
      name,
      nameEn,
      description,
      descriptionEn,
      location,
      locationEn,
      eventType,
      eventTheme,
      targetAudience,
      priceRange,
      isPublic,
      country,
      city,
      street,
      building,
      extraDetails,
      latitude,
      longitude,
      manualLocation,
      startDate,
      endDate,
      selectedDates,
      crafts,
      boothRows,
      boothColumns,
      boothPrice,
      venueType,
      hasPermit,
      hasBusinessLicense,
      permitNumber,
      issuerName,
      issuerPhone,
      issueDate,
      expiryDate,
      capacity,
      categoryCapacities: categoryCapacities || {},
      status: status || 'upcoming',
      boothLayout: boothLayout || [],
      gradient: gradient || ['#1976D2', '#009688'],
      imageUrl: imageUrl || null,
    });

    res.status(201).json({
      message: 'Exhibition created successfully',
      exhibition
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Server error creating exhibition'
    });
  }
};

// ── GET /api/exhibitions ──
exports.getAllExhibitions = async (req, res) => {
  try {
    const exhibitions = await Exhibition.findAll({
      include: [{
        model: User,
        as: 'Owner',
        attributes: ['id', 'name', 'email', 'city'],
      }],
      order: [
        ['startDate', 'ASC']
      ],
    });
    res.json(exhibitions);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Server error fetching exhibitions'
    });
  }
};

// ── GET /api/exhibitions/:exhibitionId ──
exports.getExhibitionById = async (req, res) => {
  try {
    const exhibition = await Exhibition.findByPk(req.params.exhibitionId, {
      include: [{
          model: User,
          as: 'Owner',
          attributes: ['id', 'name', 'email', 'city']
        },
        {
          model: ExhibitionCraftsman,
          as: 'ExhibitionCraftsmen',
          include: [{
            model: User,
            as: 'Craftsman',
            attributes: ['id', 'name', 'city']
          }],
        },
      ],
    });
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });
    res.json(exhibition);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to fetch exhibition details'
    });
  }
};

// ── GET /api/exhibitions/craftsman/:craftsmanId ──
exports.getCraftsmanRegistrations = async (req, res) => {
  try {
    const {
      craftsmanId
    } = req.params;
    const registrations = await ExhibitionCraftsman.findAll({
      where: {
        craftsmanId
      },
      include: [{
        model: Exhibition,
        as: 'Exhibition',
        include: [{
          model: User,
          as: 'Owner',
          attributes: ['id', 'name', 'email'],
        }],
      }],
      order: [
        ['createdAt', 'DESC']
      ],
    });
    res.json(registrations);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to fetch craftsman registrations'
    });
  }
};

// ── GET /api/exhibitions/owner/:ownerId ──
exports.getOwnerExhibitions = async (req, res) => {
  try {
    const {
      ownerId
    } = req.params;
    const exhibitions = await Exhibition.findAll({
      where: {
        ownerId
      },
      include: [{
          model: User,
          as: 'Owner',
          attributes: ['id', 'name', 'email']
        },
        {
          model: ExhibitionCraftsman,
          as: 'ExhibitionCraftsmen',
          include: [{
            model: User,
            as: 'Craftsman',
            attributes: ['id', 'name', 'city']
          }],
        },
      ],
      order: [
        ['startDate', 'ASC']
      ],
    });
    res.json(exhibitions);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to fetch owner exhibitions'
    });
  }
};

// ── POST /api/exhibitions/:exhibitionId/register ──
exports.registerForExhibition = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const {
      craftsmanId,
      craftCategory,
      boothId,
      boothPrice,
      hasPaid,
      paymentReference
    } = req.body;

    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    const existing = await ExhibitionCraftsman.findOne({
      where: {
        exhibitionId,
        craftsmanId
      }
    });
    if (existing) return res.status(400).json({
      error: 'Already registered'
    });

    let status = 'confirmed';
    let standbyRank = null;
    const confirmedCount = await ExhibitionCraftsman.count({
      where: {
        exhibitionId,
        status: 'confirmed'
      }
    });

    if (confirmedCount >= exhibition.capacity) {
      status = 'standby';
    } else if (craftCategory && exhibition.categoryCapacities && exhibition.categoryCapacities[craftCategory] !== undefined) {
      const maxCap = exhibition.categoryCapacities[craftCategory];
      const catCount = await ExhibitionCraftsman.count({
        where: {
          exhibitionId,
          status: 'confirmed',
          craftCategory
        }
      });
      if (catCount >= maxCap) status = 'standby';
    }

    if (status === 'standby') {
      const standbyCount = await ExhibitionCraftsman.count({
        where: {
          exhibitionId,
          status: 'standby'
        }
      });
      standbyRank = standbyCount + 1;
      if (confirmedCount >= exhibition.capacity && !exhibition.isFull) {
        await exhibition.update({
          isFull: true
        });
      }
    }

    const registration = await ExhibitionCraftsman.create({
      exhibitionId,
      craftsmanId,
      craftCategory,
      boothId: status === 'confirmed' ? boothId : null,
      boothPrice: boothPrice || null,
      hasPaid: hasPaid || false,
      paymentReference: paymentReference || null,
      status,
      standbyRank,
    });

    res.status(201).json({
      message: status === 'confirmed' ? 'Registered successfully' : `Standby #${standbyRank}`,
      registration,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Server error during registration'
    });
  }
};

// ── PATCH /api/exhibitions/:exhibitionId/registrations/:registrationId/status ──
exports.updateRegistrationStatus = async (req, res) => {
  try {
    const {
      exhibitionId,
      registrationId
    } = req.params;
    const {
      status,
      boothId
    } = req.body;

    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
      return res.status(403).json({
        error: 'Forbidden'
      });
    }

    const registration = await ExhibitionCraftsman.findOne({
      where: {
        id: registrationId,
        exhibitionId
      }
    });
    if (!registration) return res.status(404).json({
      error: 'Registration not found'
    });

    registration.status = status;
    if (status === 'confirmed' && boothId) registration.boothId = boothId;
    await registration.save();

    res.json({
      message: `Status updated to ${status}`,
      registration
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to update status'
    });
  }
};

// ─────────────────────────────────────────────────────────────────────────────
// POST /api/exhibitions/:exhibitionId/registrations/:registrationId/absence
// Craftsman reports they cannot attend
// → Sets their status to 'cancelled' + marks reportedAbsence = true
// → Automatically finds the next standby craftsman (lowest standbyRank)
//   and promotes them to 'confirmed', assigning the freed booth
// ─────────────────────────────────────────────────────────────────────────────
exports.reportAbsence = async (req, res) => {
  try {
    const {
      exhibitionId,
      registrationId
    } = req.params;
    const {
      reason,
      apologyText
    } = req.body;

    const registration = await ExhibitionCraftsman.findOne({
      where: {
        id: registrationId,
        exhibitionId
      },
    });
    if (!registration) return res.status(404).json({
      error: 'Registration not found'
    });

    if (registration.status !== 'confirmed') {
      return res.status(400).json({
        error: 'Only confirmed registrations can report absence'
      });
    }

    const freedBoothId = registration.boothId;

    // Cancel the current registration
    await registration.update({
      status: 'cancelled',
      reportedAbsence: true,
      absenceReason: reason || 'unspecified',
      absenceApology: apologyText || null,
      boothId: null,
    });

    // ── Auto-promote the next standby craftsman ──────────────────
    let promoted = null;
    const nextStandby = await ExhibitionCraftsman.findOne({
      where: {
        exhibitionId,
        status: 'standby',
        ...(registration.craftCategory ? {
          craftCategory: registration.craftCategory
        } : {}),
      },
      order: [
        ['standbyRank', 'ASC']
      ],
    });

    if (nextStandby) {
      await nextStandby.update({
        status: 'confirmed',
        boothId: freedBoothId,
        standbyRank: null,
      });

      // Update isFull on the exhibition since we now have a slot taken again
      const confirmedCount = await ExhibitionCraftsman.count({
        where: {
          exhibitionId,
          status: 'confirmed'
        },
      });
      const exhibition = await Exhibition.findByPk(exhibitionId);
      if (exhibition) {
        await exhibition.update({
          isFull: confirmedCount >= exhibition.capacity
        });
      }

      promoted = {
        craftsmanId: nextStandby.craftsmanId,
        boothId: freedBoothId,
        message: 'Standby craftsman automatically promoted to confirmed',
      };
    } else {
      // No standby — free up the exhibition slot
      const exhibition = await Exhibition.findByPk(exhibitionId);
      if (exhibition && exhibition.isFull) {
        await exhibition.update({
          isFull: false
        });
      }
    }

    res.json({
      message: 'Absence reported successfully',
      cancelledRegistration: registration,
      promoted,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to report absence'
    });
  }
};

// ── PUT /api/exhibitions/:exhibitionId ──
exports.updateExhibition = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
      return res.status(403).json({
        error: 'Forbidden'
      });
    }

    const fields = [
      'name', 'nameEn', 'description', 'descriptionEn', 'location', 'locationEn',
      'eventType', 'eventTheme', 'targetAudience', 'priceRange', 'isPublic',
      'country', 'city', 'street', 'building', 'extraDetails',
      'latitude', 'longitude', 'manualLocation',
      'startDate', 'endDate', 'selectedDates',
      'crafts',
      'boothRows', 'boothColumns', 'boothPrice',
      'venueType', 'hasPermit', 'hasBusinessLicense',
      'permitNumber', 'issuerName', 'issuerPhone', 'issueDate', 'expiryDate',
      'capacity', 'categoryCapacities', 'status', 'boothLayout', 'gradient', 'imageUrl',
    ];
    const updateData = {};
    for (const key of fields) {
      if (req.body[key] !== undefined) updateData[key] = req.body[key];
    }
    await exhibition.update(updateData);

    res.json({
      message: 'Exhibition updated',
      exhibition
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to update exhibition'
    });
  }
};

// ── DELETE /api/exhibitions/:exhibitionId ──
exports.deleteExhibition = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
      return res.status(403).json({
        error: 'Forbidden'
      });
    }

    await ExhibitionCraftsman.destroy({
      where: {
        exhibitionId
      }
    });
    await exhibition.destroy();

    res.json({
      message: 'Exhibition deleted'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to delete exhibition'
    });
  }
};

// ── PUT /api/exhibitions/:exhibitionId/capacity ──
exports.updateCapacity = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const {
      capacity,
      categoryCapacities
    } = req.body;
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
      return res.status(403).json({
        error: 'Forbidden'
      });
    }

    const updatedCapacity = capacity !== undefined ? capacity : exhibition.capacity;
    const updatedCategoryCapacities = categoryCapacities !== undefined ? categoryCapacities : exhibition.categoryCapacities;
    const confirmedCount = await ExhibitionCraftsman.count({
      where: {
        exhibitionId,
        status: 'confirmed'
      }
    });
    const isFull = confirmedCount >= updatedCapacity;

    await exhibition.update({
      capacity: updatedCapacity,
      categoryCapacities: updatedCategoryCapacities,
      isFull,
    });

    res.json({
      message: 'Capacity updated',
      exhibition
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to update capacity'
    });
  }
};

// ── PUT /api/exhibitions/:exhibitionId/booth-layout ──
exports.updateBoothLayout = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const {
      boothLayout
    } = req.body;
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
      return res.status(403).json({
        error: 'Forbidden'
      });
    }

    await exhibition.update({
      boothLayout: boothLayout || []
    });
    res.json({
      message: 'Booth layout updated',
      boothLayout: exhibition.boothLayout
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to update booth layout'
    });
  }
};

// ── GET /api/exhibitions/:exhibitionId/attendance ──
// Get attendance for all dates of an exhibition
exports.getAttendance = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const attendance = await ExhibitionDayAttendance.findAll({
      where: {
        exhibitionId
      },
      include: [{
        model: User,
        as: 'craftsman',
        attributes: ['id', 'name'],
      }, ],
      order: [
        ['date', 'ASC']
      ],
    });
    res.json(attendance);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to fetch attendance'
    });
  }
};

// ── POST /api/exhibitions/:exhibitionId/attendance ──
// Update attendance for a specific craftsman on a specific date
// Body: { craftsmanId, date, isPresent, absenceReason? }
exports.updateAttendance = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const {
      craftsmanId,
      date,
      isPresent,
      absenceReason
    } = req.body;

    // Verify the exhibition exists
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (!exhibition) return res.status(404).json({
      error: 'Exhibition not found'
    });

    // Check that the craftsman is actually registered for this exhibition
    const registration = await ExhibitionCraftsman.findOne({
      where: {
        exhibitionId,
        craftsmanId
      },
    });
    if (!registration) {
      return res.status(404).json({
        error: 'Craftsman not registered for this exhibition'
      });
    }

    // Find or create the attendance record
    const [record, created] = await ExhibitionDayAttendance.findOrCreate({
      where: {
        exhibitionId,
        craftsmanId,
        date
      },
      defaults: {
        exhibitionId,
        craftsmanId,
        date,
        isPresent: isPresent !== undefined ? isPresent : true,
        absenceReason: absenceReason || null,
      },
    });

    if (!created) {
      // Update existing
      await record.update({
        isPresent: isPresent !== undefined ? isPresent : record.isPresent,
        absenceReason: absenceReason || record.absenceReason,
      });
    }

    res.json({
      message: 'Attendance updated',
      record
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to update attendance'
    });
  }
};

// ── POST /api/exhibitions/:exhibitionId/attendance/promote ──
// Promote a standby craftsman to confirmed for a specific day, assigning a booth
// Body: { standbyCraftsmanId, boothId, date }
exports.promoteStandby = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;
    const {
      standbyCraftsmanId,
      boothId,
      date
    } = req.body;

    // 1. Find the standby registration
    const standbyReg = await ExhibitionCraftsman.findOne({
      where: {
        exhibitionId,
        craftsmanId: standbyCraftsmanId,
        status: 'standby',
      },
    });
    if (!standbyReg) {
      return res.status(404).json({
        error: 'Standby craftsman not found'
      });
    }

    // 2. Promote in the main registration
    await standbyReg.update({
      status: 'confirmed',
      boothId: boothId || standbyReg.boothId,
      standbyRank: null,
    });

    // 3. (Optional) Update attendance record for this day to present
    await ExhibitionDayAttendance.upsert({
      exhibitionId,
      craftsmanId: standbyCraftsmanId,
      date,
      isPresent: true,
    });

    // 4. Update exhibition's isFull status (recalculate)
    const confirmedCount = await ExhibitionCraftsman.count({
      where: {
        exhibitionId,
        status: 'confirmed'
      },
    });
    const exhibition = await Exhibition.findByPk(exhibitionId);
    if (exhibition) {
      await exhibition.update({
        isFull: confirmedCount >= exhibition.capacity
      });
    }

    res.json({
      message: 'Standby promoted successfully',
      registration: standbyReg,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: 'Failed to promote standby'
    });
  }
};
// const Exhibition = require('../models/Exhibition');
// const User = require('../models/User');
// const ExhibitionCraftsman = require('../models/ExhibitionCraftsman');

// // ─────────────────────────────────────────────────────────────────────────────
// // POST /api/exhibitions
// // Create a new exhibition (exhibition owners only)
// // ─────────────────────────────────────────────────────────────────────────────
// exports.createExhibition = async (req, res) => {
//   try {
//     const {
//       ownerId,
//       name,
//       nameEn,
//       description,
//       descriptionEn,
//       location,
//       locationEn,
//       eventType,
//       eventTheme,
//       targetAudience,
//       priceRange,
//       isPublic,
//       country,
//       countryEn,
//       city,
//       cityEn,
//       street,
//       streetEn,
//       building,
//       buildingEn,
//       extraDetails,
//       extraDetailsEn,
//       latitude,
//       longitude,
//       manualLocation,
//       startDate,
//       endDate,
//       selectedDates,
//       crafts,
//       boothRows,
//       boothColumns,
//       boothPrice,
//       venueType,
//       hasPermit,
//       hasBusinessLicense,
//       permitNumber,
//       issuerName,
//       issuerPhone,
//       issueDate,
//       expiryDate,
//       capacity,
//       categoryCapacities,
//       status,
//       boothLayout,
//       gradient,
//       imageUrl,
//     } = req.body;

//     const exhibition = await Exhibition.create({
//       ownerId,
//       name,
//       nameEn,
//       description,
//       descriptionEn,
//       location,
//       locationEn,
//       eventType,
//       eventTheme,
//       targetAudience,
//       priceRange,
//       isPublic,
//       country,
//       city,
//       street,
//       building,
//       extraDetails,
//       latitude,
//       longitude,
//       manualLocation,
//       startDate,
//       endDate,
//       selectedDates,
//       crafts,
//       boothRows,
//       boothColumns,
//       boothPrice,
//       venueType,
//       hasPermit,
//       hasBusinessLicense,
//       permitNumber,
//       issuerName,
//       issuerPhone,
//       issueDate,
//       expiryDate,
//       capacity,
//       categoryCapacities: categoryCapacities || {},
//       status: status || 'upcoming',
//       boothLayout: boothLayout || [],
//       gradient: gradient || ['#1976D2', '#009688'],
//       imageUrl: imageUrl || null,
//     });

//     res.status(201).json({
//       message: 'Exhibition created successfully',
//       exhibition
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Server error creating exhibition'
//     });
//   }
// };
// // ─────────────────────────────────────────────────────────────────────────────
// // GET /api/exhibitions
// // List all exhibitions (public, no auth needed)
// // ─────────────────────────────────────────────────────────────────────────────
// exports.getAllExhibitions = async (req, res) => {
//   try {
//     const exhibitions = await Exhibition.findAll({
//       include: [{
//         model: User,
//         as: 'Owner',
//         attributes: ['id', 'name', 'email', 'city'],
//       }],
//       order: [
//         ['startDate', 'ASC']
//       ],
//     });
//     res.json(exhibitions);
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Server error fetching exhibitions'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // GET /api/exhibitions/:exhibitionId
// // Get single exhibition details including all registered craftsmen
// // ─────────────────────────────────────────────────────────────────────────────
// exports.getExhibitionById = async (req, res) => {
//   try {
//     const exhibition = await Exhibition.findByPk(req.params.exhibitionId, {
//       include: [{
//           model: User,
//           as: 'Owner',
//           attributes: ['id', 'name', 'email', 'city']
//         },
//         {
//           model: ExhibitionCraftsman,
//           as: 'ExhibitionCraftsmen',
//           include: [{
//             model: User,
//             as: 'Craftsman',
//             attributes: ['id', 'name', 'city']
//           }],
//         },
//       ],
//     });

//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });
//     res.json(exhibition);
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to fetch exhibition details'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // GET /api/exhibitions/craftsman/:craftsmanId
// // Get all exhibition registrations for a specific craftsman
// // Returns registration details + the joined Exhibition info
// // Used by the craftsman's "My Exhibitions" screen
// // ─────────────────────────────────────────────────────────────────────────────
// exports.getCraftsmanRegistrations = async (req, res) => {
//   try {
//     const {
//       craftsmanId
//     } = req.params;

//     const registrations = await ExhibitionCraftsman.findAll({
//       where: {
//         craftsmanId
//       },
//       include: [{
//         model: Exhibition,
//         as: 'Exhibition',
//         include: [{
//           model: User,
//           as: 'Owner',
//           attributes: ['id', 'name', 'email'],
//         }],
//       }],
//       order: [
//         ['createdAt', 'DESC']
//       ],
//     });

//     res.json(registrations);
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to fetch craftsman registrations'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // GET /api/exhibitions/owner/:ownerId
// // Get all exhibitions created by a specific owner
// // Used by the exhibition owner's dashboard
// // ─────────────────────────────────────────────────────────────────────────────
// exports.getOwnerExhibitions = async (req, res) => {
//   try {
//     const {
//       ownerId
//     } = req.params;

//     const exhibitions = await Exhibition.findAll({
//       where: {
//         ownerId
//       },
//       include: [{
//           model: User,
//           as: 'Owner',
//           attributes: ['id', 'name', 'email']
//         },
//         {
//           model: ExhibitionCraftsman,
//           as: 'ExhibitionCraftsmen',
//           include: [{
//             model: User,
//             as: 'Craftsman',
//             attributes: ['id', 'name', 'city']
//           }],
//         },
//       ],
//       order: [
//         ['startDate', 'ASC']
//       ],
//     });

//     res.json(exhibitions);
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to fetch owner exhibitions'
//     });
//   }
// };



// // ─────────────────────────────────────────────────────────────────────────────
// // POST /api/exhibitions/:exhibitionId/register
// // Register a craftsman to an exhibition
// // Saves booth selection + payment info
// // Automatically assigns standby if capacity is reached
// // ─────────────────────────────────────────────────────────────────────────────
// exports.registerForExhibition = async (req, res) => {
//   try {
//     const {
//       exhibitionId
//     } = req.params;
//     const {
//       craftsmanId,
//       craftCategory,
//       boothId,
//       boothPrice,
//       hasPaid,
//       paymentReference,
//     } = req.body;

//     const exhibition = await Exhibition.findByPk(exhibitionId);
//     if (!exhibition) {
//       return res.status(404).json({
//         error: 'Exhibition not found'
//       });
//     }

//     // Check if already registered
//     const existing = await ExhibitionCraftsman.findOne({
//       where: {
//         exhibitionId,
//         craftsmanId
//       },
//     });
//     if (existing) {
//       return res.status(400).json({
//         error: 'Already registered for this exhibition'
//       });
//     }

//     // ── Determine status: standby or confirmed ──────────────────
//     let status = 'confirmed';
//     let standbyRank = null;

//     const confirmedCount = await ExhibitionCraftsman.count({
//       where: {
//         exhibitionId,
//         status: 'confirmed'
//       },
//     });

//     if (confirmedCount >= exhibition.capacity) {
//       status = 'standby';
//     }

//     // Check per-category capacity if provided
//     if (
//       status === 'confirmed' &&
//       craftCategory &&
//       exhibition.categoryCapacities &&
//       exhibition.categoryCapacities[craftCategory] !== undefined
//     ) {
//       const maxCategoryCapacity = exhibition.categoryCapacities[craftCategory];
//       const categoryConfirmedCount = await ExhibitionCraftsman.count({
//         where: {
//           exhibitionId,
//           status: 'confirmed',
//           craftCategory
//         },
//       });
//       if (categoryConfirmedCount >= maxCategoryCapacity) {
//         status = 'standby';
//       }
//     }

//     if (status === 'standby') {
//       const standbyCount = await ExhibitionCraftsman.count({
//         where: {
//           exhibitionId,
//           status: 'standby'
//         },
//       });
//       standbyRank = standbyCount + 1;

//       // Mark exhibition as full if overall capacity hit
//       if (!exhibition.isFull && confirmedCount >= exhibition.capacity) {
//         await exhibition.update({
//           isFull: true
//         });
//       }
//     }

//     const registration = await ExhibitionCraftsman.create({
//       exhibitionId,
//       craftsmanId,
//       craftCategory,
//       boothId: status === 'confirmed' ? boothId : null, // Only assign booth if confirmed
//       boothPrice: boothPrice || null,
//       hasPaid: hasPaid || false,
//       paymentReference: paymentReference || null,
//       status,
//       standbyRank,
//     });

//     res.status(201).json({
//       message: status === 'confirmed' ?
//         'Registered successfully. Booth reserved.' : `Added to standby list at rank #${standbyRank}`,
//       registration,
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Server error during registration'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // PATCH /api/exhibitions/:exhibitionId/registrations/:registrationId/status
// // Exhibition owner accepts or rejects a craftsman registration
// // On 'confirmed': assigns the booth if not already assigned
// // ─────────────────────────────────────────────────────────────────────────────
// exports.updateRegistrationStatus = async (req, res) => {
//   try {
//     const {
//       exhibitionId,
//       registrationId
//     } = req.params;
//     const {
//       status,
//       boothId
//     } = req.body; // status: 'confirmed' or 'rejected'

//     const exhibition = await Exhibition.findByPk(exhibitionId);
//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });

//     // Only exhibition owner or admin can update
//     if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
//       return res.status(403).json({
//         error: 'Forbidden: not your exhibition'
//       });
//     }

//     const registration = await ExhibitionCraftsman.findOne({
//       where: {
//         id: registrationId,
//         exhibitionId
//       },
//     });
//     if (!registration) return res.status(404).json({
//       error: 'Registration not found'
//     });

//     registration.status = status;
//     if (status === 'confirmed' && boothId) {
//       registration.boothId = boothId;
//     }
//     await registration.save();

//     res.json({
//       message: `Registration status updated to ${status}`,
//       registration,
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to update registration status'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // POST /api/exhibitions/:exhibitionId/registrations/:registrationId/absence
// // Craftsman reports they cannot attend
// // → Sets their status to 'cancelled' + marks reportedAbsence = true
// // → Automatically finds the next standby craftsman (lowest standbyRank)
// //   and promotes them to 'confirmed', assigning the freed booth
// // ─────────────────────────────────────────────────────────────────────────────
// exports.reportAbsence = async (req, res) => {
//   try {
//     const {
//       exhibitionId,
//       registrationId
//     } = req.params;
//     const {
//       reason,
//       apologyText
//     } = req.body;

//     const registration = await ExhibitionCraftsman.findOne({
//       where: {
//         id: registrationId,
//         exhibitionId
//       },
//     });
//     if (!registration) return res.status(404).json({
//       error: 'Registration not found'
//     });

//     if (registration.status !== 'confirmed') {
//       return res.status(400).json({
//         error: 'Only confirmed registrations can report absence'
//       });
//     }

//     const freedBoothId = registration.boothId;

//     // Cancel the current registration
//     await registration.update({
//       status: 'cancelled',
//       reportedAbsence: true,
//       absenceReason: reason || 'unspecified',
//       absenceApology: apologyText || null,
//       boothId: null,
//     });

//     // ── Auto-promote the next standby craftsman ──────────────────
//     let promoted = null;
//     const nextStandby = await ExhibitionCraftsman.findOne({
//       where: {
//         exhibitionId,
//         status: 'standby',
//         ...(registration.craftCategory ? {
//           craftCategory: registration.craftCategory
//         } : {}),
//       },
//       order: [
//         ['standbyRank', 'ASC']
//       ],
//     });

//     if (nextStandby) {
//       await nextStandby.update({
//         status: 'confirmed',
//         boothId: freedBoothId,
//         standbyRank: null,
//       });

//       // Update isFull on the exhibition since we now have a slot taken again
//       const confirmedCount = await ExhibitionCraftsman.count({
//         where: {
//           exhibitionId,
//           status: 'confirmed'
//         },
//       });
//       const exhibition = await Exhibition.findByPk(exhibitionId);
//       if (exhibition) {
//         await exhibition.update({
//           isFull: confirmedCount >= exhibition.capacity
//         });
//       }

//       promoted = {
//         craftsmanId: nextStandby.craftsmanId,
//         boothId: freedBoothId,
//         message: 'Standby craftsman automatically promoted to confirmed',
//       };
//     } else {
//       // No standby — free up the exhibition slot
//       const exhibition = await Exhibition.findByPk(exhibitionId);
//       if (exhibition && exhibition.isFull) {
//         await exhibition.update({
//           isFull: false
//         });
//       }
//     }

//     res.json({
//       message: 'Absence reported successfully',
//       cancelledRegistration: registration,
//       promoted,
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to report absence'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // PUT /api/exhibitions/:exhibitionId
// // Update exhibition details (owner or admin)
// // ─────────────────────────────────────────────────────────────────────────────
// exports.updateExhibition = async (req, res) => {
//   try {
//     const {
//       exhibitionId
//     } = req.params;
//     const exhibition = await Exhibition.findByPk(exhibitionId);
//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });

//     if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
//       return res.status(403).json({
//         error: 'Forbidden: not your exhibition'
//       });
//     }

//     const fields = [
//       'name', 'nameEn', 'description', 'descriptionEn', 'location', 'locationEn',
//       'eventType', 'eventTheme', 'targetAudience', 'priceRange', 'isPublic',
//       'country', 'city', 'street', 'building', 'extraDetails',
//       'latitude', 'longitude', 'manualLocation',
//       'startDate', 'endDate', 'selectedDates',
//       'crafts',
//       'boothRows', 'boothColumns', 'boothPrice',
//       'venueType', 'hasPermit', 'hasBusinessLicense',
//       'permitNumber', 'issuerName', 'issuerPhone', 'issueDate', 'expiryDate',
//       'capacity', 'categoryCapacities', 'status', 'boothLayout', 'gradient', 'imageUrl',
//     ];

//     const updateData = {};
//     for (const key of fields) {
//       if (req.body[key] !== undefined) {
//         updateData[key] = req.body[key];
//       }
//     }

//     await exhibition.update(updateData);

//     res.json({
//       message: 'Exhibition updated successfully',
//       exhibition
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to update exhibition'
//     });
//   }
// };
// // ─────────────────────────────────────────────────────────────────────────────
// // DELETE /api/exhibitions/:exhibitionId
// // Delete exhibition (owner or admin)
// // ─────────────────────────────────────────────────────────────────────────────
// exports.deleteExhibition = async (req, res) => {
//   try {
//     const {
//       exhibitionId
//     } = req.params;
//     const exhibition = await Exhibition.findByPk(exhibitionId);

//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });

//     if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
//       return res.status(403).json({
//         error: 'Forbidden: not your exhibition'
//       });
//     }

//     await ExhibitionCraftsman.destroy({
//       where: {
//         exhibitionId
//       }
//     });
//     await exhibition.destroy();

//     res.json({
//       message: 'Exhibition deleted successfully'
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to delete exhibition'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // PUT /api/exhibitions/:exhibitionId/capacity
// // Update overall or category capacities for an exhibition
// // ─────────────────────────────────────────────────────────────────────────────
// exports.updateCapacity = async (req, res) => {
//   try {
//     const {
//       exhibitionId
//     } = req.params;
//     const {
//       capacity,
//       categoryCapacities
//     } = req.body;

//     const exhibition = await Exhibition.findByPk(exhibitionId);
//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });

//     if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
//       return res.status(403).json({
//         error: 'Forbidden: not your exhibition'
//       });
//     }

//     const updatedCapacity = capacity !== undefined ? capacity : exhibition.capacity;
//     const updatedCategoryCapacities = categoryCapacities !== undefined ? categoryCapacities : exhibition.categoryCapacities;

//     const confirmedCount = await ExhibitionCraftsman.count({
//       where: {
//         exhibitionId,
//         status: 'confirmed'
//       },
//     });

//     const isFull = confirmedCount >= updatedCapacity;

//     await exhibition.update({
//       capacity: updatedCapacity,
//       categoryCapacities: updatedCategoryCapacities,
//       isFull,
//     });

//     res.json({
//       message: 'Exhibition capacities updated',
//       exhibition
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to update capacity'
//     });
//   }
// };

// // ─────────────────────────────────────────────────────────────────────────────
// // PUT /api/exhibitions/:exhibitionId/booth-layout
// // Update booth layout configuration
// // ─────────────────────────────────────────────────────────────────────────────
// exports.updateBoothLayout = async (req, res) => {
//   try {
//     const {
//       exhibitionId
//     } = req.params;
//     const {
//       boothLayout
//     } = req.body;

//     const exhibition = await Exhibition.findByPk(exhibitionId);
//     if (!exhibition) return res.status(404).json({
//       error: 'Exhibition not found'
//     });

//     if (req.user.role !== 'admin' && exhibition.ownerId !== req.user.id) {
//       return res.status(403).json({
//         error: 'Forbidden: not your exhibition'
//       });
//     }

//     await exhibition.update({
//       boothLayout: boothLayout || []
//     });

//     res.json({
//       message: 'Booth layout updated',
//       boothLayout: exhibition.boothLayout
//     });
//   } catch (error) {
//     console.error(error);
//     res.status(500).json({
//       error: 'Failed to update booth layout'
//     });
//   }
// };