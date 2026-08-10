const sequelize = require('./src/config/database');
const User = require('./src/models/User');
const Role = require('./src/models/Role');
const UserRole = require('./src/models/UserRole');
const ArtisanProfile = require('./src/models/ArtisanProfile');
const PortfolioItem = require('./src/models/PortfolioItem');
const Review = require('./src/models/Review');
const Product = require('./src/models/Product');
const Exhibition = require('./src/models/Exhibition');
const ExhibitionCraftsman = require('./src/models/ExhibitionCraftsman');
const Order = require('./src/models/Order');
const Chat = require('./src/models/Chat');
const Message = require('./src/models/Message');
const UserInteraction = require('./src/models/UserInteraction');
const DeliveryProfile = require('./src/models/DeliveryProfile');
const DeliveryVehicle = require('./src/models/DeliveryVehicle');
const DeliveryOrder = require('./src/models/DeliveryOrder');
const DeliveryIssue = require('./src/models/DeliveryIssue');
const ExhibitionDayAttendance = require('./src/models/ExhibitionDayAttendance');
const bcrypt = require('bcryptjs');

async function seedDatabase() {
  try {
    console.log('🔄 Syncing database tables...');
    await sequelize.sync({
      force: true
    });

    const hashedPassword = await bcrypt.hash('123456', 10);

    // ── 1. Create Roles ─────────────────────────────────────────────────────
    console.log('🔑 Creating roles...');
    const [customerRole, artisanRole, exhibitionOwnerRole, adminRole, deliveryRole] = await Promise.all([
      Role.create({
        name: 'customer'
      }),
      Role.create({
        name: 'artisan'
      }),
      Role.create({
        name: 'exhibition_owner'
      }),
      Role.create({
        name: 'admin'
      }),
      Role.create({
        name: 'delivery'
      }), // ✅ NEW: delivery role
    ]);

    // ── 2. Create Users ────────────────────────────────────────────────────
    console.log('👤 Seeding Users...');

    const admin = await User.create({
      name: 'Admin User',
      email: 'admin@craftgo.com',
      password: hashedPassword,
      city: 'Ramallah',
    });

    const craftsman1 = await User.create({
      name: 'Ahmad Al-Khateeb',
      email: 'craftsman@craftgo.com',
      password: hashedPassword,
      city: 'Nablus',
    });

    const craftsman2 = await User.create({
      name: 'Salma Haddad',
      email: 'salma@craftgo.com',
      password: hashedPassword,
      city: 'Hebron',
    });

    const craftsman3 = await User.create({
      name: 'Rami Qasim',
      email: 'rami@craftgo.com',
      password: hashedPassword,
      city: 'Ramallah',
    });

    const craftsman4 = await User.create({
      name: 'Fatima Barakat',
      email: 'fatima@craftgo.com',
      password: hashedPassword,
      city: 'Bethlehem',
    });

    const customer = await User.create({
      name: 'Tariq Al-Nabulsi',
      email: 'customer@craftgo.com',
      password: hashedPassword,
      city: 'Jerusalem',
    });

    // ── Delivery User (with proper delivery role) ────────────────────────
    const deliveryUser = await User.create({
      name: 'Sami Sweidan',
      email: 'delivery@craftgo.com',
      password: hashedPassword,
      city: 'Ramallah',
    });

    const exhibitionOwner = await User.create({
      name: 'Beit Jala Arts Center',
      email: 'exhibition@craftgo.com',
      password: hashedPassword,
      city: 'Bethlehem',
    });

    // ── 3. Assign Roles ────────────────────────────────────────────────────
    console.log('📝 Assigning roles...');

    // Admin: admin + customer
    await UserRole.bulkCreate([{
        userId: admin.id,
        roleId: adminRole.id
      },
      {
        userId: admin.id,
        roleId: customerRole.id
      },
    ]);

    // Craftsmen: artisan + customer + (some get exhibition_owner)
    for (const craftUser of [craftsman1, craftsman2, craftsman3, craftsman4]) {
      await UserRole.bulkCreate([{
          userId: craftUser.id,
          roleId: artisanRole.id
        },
        {
          userId: craftUser.id,
          roleId: customerRole.id
        },
      ]);
    }
    // Also give craftsman1 and craftsman2 the exhibition_owner role
    await UserRole.bulkCreate([{
        userId: craftsman1.id,
        roleId: exhibitionOwnerRole.id
      },
      {
        userId: craftsman2.id,
        roleId: exhibitionOwnerRole.id
      },
    ]);

    // Customer: only customer
    await UserRole.create({
      userId: customer.id,
      roleId: customerRole.id
    });

    // Delivery: delivery + customer
    await UserRole.bulkCreate([{
        userId: deliveryUser.id,
        roleId: deliveryRole.id
      },
      {
        userId: deliveryUser.id,
        roleId: customerRole.id
      },
    ]);

    // Exhibition owner (original): exhibition_owner + customer
    await UserRole.bulkCreate([{
        userId: exhibitionOwner.id,
        roleId: exhibitionOwnerRole.id
      },
      {
        userId: exhibitionOwner.id,
        roleId: customerRole.id
      },
    ]);

    // ── 4. Artisan Profiles ────────────────────────────────────────────────
    console.log('🎨 Creating artisan profiles...');

    await ArtisanProfile.create({
      userId: craftsman1.id,
      bio: 'خبير في صناعة الفخار والخزف اليدوي بتقنيات تقليدية وفنية عالية.',
      bioEn: 'Expert in traditional and artistic pottery and ceramics.',
      experienceYears: 12,
      primaryCategory: 'Pottery & Ceramics',
      additionalCategories: ['Sculpture', 'Tile Making'],
      isVerified: true,
      trustedHands: true,
      priceRange: '50-300',
      specializations: ['Hand-thrown pottery', 'Glaze techniques', 'Kiln firing'],
    });

    await ArtisanProfile.create({
      userId: craftsman2.id,
      bio: 'حرفي متخصص في الأعمال الخشبية الدقيقة، من الأثاث الكلاسيكي إلى التحف الفنية.',
      bioEn: 'Craftsman specializing in fine woodworking, from classic furniture to artistic pieces.',
      experienceYears: 8,
      primaryCategory: 'Woodworking',
      additionalCategories: ['Furniture', 'Sculpture'],
      isVerified: true,
      trustedHands: false,
      priceRange: '100-500',
      specializations: ['Olive wood carving', 'Inlay work', 'Custom furniture'],
    });

    await ArtisanProfile.create({
      userId: craftsman3.id,
      bio: 'مصمم مجوهرات محترف، أعمل بالفضة والذهب والخرز التقليدي.',
      bioEn: 'Professional jewelry designer working with silver, gold, and traditional beads.',
      experienceYears: 6,
      primaryCategory: 'Jewelry & Accessories',
      additionalCategories: ['Beadwork', 'Metal Smithing'],
      isVerified: true,
      trustedHands: false,
      priceRange: '30-450',
      specializations: ['Silver smithing', 'Bead weaving', 'Custom rings'],
    });

    await ArtisanProfile.create({
      userId: craftsman4.id,
      bio: 'أخصائية في الكروشيه والتريكو، أصنع قطعاً فريدة من الملابس والإكسسوارات.',
      bioEn: 'Crochet and knitting specialist, creating unique clothing and accessories.',
      experienceYears: 5,
      primaryCategory: 'Crochet & Knitting',
      additionalCategories: ['Accessories', 'Home Decor'],
      isVerified: false,
      trustedHands: false,
      priceRange: '20-150',
      specializations: ['Crochet garments', 'Amigurumi', 'Knitted blankets'],
    });



    // ── 4.5 Portfolio Items ────────────────────────────────────────────────
    console.log('🖼️ Adding portfolio items...');

    // Portfolio data for each artisan
    const portfolioData = {
      [craftsman1.id]: [{
          titleAr: 'مزهرية فخار مطعمة بالزجاج',
          titleEn: 'Glass-inlaid Clay Vase',
          descriptionAr: 'مزهرية فخار يدوية مطعمة بقطع زجاجية ملونة، تم حرقها في فرن تقليدي.',
          descriptionEn: 'Handmade clay vase inlaid with colorful glass pieces, fired in a traditional kiln.',
        },
        {
          titleAr: 'طبق خزفي مزخرف بنقوش فلسطينية',
          titleEn: 'Decorative Ceramic Plate with Palestinian Patterns',
          descriptionAr: 'طبق خزفي مزخرف بنقوش فلسطينية تقليدية، مناسب للاستخدام اليومي أو للعرض.',
          descriptionEn: 'Ceramic plate decorated with traditional Palestinian patterns, suitable for daily use or display.',
        },
      ],
      [craftsman2.id]: [{
          titleAr: 'تحفة خشب زيتون منحوتة يدوياً',
          titleEn: 'Hand-carved Olive Wood Sculpture',
          descriptionAr: 'منحوتة فنية من خشب الزيتون المستخرج من أراضي فلسطين، تم تشكيلها يدوياً.',
          descriptionEn: 'Artistic sculpture from olive wood sourced from Palestinian lands, hand-shaped using traditional tools.',
        },
        {
          titleAr: 'طاولة قهوة عثمانية من الجوز',
          titleEn: 'Ottoman Walnut Coffee Table',
          descriptionAr: 'طاولة قهوة مصممة على الطراز العثماني، مصنوعة من خشب الجوز الطبيعي مع تفاصيل دقيقة.',
          descriptionEn: 'Coffee table designed in Ottoman style, made from natural walnut wood with fine details.',
        },
      ],
      [craftsman3.id]: [{
          titleAr: 'عقد فضة بحجر عقيق طبيعي',
          titleEn: 'Silver Necklace with Natural Agate',
          descriptionAr: 'عقد من الفضة عيار 925 مع حجر عقيق طبيعي، تصميم عصري مستوحى من الجمال الطبيعي.',
          descriptionEn: '925 silver necklace with natural agate stone, modern design inspired by natural beauty.',
        },
        {
          titleAr: 'سوار خرز فلسطيني تقليدي',
          titleEn: 'Traditional Palestinian Bead Bracelet',
          descriptionAr: 'سوار مصنوع يدوياً من الخرز الملون بتصميم تقليدي يمثل التراث الفلسطيني.',
          descriptionEn: 'Handmade bracelet from colorful beads with a traditional design representing Palestinian heritage.',
        },
      ],
      [craftsman4.id]: [{
          titleAr: 'بطانية كروشيه صوفية دافئة',
          titleEn: 'Warm Crochet Wool Blanket',
          descriptionAr: 'بطانية صوفية كروشيه مصنوعة يدوياً من صوف طبيعي، دافئة ومثالية لأيام الشتاء.',
          descriptionEn: 'Handmade wool crochet blanket from natural wool, warm and perfect for winter days.',
        },
        {
          titleAr: 'حقيبة كروشيه يدوية ملونة',
          titleEn: 'Colorful Handmade Crochet Bag',
          descriptionAr: 'حقيبة يدوية مصنوعة من الكروشيه بألوان زاهية، مثالية للاستخدام اليومي.',
          descriptionEn: 'Handmade crochet bag with bright colors, perfect for daily use.',
        },
      ],
    };

    // Add portfolio items for each artisan
    for (const [userId, items] of Object.entries(portfolioData)) {
      const profile = await ArtisanProfile.findOne({
        where: {
          userId
        }
      });
      if (profile) {
        for (const item of items) {
          await PortfolioItem.create({
            artisanProfileId: profile.id,
            titleAr: item.titleAr,
            titleEn: item.titleEn,
            descriptionAr: item.descriptionAr,
            descriptionEn: item.descriptionEn,
            imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
          });
        }
      }
    }
    // ── 5. Reviews for each artisan ──────────────────────────────────────────
    console.log('⭐ Seeding reviews...');

    const reviewComments = {
      'Pottery & Ceramics': [{
          ar: 'عمل رائع جداً، الفخار متقن وذو جودة عالية.',
          en: 'Excellent work, pottery is precise and high quality.'
        },
        {
          ar: 'تعامل محترف وتوصيل في الوقت المحدد.',
          en: 'Professional dealing and on-time delivery.'
        },
        {
          ar: 'قطعه فنية جميلة، أنصح بها بشدة.',
          en: 'Beautiful art piece, highly recommended.'
        },
      ],
      'Woodworking': [{
          ar: 'خشب ممتاز وتفاصيل دقيقة، تحفة فنية.',
          en: 'Excellent wood and fine details, a masterpiece.'
        },
        {
          ar: 'صُنع يدوي رائع، أنصح به لكل محبي الخشب.',
          en: 'Great handcraft, recommend to all wood lovers.'
        },
        {
          ar: 'جودة عالية وسعر مناسب.',
          en: 'High quality and fair price.'
        },
      ],
      'Jewelry & Accessories': [{
          ar: 'تصميم أنيق وجودة ممتازة، سعر معقول.',
          en: 'Elegant design and excellent quality, reasonable price.'
        },
        {
          ar: 'مجوهرات رائعة، أنصح بها.',
          en: 'Great jewelry, recommended.'
        },
        {
          ar: 'عمل دقيق ومتقن، شكراً للحرفي.',
          en: 'Precise and meticulous work, thanks to the artisan.'
        },
      ],
      'Crochet & Knitting': [{
          ar: 'كروشيه جميل وناعم، لون رائع.',
          en: 'Beautiful and soft crochet, great color.'
        },
        {
          ar: 'صنعة ممتازة، أنصح بها.',
          en: 'Excellent craft, recommended.'
        },
        {
          ar: 'شغل نظيف ومتقن، سعيدة بالشراء.',
          en: 'Clean and precise work, happy with the purchase.'
        },
      ],
    };

    // For each artisan, assign reviews based on primaryCategory
    const artisanUsers = [craftsman1, craftsman2, craftsman3, craftsman4];
    const categories = ['Pottery & Ceramics', 'Woodworking', 'Jewelry & Accessories', 'Crochet & Knitting'];

    for (let i = 0; i < artisanUsers.length; i++) {
      const artisan = artisanUsers[i];
      const category = categories[i];
      const comments = reviewComments[category] || reviewComments['Pottery & Ceramics'];
      // Create 2-3 reviews per artisan
      const numReviews = 2 + Math.floor(Math.random() * 2); // 2 or 3
      for (let r = 0; r < numReviews; r++) {
        const comment = comments[r % comments.length];
        const rating = 4 + Math.floor(Math.random() * 2); // 4 or 5
        await Review.create({
          artisanId: artisan.id,
          customerId: customer.id,
          orderId: null, // not linked to a specific order
          rating: rating,
          commentAr: comment.ar,
          commentEn: comment.en,
        });
      }
    }

    // ── 5. Products ──────────────────────────────────────────────────────────
    console.log('🛍️  Seeding Products...');

    const product1 = await Product.create({
      titleAr: 'مزهرية فخار يدوية',
      titleEn: 'Handcrafted Clay Vase',
      description: 'Traditional Palestinian clay vase crafted with natural pottery techniques.',
      price: 120.00,
      category: 'Pottery & Ceramics',
      imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
      craftsmanId: craftsman1.id,
    });

    const product2 = await Product.create({
      titleAr: 'تحفة خشب زيتون',
      titleEn: 'Olive Wood Sculpture',
      description: 'Carved from authentic West Bank olive tree branches.',
      price: 250.00,
      category: 'Woodworking',
      imageUrl: 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=500',
      craftsmanId: craftsman2.id,
    });

    const product3 = await Product.create({
      titleAr: 'عقد خرز تقليدي',
      titleEn: 'Traditional Beaded Necklace',
      description: 'Handmade beaded necklace with Palestinian geometric patterns.',
      price: 85.00,
      category: 'Jewelry & Accessories',
      imageUrl: 'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=500',
      craftsmanId: craftsman3.id,
    });

    // ── 6. Exhibitions ──────────────────────────────────────────────────────
    console.log('🎪 Seeding Exhibitions...');

    // ----- Exhibition 1: owned by exhibitionOwner (Beit Jala) -----
    const exhibition1 = await Exhibition.create({
      name: 'أسبوع الحرف اليدوية بعمّان',
      nameEn: 'Amman Handmade Week',
      description: 'معرض أسبوعي يجمع أفضل الحرفيين اليدويين والفنون التراثية بعمّان.',
      descriptionEn: 'Weekly handmade crafts and heritage arts exhibition in Amman.',
      location: 'عمّان',
      locationEn: 'Amman',
      startDate: new Date('2026-07-01'),
      endDate: new Date('2026-07-03'),
      gradient: ['#1976D2', '#009688'],
      ownerId: exhibitionOwner.id,
      capacity: 20,
      categoryCapacities: {
        'Pottery & Ceramics': 5,
        'Woodworking': 5,
        'Jewelry & Accessories': 5,
        'Textile & Embroidery': 5,
      },
      status: 'active',
      boothLayout: [{
          id: 'A1',
          price: 25.00,
          description: 'Main hall corner'
        },
        {
          id: 'A2',
          price: 25.00,
          description: 'Main hall center'
        },
        {
          id: 'A3',
          price: 25.00,
          description: 'Main hall center'
        },
        {
          id: 'B1',
          price: 20.00,
          description: 'Side wing'
        },
        {
          id: 'B2',
          price: 20.00,
          description: 'Side wing'
        },
      ],
      isFull: false,
      eventType: 'Craft Fair',
      eventTheme: 'Cultural Heritage',
      targetAudience: 'General Public',
      priceRange: '10-25 JD',
      isPublic: true,
      country: 'الأردن',
      city: 'عمّان',
      street: 'شارع المدينة المنورة',
      building: 'مركز الحرفيين',
      extraDetails: 'الطابق الثاني، قاعة رقم 3',
      latitude: 31.9539,
      longitude: 35.9106,
      manualLocation: false,
      selectedDates: [{
          date: '2026-07-01T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-07-02T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-07-03T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
      ],
      crafts: ['Pottery & Ceramics', 'Woodworking', 'Jewelry & Accessories', 'Textile & Embroidery'],
      boothRows: 2,
      boothColumns: 3,
      boothPrice: 25.00,
      venueType: 'Public Venue',
      hasPermit: true,
      hasBusinessLicense: false,
      permitNumber: 'JO-P-2024-12345',
      issuerName: 'أمانة عمّان الكبرى',
      issuerPhone: '+962-6-555-1234',
      issueDate: new Date('2024-01-15'),
      expiryDate: new Date('2025-01-15'),
      // ── New flags ──
      verified: true, // approved
      featured: true, // featured on home
    });

    // ----- Exhibition 2: owned by exhibitionOwner -----
    const exhibition2 = await Exhibition.create({
      name: 'سوق رمضان الحرفي',
      nameEn: 'Ramadan Craft Market',
      description: 'سوق حرفي رمضاني مميز لعرض الأعمال الفنية والتراثية والإكسسوارات.',
      descriptionEn: 'Special Ramadan craft market displaying traditional artistic crafts and accessories.',
      location: 'إربد',
      locationEn: 'Irbid',
      startDate: new Date('2026-08-20'),
      endDate: new Date('2026-08-21'),
      gradient: ['#E64A19', '#D32F2F'],
      ownerId: exhibitionOwner.id,
      capacity: 15,
      categoryCapacities: {
        'Woodworking': 5,
        'Jewelry & Accessories': 5,
        'Pottery & Ceramics': 5,
      },
      status: 'upcoming',
      boothLayout: [{
          id: 'P1',
          price: 35.00,
          description: 'Premium center booth'
        },
        {
          id: 'P2',
          price: 30.00,
          description: 'Corner booth'
        },
      ],
      isFull: false,
      eventType: 'Pop-up Market',
      eventTheme: 'Traditional',
      targetAudience: 'Families',
      priceRange: 'Free',
      isPublic: true,
      country: 'الأردن',
      city: 'إربد',
      street: 'شارع الجامعة',
      building: 'حدائق إربد',
      extraDetails: 'الموقع مقابل المركز الثقافي',
      latitude: 32.5520,
      longitude: 35.8510,
      manualLocation: false,
      selectedDates: [{
          date: '2026-08-20T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
        {
          date: '2026-08-21T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
        {
          date: '2026-08-22T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
      ],
      crafts: ['Woodworking', 'Jewelry & Accessories', 'Pottery & Ceramics'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 30.00,
      venueType: 'Public Venue',
      hasPermit: true,
      hasBusinessLicense: false,
      permitNumber: 'JO-P-2024-98765',
      issuerName: 'بلدية إربد الكبرى',
      issuerPhone: '+962-2-555-1234',
      issueDate: new Date('2024-02-10'),
      expiryDate: new Date('2025-02-10'),
      verified: true,
      featured: false,
    });

    // ----- Exhibition 3: owned by exhibitionOwner (past event) -----
    const exhibition3 = await Exhibition.create({
      name: 'معرض الفنون الشعبية',
      nameEn: 'Folk Arts Fair',
      description: 'معرض شامل للفنون الشعبية والتراثية بالزرقاء.',
      descriptionEn: 'Comprehensive folk arts and heritage exhibition in Zarqa.',
      location: 'الزرقاء',
      locationEn: 'Zarqa',
      startDate: new Date('2026-06-10'),
      endDate: new Date('2026-06-11'),
      gradient: ['#7B1FA2', '#3F51B5'],
      ownerId: exhibitionOwner.id,
      capacity: 12,
      status: 'past',
      boothLayout: [],
      isFull: false,
      eventType: 'Heritage Festival',
      eventTheme: 'Cultural Heritage',
      targetAudience: 'General Public',
      priceRange: '5-15 JD',
      isPublic: true,
      country: 'الأردن',
      city: 'الزرقاء',
      street: 'شارع الملك عبدالله',
      building: 'قاعة الثقافة',
      extraDetails: 'بجانب المسجد الكبير',
      latitude: 32.0833,
      longitude: 36.1000,
      manualLocation: false,
      selectedDates: [{
          date: '2026-06-10T00:00:00.000Z',
          start: '10:00',
          end: '20:00'
        },
        {
          date: '2026-06-11T00:00:00.000Z',
          start: '10:00',
          end: '20:00'
        },
      ],
      crafts: ['Painting', 'Calligraphy', 'Ceramics'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 15.00,
      venueType: 'Public Venue',
      hasPermit: true,
      hasBusinessLicense: false,
      permitNumber: 'JO-P-2023-54321',
      issuerName: 'بلدية الزرقاء',
      issuerPhone: '+962-5-555-1234',
      issueDate: new Date('2023-05-01'),
      expiryDate: new Date('2024-05-01'),
      verified: true,
      featured: false,
    });

    // ----- Exhibition 4: owned by exhibitionOwner (upcoming) -----
    const exhibition4 = await Exhibition.create({
      name: 'معرض التراث والحرف 2026',
      nameEn: 'Heritage & Craft Expo 2026',
      description: 'معرض سنوي يجمع أفضل الحرفيين التقليديين من جميع أنحاء فلسطين.',
      descriptionEn: 'Annual fair bringing together top traditional artisans from across Palestine.',
      location: 'بيت لحم',
      locationEn: 'Bethlehem',
      startDate: new Date('2026-09-10'),
      endDate: new Date('2026-09-12'),
      gradient: ['#388E3C', '#00796B'],
      ownerId: exhibitionOwner.id,
      capacity: 10,
      categoryCapacities: {
        'Pottery & Ceramics': 3,
        'Woodworking': 3,
        'Jewelry & Accessories': 4,
      },
      status: 'upcoming',
      boothLayout: [{
          id: 'C1',
          price: 20.00,
          description: 'Central aisle'
        },
        {
          id: 'C2',
          price: 20.00,
          description: 'Central aisle'
        },
      ],
      isFull: false,
      eventType: 'Heritage Festival',
      eventTheme: 'Cultural Heritage',
      targetAudience: 'Art Enthusiasts',
      priceRange: '10-20 JD',
      isPublic: true,
      country: 'فلسطين',
      city: 'بيت لحم',
      street: 'شارع المهد',
      building: 'مركز بيت لحم الثقافي',
      extraDetails: 'بجوار كنيسة المهد',
      latitude: 31.7055,
      longitude: 35.1988,
      manualLocation: false,
      selectedDates: [{
          date: '2026-09-10T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-09-11T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-09-12T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
      ],
      crafts: ['Pottery & Ceramics', 'Woodworking', 'Jewelry & Accessories'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 20.00,
      venueType: 'Community Center',
      hasPermit: false,
      hasBusinessLicense: true,
      permitNumber: null,
      issuerName: 'وزارة السياحة والآثار',
      issuerPhone: '+970-2-555-1234',
      issueDate: new Date('2024-03-01'),
      expiryDate: new Date('2025-03-01'),
      verified: true,
      featured: false,
    });

    // ----- Exhibition 5: owned by exhibitionOwner (upcoming) -----
    const exhibition5 = await Exhibition.create({
      name: 'سوق الحرفيين بالقدس 2026',
      nameEn: 'Jerusalem Artisan Market 2026',
      description: 'سوق حرفي متميز في قلب القدس القديمة.',
      descriptionEn: 'Exclusive artisan market in the heart of Old City Jerusalem.',
      location: 'القدس',
      locationEn: 'Jerusalem',
      startDate: new Date('2026-10-05'),
      endDate: new Date('2026-10-07'),
      gradient: ['#D4A017', '#B8860B'],
      ownerId: exhibitionOwner.id,
      capacity: 8,
      status: 'upcoming',
      boothLayout: [{
        id: 'J1',
        price: 40.00,
        description: 'Old City Entrance'
      }, ],
      isFull: false,
      eventType: 'Pop-up Market',
      eventTheme: 'Luxury/High-End',
      targetAudience: 'Collectors',
      priceRange: '25-50 JD',
      isPublic: true,
      country: 'فلسطين',
      city: 'القدس',
      street: 'شارع السلسلة',
      building: 'سوق القطانين',
      extraDetails: 'مدخل السوق من جهة باب السلسلة',
      latitude: 31.7767,
      longitude: 35.2345,
      manualLocation: false,
      selectedDates: [{
          date: '2026-10-05T00:00:00.000Z',
          start: '09:00',
          end: '20:00'
        },
        {
          date: '2026-10-06T00:00:00.000Z',
          start: '09:00',
          end: '20:00'
        },
        {
          date: '2026-10-07T00:00:00.000Z',
          start: '09:00',
          end: '20:00'
        },
      ],
      crafts: ['Jewelry & Accessories', 'Pottery & Ceramics', 'Textiles'],
      boothRows: 1,
      boothColumns: 1,
      boothPrice: 40.00,
      venueType: 'Private Gallery',
      hasPermit: false,
      hasBusinessLicense: true,
      permitNumber: null,
      issuerName: 'بلدية القدس',
      issuerPhone: '+970-2-555-6789',
      issueDate: new Date('2024-06-01'),
      expiryDate: new Date('2025-06-01'),
      verified: true,
      featured: true, // also featured
    });

    // ----- Exhibition 6: owned by craftsman1 (Ahmad) -----
    const exhibition6 = await Exhibition.create({
      name: 'معرض الفخار والخزف بنابلس',
      nameEn: 'Pottery & Ceramics Exhibition Nablus',
      description: 'معرض متخصص في الفخار والخزف اليدوي، يستضيف أفضل الحرفيين في المنطقة.',
      descriptionEn: 'Exhibition specialized in handcrafted pottery and ceramics, hosting the best artisans in the region.',
      location: 'نابلس',
      locationEn: 'Nablus',
      startDate: new Date('2026-11-01'),
      endDate: new Date('2026-11-03'),
      gradient: ['#F57C00', '#BF360C'],
      ownerId: craftsman1.id,
      capacity: 15,
      categoryCapacities: {
        'Pottery & Ceramics': 10,
        'Sculpture': 5,
      },
      status: 'upcoming',
      boothLayout: [{
          id: 'N1',
          price: 18.00,
          description: 'Main hall'
        },
        {
          id: 'N2',
          price: 18.00,
          description: 'Main hall'
        },
        {
          id: 'N3',
          price: 15.00,
          description: 'Side area'
        },
      ],
      isFull: false,
      eventType: 'Art Exhibition',
      eventTheme: 'Modern',
      targetAudience: 'Art Enthusiasts',
      priceRange: '10-25 JD',
      isPublic: true,
      country: 'فلسطين',
      city: 'نابلس',
      street: 'شارع النجاح',
      building: 'مركز الفخاريات',
      extraDetails: 'الطابق الأول، قاعة العرض الكبرى',
      latitude: 32.2240,
      longitude: 35.2544,
      manualLocation: false,
      selectedDates: [{
          date: '2026-11-01T00:00:00.000Z',
          start: '10:00',
          end: '19:00'
        },
        {
          date: '2026-11-02T00:00:00.000Z',
          start: '10:00',
          end: '19:00'
        },
        {
          date: '2026-11-03T00:00:00.000Z',
          start: '10:00',
          end: '19:00'
        },
      ],
      crafts: ['Pottery & Ceramics', 'Sculpture'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 18.00,
      venueType: 'Private Gallery',
      hasPermit: true,
      hasBusinessLicense: false,
      permitNumber: 'PS-2024-1122',
      issuerName: 'وزارة الثقافة',
      issuerPhone: '+970-9-555-1234',
      issueDate: new Date('2024-07-15'),
      expiryDate: new Date('2025-07-15'),
      verified: true,
      featured: false,
    });

    // ----- Exhibition 7: owned by craftsman2 (Salma) -----
    const exhibition7 = await Exhibition.create({
      name: 'معرض الحرف الخشبية والتحف',
      nameEn: 'Wood Crafts & Artifacts Exhibition',
      description: 'معرض يضم أعمالاً فنية من الخشب، من الأثاث إلى المجسمات الصغيرة.',
      descriptionEn: 'Exhibition featuring artistic woodwork, from furniture to small sculptures.',
      location: 'الخليل',
      locationEn: 'Hebron',
      startDate: new Date('2026-12-01'),
      endDate: new Date('2026-12-02'),
      gradient: ['#33691E', '#1B5E20'],
      ownerId: craftsman2.id,
      capacity: 12,
      categoryCapacities: {
        'Woodworking': 8,
        'Furniture': 4,
      },
      status: 'upcoming',
      boothLayout: [{
          id: 'H1',
          price: 22.00,
          description: 'Main exhibition hall'
        },
        {
          id: 'H2',
          price: 20.00,
          description: 'Side gallery'
        },
      ],
      isFull: false,
      eventType: 'Craft Fair',
      eventTheme: 'Eco/Sustainable',
      targetAudience: 'General Public',
      priceRange: 'Free',
      isPublic: true,
      country: 'فلسطين',
      city: 'الخليل',
      street: 'شارع الشهداء',
      building: 'مركز الحرف التقليدية',
      extraDetails: 'القاعة الرئيسية - طابق الأرض',
      latitude: 31.5326,
      longitude: 35.0995,
      manualLocation: false,
      selectedDates: [{
          date: '2026-12-01T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
        {
          date: '2026-12-02T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
        {
          date: '2026-12-03T00:00:00.000Z',
          start: '09:00',
          end: '17:00'
        },
      ],
      crafts: ['Woodworking', 'Furniture'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 20.00,
      venueType: 'Community Center',
      hasPermit: false,
      hasBusinessLicense: true,
      permitNumber: 'PS-2024-3344',
      issuerName: 'بلدية الخليل',
      issuerPhone: '+970-2-555-3344',
      issueDate: new Date('2024-08-01'),
      expiryDate: new Date('2025-08-01'),
      verified: true,
      featured: false,
    });

    // ----- Exhibition 8: NEW – PENDING (for admin approval testing) -----
    const exhibition8 = await Exhibition.create({
      name: 'معرض ابتكارات الحرف اليدوية (تحت المراجعة)',
      nameEn: 'Handicrafts Innovation Exhibition (Pending)',
      description: 'معرض جديد يقدم ابتكارات حديثة في الحرف اليدوية، بحاجة لمراجعة الإدارة.',
      descriptionEn: 'A new exhibition showcasing modern innovations in handicrafts, pending admin review.',
      location: 'رام الله',
      locationEn: 'Ramallah',
      startDate: new Date('2026-11-15'),
      endDate: new Date('2026-11-20'),
      gradient: ['#FF6F00', '#E65100'],
      ownerId: exhibitionOwner.id, // same owner for testing
      capacity: 10,
      categoryCapacities: {
        'Pottery & Ceramics': 3,
        'Jewelry & Accessories': 3,
        'Textiles': 4,
      },
      status: 'pending', // special status for pending
      boothLayout: [{
          id: 'R1',
          price: 20.00,
          description: 'Main hall'
        },
        {
          id: 'R2',
          price: 20.00,
          description: 'Main hall'
        },
      ],
      isFull: false,
      eventType: 'Art Exhibition',
      eventTheme: 'Modern',
      targetAudience: 'Art Enthusiasts',
      priceRange: '10-20 JD',
      isPublic: true,
      country: 'فلسطين',
      city: 'رام الله',
      street: 'شارع الإذاعة',
      building: 'مركز الفنون',
      extraDetails: 'الطابق الثالث',
      latitude: 31.9038,
      longitude: 35.2034,
      manualLocation: false,
      selectedDates: [{
          date: '2026-11-15T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-11-16T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
        {
          date: '2026-11-17T00:00:00.000Z',
          start: '10:00',
          end: '18:00'
        },
      ],
      crafts: ['Pottery & Ceramics', 'Jewelry & Accessories', 'Textiles'],
      boothRows: 2,
      boothColumns: 2,
      boothPrice: 20.00,
      venueType: 'Community Center',
      hasPermit: false,
      hasBusinessLicense: false,
      permitNumber: null,
      issuerName: '',
      issuerPhone: '',
      issueDate: null,
      expiryDate: null,
      verified: false, // pending verification
      featured: false,
    });
    // ── 7.5 Seed Attendance ─────────────────────────────────────────────
    console.log('📋 Seeding daily attendance...');
    const attendanceDate = new Date('2026-07-01'); // first day of exhibition1
    for (const reg of await ExhibitionCraftsman.findAll({
        where: {
          exhibitionId: exhibition1.id
        }
      })) {
      await ExhibitionDayAttendance.create({
        exhibitionId: exhibition1.id,
        craftsmanId: reg.craftsmanId,
        date: attendanceDate,
        isPresent: true,
      });
    }
    // For exhibition2, use its start date
    const attendanceDate2 = new Date('2026-08-20');
    for (const reg of await ExhibitionCraftsman.findAll({
        where: {
          exhibitionId: exhibition2.id
        }
      })) {
      await ExhibitionDayAttendance.create({
        exhibitionId: exhibition2.id,
        craftsmanId: reg.craftsmanId,
        date: attendanceDate2,
        isPresent: true,
      });
    }
    // ── Delivery Subsystem Seeding ──────────────────────────────────────
    console.log('🚚 Seeding Delivery Profile & Vehicle...');
    await DeliveryProfile.create({
      driverId: deliveryUser.id,
      isOnline: true,
      rating: 4.9,
      totalDeliveries: 234,
      todayDeliveries: 5,
      todayEarnings: 125.00,
      totalEarnings: 435.50,
      isVerified: true,
    });

    await DeliveryVehicle.create({
      driverId: deliveryUser.id,
      make: 'Skoda',
      model: 'Octavia',
      year: '2018',
      color: 'أبيض',
      colorEn: 'White',
      licensePlate: 'ABC 1234',
      type: 'سيارة',
      typeEn: 'Car',
      capacity: '500 كجم',
      capacityEn: '500 kg',
    });
    console.log('📦 Seeding Delivery Orders...');
    await DeliveryOrder.create({
      orderCode: 'ORD-9021',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman1.id,
      pickupAddress: 'مشغل الفن الجميل - البلدة القديمة',
      dropoffAddress: 'حي رفيديا - بجانب المستشفى',
      postedAt: new Date('2026-08-07T10:30:00Z'),
      dueAt: new Date('2026-08-07T14:00:00Z'),
      distanceKm: 1.2,
      earningAmount: 15.00,
      weightKg: 2.5,
      isFragile: true,
      status: 'active',
      customerPhone: '+970599000111',
      pickupPhone: '+970599000222',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9022',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman2.id,
      pickupAddress: 'متجر الصدف - شارع فيصل',
      dropoffAddress: 'المخفية - شارع 15',
      postedAt: new Date('2026-08-07T11:15:00Z'),
      dueAt: new Date('2026-08-07T16:30:00Z'),
      distanceKm: 3.5,
      earningAmount: 25.00,
      weightKg: 1.8,
      isFragile: false,
      status: 'active',
      customerPhone: '+970599000333',
      pickupPhone: '+970599000444',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9015',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman2.id,
      pickupAddress: 'مشغل الخشب القديم - شارع الحرف',
      dropoffAddress: 'جامعة النجاح - الحرم الجديد',
      postedAt: new Date('2026-08-07T08:00:00Z'),
      dueAt: new Date('2026-08-08T09:00:00Z'),
      distanceKm: 2.1,
      earningAmount: 20.00,
      weightKg: 1.5,
      isFragile: false,
      status: 'available',
      customerPhone: '+970599000555',
      pickupPhone: '+970599000666',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9018',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman3.id,
      pickupAddress: 'فن النحاسيات - شارع السلام',
      dropoffAddress: 'جبل النصر - شارع 8',
      postedAt: new Date('2026-08-07T07:30:00Z'),
      dueAt: new Date('2026-08-08T10:30:00Z'),
      distanceKm: 0.8,
      earningAmount: 12.00,
      weightKg: 0.4,
      isFragile: true,
      status: 'available',
      customerPhone: '+970599000777',
      pickupPhone: '+970599000888',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9008',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman4.id,
      pickupAddress: 'فن النحاسيات - شارع السلام',
      dropoffAddress: 'جبل النصر - شارع 8',
      postedAt: new Date('2026-08-06T11:30:00Z'),
      dueAt: new Date('2026-08-06T12:00:00Z'),
      deliveredAt: new Date('2026-08-06T11:55:00Z'),
      distanceKm: 0.8,
      earningAmount: 12.00,
      weightKg: 0.5,
      isFragile: false,
      status: 'completed',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9005',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman3.id,
      pickupAddress: 'متجر الصدف - شارع فيصل',
      dropoffAddress: 'المخفية - شارع 15',
      postedAt: new Date('2026-08-05T09:15:00Z'),
      dueAt: new Date('2026-08-05T10:00:00Z'),
      deliveredAt: new Date('2026-08-05T09:50:00Z'),
      distanceKm: 3.5,
      earningAmount: 25.00,
      weightKg: 0.3,
      isFragile: false,
      status: 'completed',
    });

    await DeliveryOrder.create({
      orderCode: 'ORD-9003',
      driverId: deliveryUser.id,
      customerId: customer.id,
      craftsmanId: craftsman1.id,
      pickupAddress: 'مشغل الفن الجميل - البلدة القديمة',
      dropoffAddress: 'حي رفيديا - بجانب المستشفى',
      postedAt: new Date('2026-08-04T16:45:00Z'),
      dueAt: new Date('2026-08-04T18:00:00Z'),
      distanceKm: 1.2,
      earningAmount: 0.00,
      weightKg: 1.0,
      isFragile: true,
      status: 'cancelled',
      cancelledBy: 'customer',
      cancelReason: 'إلغاء من قبل العميل',
    });

    console.log('⚠️ Seeding Delivery Issues & Emergency Alerts...');
    const DeliveryIssue = require('./src/models/DeliveryIssue');
    await DeliveryIssue.bulkCreate([
      {
        driverId: deliveryUser.id,
        issueType: 'sos',
        description: 'Emergency SOS Alert! Driver requested urgent assistance near Al-Nuzha St, Ramallah.',
        status: 'new',
        reportedBy: 'driver',
        notes: 'Driver pressed emergency SOS button from vehicle',
      },
      {
        driverId: deliveryUser.id,
        issueType: 'fraud',
        description: 'AI System Warning: Marked order #ORD-9021 as delivered while being 4.2 km away from dropoff location.',
        status: 'new',
        reportedBy: 'system',
        notes: 'GPS mismatch detected by fraud analysis engine',
      },
      {
        driverId: deliveryUser.id,
        issueType: 'complaint',
        description: 'Customer reported broken fragile pottery item upon arrival.',
        status: 'in_progress',
        reportedBy: 'customer',
        notes: 'Customer provided photo of cracked ceramic vase',
      },
      {
        driverId: deliveryUser.id,
        issueType: 'undelivered',
        description: 'Customer unreachable after 3 contact attempts at dropoff address.',
        status: 'resolved',
        reportedBy: 'driver',
        notes: 'Order returned to craftsman shop safely',
      },
    ]);
    // console.log('📦 Seeding Delivery Orders...');
    // await DeliveryOrder.create({
    //   orderCode: 'ORD-9021',
    //   driverId: deliveryUser.id,
    //   customerId: customer.id,
    //   craftsmanId: craftsman1.id,
    //   productName: 'مزهرية فخار يدوية (قابلة للكسر)',
    //   productNameEn: 'Handcrafted Clay Vase (Fragile)',
    //   pickupAddress: 'مشغل الفن الجميل - البلدة القديمة',
    //   pickupAddressEn: 'Beautiful Art Studio - Old Town',
    //   dropoffAddress: 'حي رفيديا - بجانب المستشفى',
    //   dropoffAddressEn: 'Rafidia Area - Near Hospital',
    //   postedAt: new Date('2026-07-29T13:30:00Z'),
    //   dueAt: new Date('2026-07-29T15:00:00Z'),
    //   distanceKm: 1.2,
    //   earningAmount: 15.00,
    //   weightKg: 2.5,
    //   isFragile: true,
    //   status: 'active',
    //   customerName: 'أحمد محمود',
    //   customerNameEn: 'Ahmad Mahmoud',
    //   customerPhone: '+970599000111',
    //   pickupPhone: '+970599000222',
    // });

    // await DeliveryOrder.create({
    //   orderCode: 'ORD-8832',
    //   driverId: null,
    //   customerId: customer.id,
    //   craftsmanId: craftsman3.id,
    //   productName: 'مجوهرات فضة (4 قطع)',
    //   productNameEn: 'Silver Jewelry (4 pieces)',
    //   pickupAddress: 'متجر الصدف - شارع فيصل',
    //   pickupAddressEn: 'Shell Shop - Faisal St',
    //   dropoffAddress: 'المخفية - شارع 15',
    //   dropoffAddressEn: 'Al-Makhfiya - St 15',
    //   postedAt: new Date('2026-07-29T14:00:00Z'),
    //   dueAt: new Date('2026-07-29T17:30:00Z'),
    //   distanceKm: 3.5,
    //   earningAmount: 25.00,
    //   weightKg: 0.8,
    //   isFragile: false,
    //   status: 'available',
    //   customerName: 'سارة عمر',
    //   customerNameEn: 'Sara Omar',
    //   customerPhone: '+970599000333',
    //   pickupPhone: '+970599000444',
    // });

    // await DeliveryOrder.create({
    //   orderCode: 'ORD-9015',
    //   driverId: deliveryUser.id,
    //   customerId: customer.id,
    //   craftsmanId: craftsman2.id,
    //   productName: 'تحفة خشب زيتون (صغير)',
    //   productNameEn: 'Small Olive Wood Carving',
    //   pickupAddress: 'مشغل الخشب القديم - شارع الحرف',
    //   pickupAddressEn: 'Old Woodshop - Craft St',
    //   dropoffAddress: 'جامعة النجاح - الحرم الجديد',
    //   dropoffAddressEn: 'An-Najah University - New Campus',
    //   postedAt: new Date('2026-07-29T10:00:00Z'),
    //   dueAt: new Date('2026-07-30T09:00:00Z'),
    //   distanceKm: 2.1,
    //   earningAmount: 20.00,
    //   weightKg: 1.5,
    //   isFragile: false,
    //   status: 'upcoming',
    //   customerName: 'محمد علي',
    //   customerNameEn: 'Mohammad Ali',
    //   customerPhone: '+970599000555',
    //   pickupPhone: '+970599000666',
    // });

    // await DeliveryOrder.create({
    //   orderCode: 'ORD-9008',
    //   driverId: deliveryUser.id,
    //   customerId: customer.id,
    //   craftsmanId: craftsman4.id,
    //   productName: 'حقيبة كروشيه يدوية',
    //   productNameEn: 'Handmade Crochet Bag',
    //   pickupAddress: 'فن النحاسيات - شارع السلام',
    //   pickupAddressEn: 'Copper Art - Salam St',
    //   dropoffAddress: 'جبل النصر - شارع 8',
    //   dropoffAddressEn: 'Jabal Al-Nasr - St 8',
    //   postedAt: new Date('2026-07-28T11:30:00Z'),
    //   dueAt: new Date('2026-07-28T12:00:00Z'),
    //   deliveredAt: new Date('2026-07-28T11:55:00Z'),
    //   distanceKm: 0.8,
    //   earningAmount: 12.00,
    //   weightKg: 0.5,
    //   isFragile: false,
    //   status: 'completed',
    //   customerName: 'خالد محمد',
    //   customerNameEn: 'Khalid Mohammad',
    //   rating: 5.0,
    // });

    // ── 7. Exhibition Registrations ──────────────────────────────────────
    console.log('📝 Seeding Exhibition Registrations...');

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition1.id,
      craftsmanId: craftsman1.id,
      craftCategory: 'Pottery & Ceramics',
      boothId: 'A1',
      boothPrice: 25.00,
      hasPaid: true,
      paymentReference: 'TXN-88110001',
      status: 'confirmed',
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition1.id,
      craftsmanId: craftsman2.id,
      craftCategory: 'Woodworking',
      boothId: 'A2',
      boothPrice: 25.00,
      hasPaid: true,
      paymentReference: 'TXN-88110002',
      status: 'confirmed',
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition1.id,
      craftsmanId: craftsman3.id,
      craftCategory: 'Jewelry & Accessories',
      boothId: 'A3',
      boothPrice: 25.00,
      hasPaid: false,
      paymentReference: null,
      status: 'standby',
      standbyRank: 1,
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition1.id,
      craftsmanId: craftsman4.id,
      craftCategory: 'Textile & Embroidery',
      boothId: 'B1',
      boothPrice: 20.00,
      hasPaid: false,
      paymentReference: null,
      status: 'standby',
      standbyRank: 2,
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition2.id,
      craftsmanId: craftsman1.id,
      craftCategory: 'Pottery & Ceramics',
      boothId: 'P1',
      boothPrice: 35.00,
      hasPaid: true,
      paymentReference: 'TXN-77220001',
      status: 'confirmed',
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition2.id,
      craftsmanId: craftsman2.id,
      craftCategory: 'Woodworking',
      boothId: 'P2',
      boothPrice: 30.00,
      hasPaid: true,
      paymentReference: 'TXN-77220002',
      status: 'confirmed',
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition2.id,
      craftsmanId: craftsman4.id,
      craftCategory: 'Jewelry & Accessories',
      boothId: null,
      boothPrice: null,
      hasPaid: false,
      status: 'standby',
      standbyRank: 1,
    });

    await ExhibitionCraftsman.create({
      exhibitionId: exhibition3.id,
      craftsmanId: craftsman1.id,
      craftCategory: 'Pottery & Ceramics',
      boothId: null,
      boothPrice: null,
      hasPaid: false,
      status: 'confirmed',
    });
    // ── 7.5 Daily Attendance Records ──────────────────────────────────
    console.log('📋 Seeding daily attendance for all exhibitions...');

    // Helper to create attendance for a given exhibition
    const seedAttendanceForExhibition = async (exhibition) => {
      const selectedDates = exhibition.selectedDates || [];
      if (selectedDates.length === 0) return;

      // Get all confirmed/standby artisans for this exhibition
      const registrations = await ExhibitionCraftsman.findAll({
        where: {
          exhibitionId: exhibition.id
        },
      });

      for (const dateObj of selectedDates) {
        const dateStr = dateObj.date.split('T')[0]; // 'YYYY-MM-DD'
        for (const reg of registrations) {
          // For standby artisans, we set isPresent = true by default
          // (they are not confirmed yet, but we can still mark attendance if they get promoted)
          // In the seed, we treat all as present
          await ExhibitionDayAttendance.create({
            exhibitionId: exhibition.id,
            craftsmanId: reg.craftsmanId,
            date: dateStr,
            isPresent: true,
          });
        }
      }
    };

    // Seed for all exhibitions
    const allExhibitions = [exhibition1, exhibition2, exhibition3, exhibition4, exhibition5, exhibition6, exhibition7];
    for (const ex of allExhibitions) {
      await seedAttendanceForExhibition(ex);
    }

    // ── 8. Orders ───────────────────────────────────────────────────────────
    console.log('📦 Seeding Orders...');

    await Order.create({
      customerId: customer.id,
      craftsmanId: craftsman1.id,
      productId: product1.id,
      totalAmount: 120.00,
      status: 'pending',
      shippingAddress: 'Old City, Jerusalem',
    });

    await Order.create({
      customerId: customer.id,
      craftsmanId: craftsman2.id,
      productId: product2.id,
      totalAmount: 250.00,
      status: 'processing',
      shippingAddress: 'Ramallah, West Bank',
    });

    // ── 9. Chats & Messages ────────────────────────────────────────────────
    console.log('💬 Seeding Chats & Messages...');

    const chat = await Chat.create({
      customerId: customer.id,
      craftsmanId: craftsman1.id,
      lastMessage: 'Hello, is this clay vase available for custom color requests?',
    });

    await Message.create({
      chatId: chat.id,
      senderId: customer.id,
      content: 'Hello, is this clay vase available for custom color requests?',
    });

    await Message.create({
      chatId: chat.id,
      senderId: craftsman1.id,
      content: 'Welcome! Yes, I can customize the glaze color for you. What color do you have in mind?',
    });

    // ── 10. User Interactions ──────────────────────────────────────────────
    console.log('👁️  Seeding User Interactions...');

    await UserInteraction.create({
      userId: customer.id,
      productId: product1.id,
      interactionType: 'view',
      score: 1,
    });
    await UserInteraction.create({
      userId: customer.id,
      productId: product2.id,
      interactionType: 'view',
      score: 1,
    });
    await UserInteraction.create({
      userId: customer.id,
      productId: product1.id,
      interactionType: 'like',
      score: 2,
    });

    // ── Done ─────────────────────────────────────────────────────────────────
    console.log('\n✅ ALL TABLES SEEDED SUCCESSFULLY!');
    console.log('\n─────────────────────────────────────────────────────────────');
    console.log('  Test Credentials (Password: 123456)');
    console.log('─────────────────────────────────────────────────────────────');
    console.log('  Craftsman 1:      craftsman@craftgo.com   (Ahmad)  → roles: customer, artisan');
    console.log('  Craftsman 2:      salma@craftgo.com       (Salma)  → roles: customer, artisan');
    console.log('  Craftsman 3:      rami@craftgo.com        (Rami)   → roles: customer, artisan');
    console.log('  Craftsman 4:      fatima@craftgo.com      (Fatima) → roles: customer, artisan');
    console.log('  Customer:         customer@craftgo.com              → roles: customer');
    console.log('  ✅ Delivery:      delivery@craftgo.com              → roles: customer, delivery');
    console.log('  Exhibition Owner: exhibition@craftgo.com            → roles: customer, exhibition_owner');
    console.log('  Admin:            admin@craftgo.com                 → roles: customer, admin');
    console.log('─────────────────────────────────────────────────────────────');
    console.log('\n  Delivery Login: delivery@craftgo.com / 123456');
    console.log('─────────────────────────────────────────────────────────────\n');

    process.exit(0);
  } catch (error) {
    console.error('❌ Error during database seed:', error);
    process.exit(1);
  }
}

seedDatabase();

// const sequelize = require('./src/config/database');
// const User = require('./src/models/User');
// const Role = require('./src/models/Role');
// const UserRole = require('./src/models/UserRole');
// const Product = require('./src/models/Product');
// const Exhibition = require('./src/models/Exhibition');
// const ExhibitionCraftsman = require('./src/models/ExhibitionCraftsman');
// const Order = require('./src/models/Order');
// const Chat = require('./src/models/Chat');
// const Message = require('./src/models/Message');
// const UserInteraction = require('./src/models/UserInteraction');
// const ArtisanProfile = require('./src/models/ArtisanProfile'); // NEW
// const PortfolioItem = require('./src/models/PortfolioItem'); // NEW
// const Review = require('./src/models/Review'); // NEW
// const bcrypt = require('bcryptjs');

// async function seedDatabase() {
//   try {
//     console.log('🔄 Syncing database tables...');
//     await sequelize.sync({
//       force: true
//     });

//     const hashedPassword = await bcrypt.hash('123456', 10);

//     // ── 1. Create Roles ─────────────────────────────────────────────────────
//     console.log('🔑 Creating roles...');
//     const [customerRole, artisanRole, exhibitionOwnerRole, adminRole] = await Promise.all([
//       Role.create({
//         name: 'customer'
//       }),
//       Role.create({
//         name: 'artisan'
//       }),
//       Role.create({
//         name: 'exhibition_owner'
//       }),
//       Role.create({
//         name: 'admin'
//       }),
//     ]);

//     // ── 2. Create Users ────────────────────────────────────────────────────
//     console.log('👤 Seeding Users...');

//     const admin = await User.create({
//       name: 'Admin User',
//       email: 'admin@craftgo.com',
//       password: hashedPassword,
//       city: 'Ramallah',
//     });

//     const craftsman1 = await User.create({
//       name: 'Ahmad Al-Khateeb',
//       email: 'craftsman@craftgo.com',
//       password: hashedPassword,
//       city: 'Nablus',
//     });

//     const craftsman2 = await User.create({
//       name: 'Salma Haddad',
//       email: 'salma@craftgo.com',
//       password: hashedPassword,
//       city: 'Hebron',
//     });

//     const craftsman3 = await User.create({
//       name: 'Rami Qasim',
//       email: 'rami@craftgo.com',
//       password: hashedPassword,
//       city: 'Ramallah',
//     });

//     const craftsman4 = await User.create({
//       name: 'Fatima Barakat',
//       email: 'fatima@craftgo.com',
//       password: hashedPassword,
//       city: 'Bethlehem',
//     });

//     const customer = await User.create({
//       name: 'Tariq Al-Nabulsi',
//       email: 'customer@craftgo.com',
//       password: hashedPassword,
//       city: 'Jerusalem',
//     });

//     const delivery = await User.create({
//       name: 'Sami Sweidan',
//       email: 'delivery@craftgo.com',
//       password: hashedPassword,
//       city: 'Ramallah',
//     });

//     const exhibitionOwner = await User.create({
//       name: 'Beit Jala Arts Center',
//       email: 'exhibition@craftgo.com',
//       password: hashedPassword,
//       city: 'Bethlehem',
//     });

//     // ── 3. Assign Roles ────────────────────────────────────────────────────
//     console.log('📝 Assigning roles...');

//     await UserRole.bulkCreate([{
//         userId: admin.id,
//         roleId: adminRole.id
//       },
//       {
//         userId: admin.id,
//         roleId: customerRole.id
//       },
//     ]);

//     for (const craftUser of [craftsman1, craftsman2, craftsman3, craftsman4]) {
//       await UserRole.bulkCreate([{
//           userId: craftUser.id,
//           roleId: artisanRole.id
//         },
//         {
//           userId: craftUser.id,
//           roleId: customerRole.id
//         },
//       ]);
//     }

//     await UserRole.create({
//       userId: customer.id,
//       roleId: customerRole.id
//     });
//     await UserRole.create({
//       userId: delivery.id,
//       roleId: customerRole.id
//     });
//     await UserRole.bulkCreate([{
//         userId: exhibitionOwner.id,
//         roleId: exhibitionOwnerRole.id
//       },
//       {
//         userId: exhibitionOwner.id,
//         roleId: customerRole.id
//       },
//     ]);

//     // ── 4. Create Artisan Profiles ────────────────────────────────────────
//     console.log('🎨 Creating artisan profiles...');

//     // Craftsman 1: Ahmad – Pottery & Ceramics
//     const profile1 = await ArtisanProfile.create({
//       userId: craftsman1.id,
//       bio: 'خبير في صناعة الفخار والخزف اليدوي بتقنيات تقليدية وفنية عالية. أقدم قطعاً فريدة تجمع بين الأصالة والجودة.',
//       bioEn: 'Expert in traditional and artistic pottery and ceramics. I offer unique pieces that combine authenticity and quality.',
//       experienceYears: 12,
//       primaryCategory: 'Pottery & Ceramics',
//       additionalCategories: ['Sculpture', 'Tile Making'],
//       isVerified: true,
//       trustedHands: true,
//       priceRange: '50-300',
//       specializations: ['Hand-thrown pottery', 'Glaze techniques', 'Kiln firing'],
//     });

//     // Craftsman 2: Salma – Woodworking
//     const profile2 = await ArtisanProfile.create({
//       userId: craftsman2.id,
//       bio: 'حرفي متخصص في الأعمال الخشبية الدقيقة، من الأثاث الكلاسيكي إلى التحف الفنية. استخدم أخشاب الزيتون والجوز المحلية.',
//       bioEn: 'Craftsman specializing in fine woodworking, from classic furniture to artistic pieces. I use local olive and walnut wood.',
//       experienceYears: 8,
//       primaryCategory: 'Woodworking',
//       additionalCategories: ['Furniture', 'Sculpture'],
//       isVerified: true,
//       trustedHands: false,
//       priceRange: '100-500',
//       specializations: ['Olive wood carving', 'Inlay work', 'Custom furniture'],
//     });

//     // Craftsman 3: Rami – Jewelry & Accessories
//     const profile3 = await ArtisanProfile.create({
//       userId: craftsman3.id,
//       bio: 'مصمم مجوهرات محترف، أعمل بالفضة والذهب والخرز التقليدي. أقدم تصاميم عصرية مستوحاة من التراث الفلسطيني.',
//       bioEn: 'Professional jewelry designer working with silver, gold, and traditional beads. I offer modern designs inspired by Palestinian heritage.',
//       experienceYears: 6,
//       primaryCategory: 'Jewelry & Accessories',
//       additionalCategories: ['Beadwork', 'Metal Smithing'],
//       isVerified: true,
//       trustedHands: false,
//       priceRange: '30-450',
//       specializations: ['Silver smithing', 'Bead weaving', 'Custom rings'],
//     });

//     // Craftsman 4: Fatima – Crochet & Knitting (standby)
//     const profile4 = await ArtisanProfile.create({
//       userId: craftsman4.id,
//       bio: 'أخصائية في الكروشيه والتريكو، أصنع قطعاً فريدة من الملابس والإكسسوارات والحُلى المنزلية. كل قطعة مصنوعة بعناية وحب.',
//       bioEn: 'Crochet and knitting specialist, creating unique clothing, accessories, and home decor. Each piece is made with care and love.',
//       experienceYears: 5,
//       primaryCategory: 'Crochet & Knitting',
//       additionalCategories: ['Accessories', 'Home Decor'],
//       isVerified: false,
//       trustedHands: false,
//       priceRange: '20-150',
//       specializations: ['Crochet garments', 'Amigurumi', 'Knitted blankets'],
//     });

//     // ── 5. Portfolio Items ────────────────────────────────────────────────
//     console.log('🖼️ Adding portfolio items...');

//     // Ahmad's portfolio (pottery)
//     await PortfolioItem.create({
//       artisanProfileId: profile1.id,
//       titleAr: 'مزهرية فخار مطعمة بالزجاج',
//       titleEn: 'Glass-inlaid Clay Vase',
//       descriptionAr: 'مزهرية فخار يدوية مطعمة بقطع زجاجية ملونة، تم حرقها في فرن تقليدي بدرجة حرارة عالية.',
//       descriptionEn: 'Handmade clay vase inlaid with colorful glass pieces, fired in a traditional kiln at high temperature.',
//       imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
//     });

//     await PortfolioItem.create({
//       artisanProfileId: profile1.id,
//       titleAr: 'طبق فخار بخزف مزخرف',
//       titleEn: 'Decorative Ceramic Plate',
//       descriptionAr: 'طبق خزفي مزخرف بنقوش فلسطينية تقليدية. مناسب للاستخدام اليومي أو للعرض.',
//       descriptionEn: 'Ceramic plate decorated with traditional Palestinian patterns. Suitable for daily use or display.',
//       imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
//     });

//     // Salma's portfolio (woodworking)
//     await PortfolioItem.create({
//       artisanProfileId: profile2.id,
//       titleAr: 'تحفة خشب زيتون منحوتة يدوياً',
//       titleEn: 'Hand-carved Olive Wood Sculpture',
//       descriptionAr: 'منحوتة فنية من خشب الزيتون المستخرج من أراضي فلسطين، تم تشكيلها يدوياً بأدوات تقليدية.',
//       descriptionEn: 'Artistic sculpture from olive wood sourced from Palestinian lands, hand-shaped using traditional tools.',
//       imageUrl: 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=500',
//     });

//     await PortfolioItem.create({
//       artisanProfileId: profile2.id,
//       titleAr: 'طاولة قهوة عثمانية من الجوز',
//       titleEn: 'Ottoman Walnut Coffee Table',
//       descriptionAr: 'طاولة قهوة مصممة على الطراز العثماني، مصنوعة من خشب الجوز الطبيعي مع تفاصيل دقيقة.',
//       descriptionEn: 'Coffee table designed in Ottoman style, made from natural walnut wood with fine details.',
//       imageUrl: 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=500',
//     });

//     // Rami's portfolio (jewelry)
//     await PortfolioItem.create({
//       artisanProfileId: profile3.id,
//       titleAr: 'عقد فضة بحجر عقيق طبيعي',
//       titleEn: 'Silver Necklace with Natural Agate',
//       descriptionAr: 'عقد من الفضة عيار 925 مع حجر عقيق طبيعي، تصميم عصري مستوحى من الجمال الطبيعي.',
//       descriptionEn: '925 silver necklace with natural agate stone, modern design inspired by natural beauty.',
//       imageUrl: 'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=500',
//     });

//     await PortfolioItem.create({
//       artisanProfileId: profile3.id,
//       titleAr: 'سوار خرز فلسطيني تقليدي',
//       titleEn: 'Traditional Palestinian Bead Bracelet',
//       descriptionAr: 'سوار مصنوع يدوياً من الخرز الملون بتصميم تقليدي يمثل التراث الفلسطيني.',
//       descriptionEn: 'Handmade bracelet from colorful beads with a traditional design representing Palestinian heritage.',
//       imageUrl: 'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=500',
//     });

//     // Fatima's portfolio (crochet)
//     await PortfolioItem.create({
//       artisanProfileId: profile4.id,
//       titleAr: 'بطانية كروشيه صوفية دافئة',
//       titleEn: 'Warm Crochet Wool Blanket',
//       descriptionAr: 'بطانية صوفية كروشيه مصنوعة يدوياً من صوف طبيعي، دافئة ومثالية لأيام الشتاء.',
//       descriptionEn: 'Handmade wool crochet blanket from natural wool, warm and perfect for winter days.',
//       imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
//     });

//     // ── 6. Reviews ──────────────────────────────────────────────────────────
//     console.log('⭐ Seeding reviews...');

//     // Reviews for Ahmad (craftsman1)
//     await Review.create({
//       artisanId: craftsman1.id,
//       customerId: customer.id,
//       orderId: null, // not linked to specific order
//       rating: 5,
//       commentAr: 'أفضل حرفي فخار في المنطقة! عمل رائع وجودة عالية جداً.',
//       commentEn: 'Best pottery artisan in the region! Excellent work and very high quality.',
//     });

//     await Review.create({
//       artisanId: craftsman1.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 4,
//       commentAr: 'جيد جداً، لكن كان يحتاج إلى وقت أطول قليلاً.',
//       commentEn: 'Very good, but took a bit longer than expected.',
//     });

//     // Reviews for Salma (craftsman2)
//     await Review.create({
//       artisanId: craftsman2.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 5,
//       commentAr: 'قطعة خشبية رائعة جداً، تفاصيل دقيقة وجودة ممتازة.',
//       commentEn: 'Amazing wooden piece, fine details and excellent quality.',
//     });

//     await Review.create({
//       artisanId: craftsman2.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 5,
//       commentAr: 'تعامل راقٍ جداً، أنصح به بشدة.',
//       commentEn: 'Very professional dealing, highly recommended.',
//     });

//     // Reviews for Rami (craftsman3)
//     await Review.create({
//       artisanId: craftsman3.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 4,
//       commentAr: 'تصميم جميل، لكن السعر مرتفع قليلاً.',
//       commentEn: 'Beautiful design, but a bit pricey.',
//     });

//     await Review.create({
//       artisanId: craftsman3.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 5,
//       commentAr: 'أفضل صائغ فضة في رام الله، عمل مذهل!',
//       commentEn: 'Best silversmith in Ramallah, amazing work!',
//     });

//     // Reviews for Fatima (craftsman4)
//     await Review.create({
//       artisanId: craftsman4.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 5,
//       commentAr: 'بطانية الكروشيه دافئة جداً، شكراً فاطمة!',
//       commentEn: 'The crochet blanket is so warm, thank you Fatima!',
//     });

//     await Review.create({
//       artisanId: craftsman4.id,
//       customerId: customer.id,
//       orderId: null,
//       rating: 4,
//       commentAr: 'جيد جداً، لكن التسليم تأخر قليلاً.',
//       commentEn: 'Very good, but delivery was a bit late.',
//     });

//     // ── Products ──────────────────────────────────────────────────────────────
//     console.log('🛍️  Seeding Products...');

//     const product1 = await Product.create({
//       titleAr: 'مزهرية فخار يدوية',
//       titleEn: 'Handcrafted Clay Vase',
//       description: 'Traditional Palestinian clay vase crafted with natural pottery techniques. Glazed with earthy olive-green tones.',
//       price: 120.00,
//       category: 'Pottery & Ceramics',
//       imageUrl: 'https://images.unsplash.com/photo-1578749556568-bc2c40e68b61?w=500',
//       craftsmanId: craftsman1.id,
//     });

//     const product2 = await Product.create({
//       titleAr: 'تحفة خشب زيتون',
//       titleEn: 'Olive Wood Sculpture',
//       description: 'Carved from authentic West Bank olive tree branches. Each piece is unique.',
//       price: 250.00,
//       category: 'Woodworking',
//       imageUrl: 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=500',
//       craftsmanId: craftsman2.id,
//     });

//     const product3 = await Product.create({
//       titleAr: 'عقد خرز تقليدي',
//       titleEn: 'Traditional Beaded Necklace',
//       description: 'Handmade beaded necklace with Palestinian geometric patterns in blue and white.',
//       price: 85.00,
//       category: 'Jewelry & Accessories',
//       imageUrl: 'https://images.unsplash.com/photo-1515562141207-7a88fb7ce338?w=500',
//       craftsmanId: craftsman3.id,
//     });

//     // ── Exhibitions ──────────────────────────────────────────────────────────
//     console.log('🎪 Seeding Exhibitions...');

//     const exhibition1 = await Exhibition.create({
//       name: 'Heritage & Craft Expo 2026',
//       description: 'Annual fair bringing together top traditional artisans from across Palestine. Celebrate the rich heritage of Palestinian handicrafts with pottery, weaving, woodwork, and more.',
//       location: 'Bethlehem Cultural Hall',
//       startDate: new Date('2026-08-10'),
//       endDate: new Date('2026-08-15'),
//       ownerId: exhibitionOwner.id,
//       capacity: 3,
//       categoryCapacities: {
//         'Pottery & Ceramics': 2,
//         'Jewelry & Accessories': 1
//       },
//       status: 'upcoming',
//       boothLayout: [{
//           id: 'A1',
//           price: 25.00,
//           description: 'Main hall corner — highest foot traffic'
//         },
//         {
//           id: 'A2',
//           price: 25.00,
//           description: 'Main hall center'
//         },
//         {
//           id: 'B1',
//           price: 20.00,
//           description: 'Side wing — medium traffic'
//         },
//         {
//           id: 'B2',
//           price: 20.00,
//           description: 'Side wing'
//         },
//         {
//           id: 'C1',
//           price: 15.00,
//           description: 'Outdoor area'
//         },
//       ],
//       isFull: false,
//     });

//     const exhibition2 = await Exhibition.create({
//       name: 'Jerusalem Artisan Market 2026',
//       description: 'Exclusive artisan market in the heart of Jerusalem. Limited booths for a curated experience. Features Palestinian embroidery, ceramics, and olive wood works.',
//       location: 'Jerusalem Arts Center, Old City',
//       startDate: new Date('2026-09-05'),
//       endDate: new Date('2026-09-07'),
//       ownerId: exhibitionOwner.id,
//       capacity: 2,
//       status: 'upcoming',
//       boothLayout: [{
//           id: 'P1',
//           price: 35.00,
//           description: 'Premium center booth'
//         },
//         {
//           id: 'P2',
//           price: 30.00,
//           description: 'Corner booth'
//         },
//       ],
//       isFull: true,
//     });

//     const exhibition3 = await Exhibition.create({
//       name: 'Nablus Summer Craft Fair',
//       description: 'Showcasing the finest crafts from the Nablus region. Pottery, soap, and traditional Palestinian food products.',
//       location: 'Nablus City Park',
//       startDate: new Date('2026-07-20'),
//       endDate: new Date('2026-07-30'),
//       ownerId: exhibitionOwner.id,
//       capacity: 10,
//       status: 'active',
//       boothLayout: [],
//       isFull: false,
//     });

//     // ── Exhibition Craftsman Registrations ──────────────────────────────────
//     console.log('📝 Seeding Exhibition Registrations...');

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition1.id,
//       craftsmanId: craftsman1.id,
//       craftCategory: 'Pottery & Ceramics',
//       boothId: 'A1',
//       boothPrice: 25.00,
//       hasPaid: true,
//       paymentReference: 'TXN-88110001',
//       status: 'confirmed',
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition1.id,
//       craftsmanId: craftsman2.id,
//       craftCategory: 'Woodworking',
//       boothId: 'A2',
//       boothPrice: 25.00,
//       hasPaid: true,
//       paymentReference: 'TXN-88110002',
//       status: 'confirmed',
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition1.id,
//       craftsmanId: craftsman3.id,
//       craftCategory: 'Jewelry & Accessories',
//       boothId: null,
//       boothPrice: null,
//       hasPaid: false,
//       status: 'standby',
//       standbyRank: 1,
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition2.id,
//       craftsmanId: craftsman1.id,
//       craftCategory: 'Pottery & Ceramics',
//       boothId: 'P1',
//       boothPrice: 35.00,
//       hasPaid: true,
//       paymentReference: 'TXN-77220001',
//       status: 'confirmed',
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition2.id,
//       craftsmanId: craftsman2.id,
//       craftCategory: 'Woodworking',
//       boothId: 'P2',
//       boothPrice: 30.00,
//       hasPaid: true,
//       paymentReference: 'TXN-77220002',
//       status: 'confirmed',
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition2.id,
//       craftsmanId: craftsman4.id,
//       craftCategory: 'Jewelry & Accessories',
//       boothId: null,
//       boothPrice: null,
//       hasPaid: false,
//       status: 'standby',
//       standbyRank: 1,
//     });

//     await ExhibitionCraftsman.create({
//       exhibitionId: exhibition3.id,
//       craftsmanId: craftsman1.id,
//       craftCategory: 'Pottery & Ceramics',
//       boothId: null,
//       boothPrice: null,
//       hasPaid: false,
//       status: 'confirmed',
//     });

//     // ── Orders ───────────────────────────────────────────────────────────────
//     console.log('📦 Seeding Orders...');

//     await Order.create({
//       customerId: customer.id,
//       craftsmanId: craftsman1.id,
//       productId: product1.id,
//       totalAmount: 120.00,
//       status: 'pending',
//       shippingAddress: 'Old City, Jerusalem',
//     });

//     await Order.create({
//       customerId: customer.id,
//       craftsmanId: craftsman2.id,
//       productId: product2.id,
//       totalAmount: 250.00,
//       status: 'processing',
//       shippingAddress: 'Ramallah, West Bank',
//     });

//     await Order.create({
//       customerId: customer.id,
//       craftsmanId: craftsman1.id,
//       productId: product1.id,
//       totalAmount: 120.00,
//       status: 'completed',
//       shippingAddress: 'Old City, Jerusalem',
//     });

//     await Order.create({
//       customerId: customer.id,
//       craftsmanId: craftsman2.id,
//       productId: product2.id,
//       totalAmount: 250.00,
//       status: 'completed',
//       shippingAddress: 'Ramallah, West Bank',
//     });

//     // ── Chats & Messages ────────────────────────────────────────────────
//     console.log('💬 Seeding Chats & Messages...');

//     const chat = await Chat.create({
//       customerId: customer.id,
//       craftsmanId: craftsman1.id,
//       lastMessage: 'Hello, is this clay vase available for custom color requests?',
//     });

//     await Message.create({
//       chatId: chat.id,
//       senderId: customer.id,
//       content: 'Hello, is this clay vase available for custom color requests?',
//     });

//     await Message.create({
//       chatId: chat.id,
//       senderId: craftsman1.id,
//       content: 'Welcome! Yes, I can customize the glaze color for you. What color do you have in mind?',
//     });

//     // ── User Interactions ───────────────────────────────────────────────
//     console.log('👁️  Seeding User Interactions...');

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product1.id,
//       interactionType: 'view',
//       score: 1,
//     });

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product2.id,
//       interactionType: 'view',
//       score: 1,
//     });

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product1.id,
//       interactionType: 'like',
//       score: 2,
//     });

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product1.id,
//       interactionType: 'view',
//       score: 1,
//     });

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product1.id,
//       interactionType: 'view',
//       score: 1,
//     });

//     await UserInteraction.create({
//       userId: customer.id,
//       productId: product1.id,
//       interactionType: 'like',
//       score: 2,
//     });

//     // ── Done ─────────────────────────────────────────────────────────────────
//     console.log('\n✅ ALL TABLES SEEDED SUCCESSFULLY!');
//     console.log('\n─────────────────────────────────────────────────────────────');
//     console.log('  Test Credentials (Password: 123456)');
//     console.log('─────────────────────────────────────────────────────────────');
//     console.log('  Craftsman 1:      craftsman@craftgo.com   (Ahmad)  → roles: customer, artisan');
//     console.log('  Craftsman 2:      salma@craftgo.com       (Salma)  → roles: customer, artisan');
//     console.log('  Craftsman 3:      rami@craftgo.com        (Rami)   → roles: customer, artisan');
//     console.log('  Craftsman 4:      fatima@craftgo.com      (Fatima) → roles: customer, artisan');
//     console.log('  Customer:         customer@craftgo.com              → roles: customer');
//     console.log('  Exhibition Owner: exhibition@craftgo.com            → roles: customer, exhibition_owner');
//     console.log('  Admin:            admin@craftgo.com                 → roles: customer, admin');
//     console.log('─────────────────────────────────────────────────────────────');
//     console.log('\n  Artisan Profiles:');
//     console.log('  • Ahmad:   Pottery & Ceramics (verified, trusted)');
//     console.log('  • Salma:   Woodworking (verified)');
//     console.log('  • Rami:    Jewelry & Accessories (verified)');
//     console.log('  • Fatima:  Crochet & Knitting (pending verification)');
//     console.log('\n  Portfolio Items: 2 per artisan (total 8)');
//     console.log('  Reviews: 8 reviews across all artisans');
//     console.log('─────────────────────────────────────────────────────────────');
//     console.log('\n  Exhibition Test Scenarios:');
//     console.log('  • Exhibition 1 (Heritage Expo): 2/3 full, craftsman3 on standby');
//     console.log('  • Exhibition 2 (Jerusalem Market): 2/2 FULL, fatima on standby');
//     console.log('    → Log in as craftsman1, report absence on Exhibition 2');
//     console.log('      → Fatima auto-promotes to confirmed!');
//     console.log('  • Exhibition 3 (Nablus Fair): active, craftsman1 attending');
//     console.log('─────────────────────────────────────────────────────────────\n');

//     process.exit(0);
//   } catch (error) {
//     console.error('❌ Error during database seed:', error);
//     process.exit(1);
//   }
// }

// seedDatabase();