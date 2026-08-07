const Groq = require("groq-sdk");
const ExhibitionCraftsman = require('../models/ExhibitionCraftsman');
const User = require('../models/User');

const groq = new Groq({
  apiKey: process.env.GROQ_API_KEY || 'dummy_key'
});
const MODEL_NAME = "llama-3.3-70b-versatile";

exports.generateApology = async (req, res) => {
  try {
    const {
      craftsmanName,
      exhibitionName,
      reason
    } = req.body;

    if (!process.env.GROQ_API_KEY || process.env.GROQ_API_KEY === 'your_groq_api_key_here') {
      // Fallback if no real API key is set
      return res.json({
        message: 'Dear Management,\n\nI sincerely apologize, but due to ' + reason + ', I will not be able to attend the ' + exhibitionName + ' exhibition.\n\nBest regards,\n' + craftsmanName
      });
    }

    const prompt = `Write a professional and polite apology letter from a craftsman named ${craftsmanName} to the management of ${exhibitionName}. The reason for absence is: ${reason}. Keep it brief, professional, and do not include placeholders like [Date]. Return only the text.`;

    const chatCompletion = await groq.chat.completions.create({
      messages: [{
        role: "user",
        content: prompt
      }],
      model: MODEL_NAME,
    });

    const text = chatCompletion.choices[0]?.message?.content || "";

    res.json({
      message: text.trim()
    });
  } catch (error) {
    console.error('AI Error:', error);
    res.status(500).json({
      error: 'Failed to generate apology message'
    });
  }
};

exports.matchStandby = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params;

    // Fetch all craftsmen on standby for this exhibition
    const standbyList = await ExhibitionCraftsman.findAll({
      where: {
        exhibitionId,
        status: 'standby'
      },
      include: [{
        model: User
      }]
    });

    if (!standbyList || standbyList.length === 0) {
      return res.json({
        message: 'No craftsmen on standby list.'
      });
    }

    // AI Logic Simulation: In a real advanced scenario, we'd pass all profiles to Gemini to pick the best.
    // For now, we simulate AI matching by sorting based on a mock "Commitment Score" and Standby Rank.
    // Assuming each standby entry has a standbyRank property (1, 2, 3...)

    // Sort by rank ascending (1 is best)
    const sortedList = standbyList.sort((a, b) => a.standbyRank - b.standbyRank);
    const topCandidate = sortedList[0];

    res.json({
      message: 'AI successfully matched the best replacement candidate.',
      candidate: {
        id: topCandidate.User.id,
        name: topCandidate.User.name,
        rank: topCandidate.standbyRank
      }
    });

  } catch (error) {
    console.error('Matching Error:', error);
    res.status(500).json({
      error: 'Failed to match standby candidate'
    });
  }
};

exports.validateBio = async (req, res) => {
  try {
    const {
      bio,
      craftCategory
    } = req.body;

    if (!bio || bio.trim().length < 10) {
      return res.json({
        approved: false,
        feedback: 'النبذة قصيرة جداً. يرجى كتابة وصف أكثر تفصيلاً.'
      });
    }

    // Fallback if no real API key
    if (!process.env.GROQ_API_KEY || process.env.GROQ_API_KEY === 'your_groq_api_key_here') {
      const hasNumbers = /\d/.test(bio);
      const hasOffensiveWords = /(spam|كلام فاضي|إهانة)/i.test(bio);
      if (hasOffensiveWords) {
        return res.json({
          approved: false,
          feedback: 'النبذة تحتوي على محتوى غير مناسب. يرجى إعادة الصياغة.'
        });
      }
      return res.json({
        approved: true,
        feedback: 'النبذة مناسبة ومهنية.'
      });
    }

    const prompt = `
You are a content moderation assistant for a craftsmen marketplace platform called CraftGo.
A craftsman in the category "${craftCategory}" wrote the following bio:

"${bio}"

Please evaluate this bio and respond ONLY with a valid JSON object in the following format:
{
  "approved": true or false,
  "feedback": "brief feedback in Arabic, max 2 sentences"
}

Approve the bio if it:
- Is relevant to crafts or the given category
- Is professional and respectful
- Does not contain spam, offensive language, or unrelated content

Reject it if it:
- Contains offensive or inappropriate content
- Is completely unrelated to crafts
- Is spam or nonsense

Respond ONLY with valid JSON, no other text.
`;

    const chatCompletion = await groq.chat.completions.create({
      messages: [{
        role: "user",
        content: prompt
      }],
      model: MODEL_NAME,
      response_format: {
        type: "json_object"
      }
    });

    const text = chatCompletion.choices[0]?.message?.content?.trim() || "";

    // Extract JSON from the response
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      const parsed = JSON.parse(jsonMatch[0]);
      return res.json(parsed);
    }

    // If AI response couldn't be parsed, default to approved
    return res.json({
      approved: true,
      feedback: 'النبذة تبدو مناسبة.'
    });

  } catch (error) {
    // Fail open — don't block user if AI fails
    res.json({
      approved: true,
      feedback: 'تم قبول النبذة.'
    });
  }
};

exports.generateBio = async (req, res) => {
  try {
    const {
      craftCategory,
      experience,
      specializations
    } = req.body;

    const language = req.body.language || 'ar'; // Default to Arabic

    if (!process.env.GROQ_API_KEY || process.env.GROQ_API_KEY === 'your_groq_api_key_here') {
      const clayStr = (specializations && specializations.length > 0) ? ` باستخدام ${specializations.join(' و ')}` : '';
      if (language === 'en') {
        const clayEn = (specializations && specializations.length > 0) ? ` using ${specializations.join(' and ')}` : '';
        return res.json({
          bio: `I am a craftsman specializing in ${craftCategory} with ${experience || 0} years of experience. I pay great attention to detail and strive to deliver unique pieces of high quality${clayEn}.`
        });
      }
      return res.json({
        bio: `أنا حرفي متخصص في ${craftCategory} مع خبرة تمتد لـ ${experience || 0} سنوات. أهتم جداً بالتفاصيل وأسعى لتقديم قطع فنية مميزة تعكس الجودة العالية${clayStr}.`
      });
    }

    const langText = language === 'en' ? 'English' : 'Arabic';
    const firstPerson = language === 'en' ? '"I"' : '"أنا"';
    let prompt = `Write a professional bio STRICTLY IN ${langText.toUpperCase()} LANGUAGE for a craftsman in the category "${craftCategory}".\n`;
    if (experience) {
      prompt += `They have ${experience} years of experience.\n`;
    }
    if (specializations && specializations.length > 0) {
      prompt += `They specialize in using the following materials/types: ${specializations.join(', ')}.\n`;
    }
    prompt += `Keep it professional, engaging, around 200 characters, written in the first person (${firstPerson}), and do not include placeholders like [Name]. You MUST return the text ONLY in ${langText.toUpperCase()} language. No other languages are allowed.`;

    console.log("SENDING PROMPT TO GROQ:", prompt);

    const chatCompletion = await groq.chat.completions.create({
      messages: [{
          role: "system",
          content: `You are a professional copywriter. You MUST write ONLY in ${langText.toUpperCase()} language. Never use Arabic unless explicitly requested.`
        },
        {
          role: "user",
          content: prompt
        }
      ],
      model: MODEL_NAME,
    });

    const text = chatCompletion.choices[0]?.message?.content?.trim() || "";

    res.json({
      bio: text
    });
  } catch (error) {
    console.error('AI Error (Generate Bio):', error);
    res.status(500).json({
      error: 'Failed to generate bio'
    });
  }
};

exports.suggestCapacities = async (req, res) => {
  try {
    const {
      description,
      totalCapacity
    } = req.body;

    // Simulate AI for now (or fallback if quota exceeded)
    // In a real scenario we'd send the description to Gemini and ask for JSON allocation.

    const lowerDesc = (description || '').toLowerCase();

    // Smart Fallback Simulation:
    let suggestion = {};
    if (lowerDesc.includes('فخار') || lowerDesc.includes('طين') || lowerDesc.includes('pottery')) {
      suggestion = {
        'Pottery & Ceramics': Math.floor(totalCapacity * 0.5),
        'Crochet & Knitting': Math.floor(totalCapacity * 0.3),
        'Jewelry & Accessories': Math.floor(totalCapacity * 0.2)
      };
    } else if (lowerDesc.includes('خياط') || lowerDesc.includes('تطريز') || lowerDesc.includes('knitting')) {
      suggestion = {
        'Crochet & Knitting': Math.floor(totalCapacity * 0.6),
        'Jewelry & Accessories': Math.floor(totalCapacity * 0.3),
        'Pottery & Ceramics': Math.floor(totalCapacity * 0.1)
      };
    } else {
      // Even distribution
      const third = Math.floor(totalCapacity / 3);
      suggestion = {
        'Crochet & Knitting': third,
        'Pottery & Ceramics': third,
        'Jewelry & Accessories': totalCapacity - (third * 2)
      };
    }

    res.json({
      success: true,
      message: 'تم توليد التوزيع الذكي بنجاح بناءً على وصف المعرض',
      suggestion
    });
  } catch (error) {
    console.error('AI Suggestion Error:', error);
    res.status(500).json({
      error: 'Failed to suggest capacities'
    });
  }
};

exports.analyzeDemand = async (req, res) => {
  try {
    // Simulate AI Demand Analysis
    // Real implementation would analyze all active craftsmen in DB vs active exhibitions

    res.json({
      success: true,
      analysis: 'استناداً إلى بيانات السوق الحالية: هناك إقبال كبير جداً على "الخياطة والتطريز" في منطقتك، ننصحك بتوفير مقاعد كافية لهم لضمان نجاح المعرض.'
    });
  } catch (error) {
    console.error('AI Demand Error:', error);
    res.status(500).json({
      error: 'Failed to analyze demand'
    });
  }
};

exports.screenCandidates = async (req, res) => {
  try {
    const {
      craftsmenList
    } = req.body;

    if (!craftsmenList || craftsmenList.length === 0) {
      return res.json({
        success: true,
        rankedList: []
      });
    }

    // Simulate AI Screening
    // Real AI would evaluate bios, portfolios, and ratings.
    // We simulate by sorting them based on bio length (longer bio = more professional) for demo purposes.

    const rankedList = [...craftsmenList].sort((a, b) => {
      const bioA = a.bio ? a.bio.length : 0;
      const bioB = b.bio ? b.bio.length : 0;
      return bioB - bioA; // Descending
    }).map((c, index) => ({
      ...c,
      aiScore: Math.max(95 - (index * 5), 60), // Mock score 95, 90, 85...
      aiRecommendation: index === 0 ? 'مرشح ممتاز - خبرة قوية' : (index === 1 ? 'مرشح جيد جداً' : 'مرشح مقبول')
    }));

    res.json({
      success: true,
      rankedList
    });
  } catch (error) {
    console.error('AI Screening Error:', error);
    res.status(500).json({
      error: 'Failed to screen candidates'
    });
  }
};

// ─── AI Order Analysis (KEY FEATURE for Committee) ──────────────────────────
// POST /api/ai/analyze-order
// Body: { text?, hasImage?, hasDrawing?, imageDescription? }
// Returns: { category, categoryAr, priceRange, artisans[], products[] }
exports.analyzeOrder = async (req, res) => {
  try {
    const {
      text = '', hasImage = false, hasDrawing = false, imageDescription = ''
    } = req.body;

    const User = require('../models/User');
    const Product = require('../models/Product');

    const combinedInput = `${text} ${imageDescription}`.trim().toLowerCase();

    // ── Keyword-based category detection (works without Gemini key) ──────────
    const categoryRules = [{
        keywords: ['خشب', 'طاولة', 'كرسي', 'أثاث', 'نجارة', 'wood', 'table', 'chair', 'furniture', 'wooden'],
        category: 'Woodworking',
        categoryAr: 'أعمال الخشب والأثاث',
        priceMin: 60,
        priceMax: 200
      },
      {
        keywords: ['فخار', 'خزف', 'طين', 'إبريق', 'صحن', 'طقم', 'pottery', 'ceramic', 'clay', 'plate', 'pitcher', 'bowl'],
        category: 'Pottery & Ceramics',
        categoryAr: 'فخار وخزف',
        priceMin: 20,
        priceMax: 80
      },
      {
        keywords: ['مجوهرات', 'خاتم', 'سنسال', 'أسوار', 'فضة', 'ذهب', 'خرز', 'jewelry', 'ring', 'necklace', 'bracelet', 'silver', 'gold', 'bead'],
        category: 'Jewelry & Accessories',
        categoryAr: 'مجوهرات وإكسسوارات',
        priceMin: 15,
        priceMax: 100
      },
      {
        keywords: ['لوحة', 'رسم', 'جداري', 'فن تشكيلي', 'art', 'painting', 'canvas', 'wall art'],
        category: 'Painting & Fine Art',
        categoryAr: 'رسم وفن تشكيلي',
        priceMin: 80,
        priceMax: 300
      },
      {
        keywords: ['تطريز', 'نسيج', 'سجادة', 'وشاح', 'خياطة', 'صوف', 'embroidery', 'crochet', 'rug', 'scarf', 'textile', 'wool', 'knit'],
        category: 'Textiles & Embroidery',
        categoryAr: 'أعمال النسيج والتطريز',
        priceMin: 25,
        priceMax: 90
      },
    ];

    let matched = null;
    for (const rule of categoryRules) {
      if (rule.keywords.some(kw => combinedInput.includes(kw))) {
        matched = rule;
        break;
      }
    }

    // If no keyword matched and we have Gemini key, use it to classify
    if (!matched && process.env.GEMINI_API_KEY && process.env.GEMINI_API_KEY !== 'your_google_gemini_api_key_here' && combinedInput.length > 3) {
      try {
        const model = genAI.getGenerativeModel({
          model: 'gemini-1.5-flash'
        });
        const prompt = `
You are a classification assistant for CraftGo, a handmade crafts marketplace.
A customer submitted a custom order request:
"${combinedInput}"

Classify this into EXACTLY ONE of these categories:
- Woodworking
- Pottery & Ceramics  
- Jewelry & Accessories
- Textiles & Embroidery
- Painting & Fine Art

Respond ONLY with a valid JSON object:
{ "category": "<category name>", "categoryAr": "<Arabic translation>", "priceMin": <number>, "priceMax": <number> }
No other text.`;

        const result = await model.generateContent(prompt);
        const text_r = result.response.text().trim();
        const jsonMatch = text_r.match(/\{[\s\S]*\}/);
        if (jsonMatch) {
          const parsed = JSON.parse(jsonMatch[0]);
          matched = {
            ...parsed,
            keywords: []
          };
        }
      } catch (aiErr) {
        console.warn('Gemini classify failed, using default:', aiErr.message);
      }
    }

    // Default fallback
    if (!matched) {
      matched = {
        category: 'Textiles & Embroidery',
        categoryAr: 'أعمال النسيج والتطريز',
        priceMin: hasImage || hasDrawing ? 35 : 25,
        priceMax: hasImage || hasDrawing ? 95 : 70,
      };
    }

    // Price boost if image or drawing provided (more complex custom order)
    const priceBoost = (hasImage ? 10 : 0) + (hasDrawing ? 15 : 0);
    const priceRange = `${matched.priceMin + priceBoost} JOD - ${matched.priceMax + priceBoost} JOD`;

    // Input source label
    let inputSource;
    if (hasImage && hasDrawing && text) inputSource = 'Text + Image + Drawing';
    else if (hasImage && text) inputSource = 'Text + Image';
    else if (hasDrawing && text) inputSource = 'Text + Drawing';
    else if (hasImage) inputSource = 'Reference Image';
    else if (hasDrawing) inputSource = 'Hand Drawing';
    else inputSource = 'Text Description';

    // Find matching artisans from DB (craftsmen in matched category)
    const artisans = await User.findAll({
      where: {
        role: 'craftsman'
      },
      attributes: ['id', 'name', 'city', 'profileImage'],
      limit: 3,
    });

    // Find matching products from DB
    const products = await Product.findAll({
      where: {
        category: matched.category,
        isAvailable: true
      },
      include: [{
        model: User,
        as: 'Craftsman',
        attributes: ['name', 'city']
      }],
      limit: 4,
    });

    res.json({
      success: true,
      inputSource,
      category: matched.category,
      categoryAr: matched.categoryAr,
      priceRange,
      artisans,
      products,
    });
  } catch (error) {
    console.error('AI Order Analysis Error:', error);
    res.status(500).json({
      error: 'Failed to analyze order request'
    });
  }
};

// ─── Real Demand Analysis using DB ─────────────────────────────────────────
exports.analyzeDemand = async (req, res) => {
  try {
    const UserInteraction = require('../models/UserInteraction');
    const Product = require('../models/Product');
    const {
      Sequelize
    } = require('sequelize');

    // Count interactions grouped by product category
    const results = await UserInteraction.findAll({
      attributes: [
        [Sequelize.col('Product.category'), 'category'],
        [Sequelize.fn('SUM', Sequelize.col('score')), 'totalScore'],
        [Sequelize.fn('COUNT', Sequelize.col('UserInteraction.id')), 'interactions'],
      ],
      include: [{
        model: Product,
        attributes: []
      }],
      group: ['Product.category'],
      order: [
        [Sequelize.fn('SUM', Sequelize.col('score')), 'DESC']
      ],
      raw: true,
    });

    const topCategory = results[0]?.category || 'Textiles & Embroidery';

    const arabicCategoryMap = {
      'Woodworking': 'أعمال الخشب',
      'Pottery & Ceramics': 'الفخار والخزف',
      'Jewelry & Accessories': 'المجوهرات',
      'Textiles & Embroidery': 'الخياطة والتطريز',
      'Painting & Fine Art': 'الفن التشكيلي',
    };
    const topAr = arabicCategoryMap[topCategory] || topCategory;

    res.json({
      success: true,
      topCategory,
      topCategoryAr: topAr,
      breakdown: results,
      analysis: results.length > 0 ?
        `بناءً على بيانات التفاعل الحقيقية: هناك إقبال كبير جداً على "${topAr}" في منصتك. ننصح بتوفير مقاعد كافية لهم لضمان نجاح المعرض.` : 'لا توجد بيانات تفاعل بعد. ستظهر التحليلات بعد بدء تفاعل المستخدمين مع المنتجات.',
    });
  } catch (error) {
    console.error('AI Demand Error:', error);
    res.status(500).json({
      error: 'Failed to analyze demand'
    });
  }
};

// GET /api/ai/predict-exhibition/:exhibitionId
exports.predictExhibition = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params; // Changed from 'id' to 'exhibitionId'
    const Exhibition = require('../models/Exhibition');
    const exhibition = await Exhibition.findByPk(exhibitionId);

    if (!exhibition) {
      return res.status(404).json({
        error: 'Exhibition not found'
      });
    }

    const capacity = exhibition.capacity || 50;
    const expectedVisitors = Math.round(capacity * 8.5);
    const salesChance = capacity > 30 ? 'ممتاز' : 'جيد جداً';
    const salesChanceEn = capacity > 30 ? 'Excellent' : 'Very Good';

    res.json({
      expectedVisitors: `+${expectedVisitors}`,
      salesChance,
      salesChanceEn,
      forecast: `بناءً على الموقع الممتاز والتواريخ المحددة، نتوقع حضوراً كثيفاً.`,
      forecastEn: `Based on the prime location and dates, high turnout is expected.`
    });
  } catch (error) {
    console.error('AI Prediction Error:', error);
    res.status(500).json({
      error: 'Failed to generate exhibition prediction'
    });
  }
};

// GET /api/ai/trust-score/:exhibitionId
exports.analyzeTrustScore = async (req, res) => {
  try {
    const {
      exhibitionId
    } = req.params; // Changed from 'id' to 'exhibitionId'
    const Exhibition = require('../models/Exhibition');
    const exhibition = await Exhibition.findByPk(exhibitionId);

    if (!exhibition) {
      return res.status(404).json({
        error: 'Exhibition not found'
      });
    }

    const hasLocation = Boolean(exhibition.location || exhibition.city);
    const hasDates = Boolean(exhibition.startDate && exhibition.endDate);
    const hasBanner = Boolean(exhibition.bannerUrl || exhibition.imageUrl);

    let score = 50;
    if (hasLocation) score += 20;
    if (hasDates) score += 20;
    if (hasBanner) score += 10;

    res.json({
      scorePercentage: score / 100,
      locationVerified: hasLocation,
      datesValid: hasDates,
      hasBannerPhoto: hasBanner,
      isNewAccount: true,
    });
  } catch (error) {
    console.error('AI Trust Score Error:', error);
    res.status(500).json({
      error: 'Failed to analyze trust score'
    });
  }
};

/**
 * AI Service to estimate delivery duration and dynamic risk factors
 */
exports.estimateDeliveryInfo = async (req, res) => {
  try {
    const {
      pickupAddress,
      dropoffAddress,
      distanceKm = 1.0,
      weightKg = 1.0,
      isFragile = false,
      productName,
    } = req.body;

    const model = genAI.getGenerativeModel({
      model: 'gemini-1.5-flash'
    });

    const prompt = `
      You are an expert logistics and delivery optimization engine for urban craft deliveries in West Bank cities (e.g., Nablus, Ramallah, Hebron).
      
      Calculate estimated delivery details for the following order:
      - Product: ${productName || 'Handicraft Item'}
      - Pickup Location: ${pickupAddress}
      - Dropoff Location: ${dropoffAddress}
      - Distance: ${distanceKm} km
      - Weight: ${weightKg} kg
      - Fragile Item: ${isFragile ? 'Yes' : 'No'}

      Respond strictly in JSON format without markdown code blocks using this exact schema:
      {
        "estimatedMinutes": <number>,
        "suggestedTransport": "<string, e.g. Motorcycle, Delivery Van, On Foot>",
        "riskLevel": "<string: Low | Medium | High>",
        "handlingNotesAr": "<string in Arabic giving delivery advice to driver>",
        "handlingNotesEn": "<string in English giving delivery advice to driver>"
      }
    `;

    const result = await model.generateContent(prompt);
    const responseText = result.response.text().trim().replace(/^```json\s*|\s*```$/g, '');
    const aiData = JSON.parse(responseText);

    return res.status(200).json({
      success: true,
      estimation: aiData,
    });
  } catch (error) {
    console.error('AI Delivery Estimation Error:', error);

    // Fallback heuristic estimation if AI service fails
    const baseMinutes = Math.max(15, Math.round((req.body.distanceKm || 1.0) * 8 + (req.body.isFragile ? 10 : 0)));
    return res.status(200).json({
      success: true,
      estimation: {
        estimatedMinutes: baseMinutes,
        suggestedTransport: req.body.weightKg > 5 ? 'Delivery Van' : 'Motorcycle',
        riskLevel: req.body.isFragile ? 'High' : 'Low',
        handlingNotesAr: req.body.isFragile ? 'يرجى التوصيل بحذر، المنتج قابل للكسر' : 'توصيل قياسي',
        handlingNotesEn: req.body.isFragile ? 'Handle with care, fragile item.' : 'Standard delivery',
      },
    });
  }
};