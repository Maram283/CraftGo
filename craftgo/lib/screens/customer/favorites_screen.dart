import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import '../exhibitions/craftsman_public_profile_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// FavoritesScreen — المفضلة
// ─────────────────────────────────────────────────────────────────────────────

class FavoritesScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const FavoritesScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock Products (Can be integrated similarly if backend supports product favorites)
  final List<Map<String, dynamic>> _products = [];

  // Theme colors
  Color get bg => widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface => widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white60 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);
  Color get accent => widget.isDarkMode ? const Color(0xFFD4A017) : const Color(0xFF0D1B33);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _removeProduct(int index) {
    setState(() {
      _products.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(widget.isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios, color: text, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('المفضلة', 'My Favorites'),
            style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: dim,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [
              Tab(text: t('الحرفيين', 'Craftsmen')),
              Tab(text: t('المنتجات', 'Products')),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildCraftsmenList(),
            _buildProductsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCraftsmenList() {
    final appState = context.watch<AppState>();
    final craftsmen = appState.starredArtisans;

    if (craftsmen.isEmpty) {
      return _buildEmptyState(t('لا يوجد حرفيين مفضلين حالياً', 'No favorite craftsmen yet.'));
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: craftsmen.length,
      itemBuilder: (context, index) {
        final c = craftsmen[index];
        final name = widget.isArabic
            ? (c['nameAr'] ?? c['name'] ?? '')
            : (c['nameEn'] ?? c['name'] ?? '');
        final category = widget.isArabic
            ? (c['categoryAr'] ?? c['craft'] ?? 'حرفي')
            : (c['categoryEn'] ?? c['craftEn'] ?? 'Artisan');
        final rating = (c['rating'] is num) ? (c['rating'] as num).toDouble() : 5.0;
        final jobs = c['jobs'] ?? c['experienceYears'] ?? 0;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CraftsmanPublicProfileScreen(
                  artisan: c,
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  showFavoriteButton: true,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: accent.withValues(alpha: 0.15),
                  child: Icon(Icons.person, color: accent, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text(
                        category,
                        style: GoogleFonts.cairo(color: dim, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '$rating',
                            style: GoogleFonts.cairo(color: text, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '($jobs ${t('خبرة', 'exp')})',
                            style: GoogleFonts.cairo(color: dim, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.favorite, color: Colors.redAccent),
                  onPressed: () {
                    context.read<AppState>().toggleStarredArtisan(c);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductsList() {
    if (_products.isEmpty) {
      return _buildEmptyState(t('لا يوجد منتجات مفضلة حالياً', 'No favorite products yet.'));
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final p = _products[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.shopping_bag_outlined, color: accent, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(p['nameAr'], p['nameEn']),
                      style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      t('صنع بواسطة ${p['craftsman']}', 'By ${p['craftsman']}'),
                      style: GoogleFonts.cairo(color: dim, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${p['price']} JD',
                          style: GoogleFonts.cairo(color: const Color(0xFF4CAF50), fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 12),
                            const SizedBox(width: 4),
                            Text('${p['rating']}', style: GoogleFonts.cairo(color: dim, fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.favorite, color: Colors.redAccent),
                onPressed: () => _removeProduct(index),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: border,
            ),
            child: Icon(Icons.favorite_border, size: 60, color: dim),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(color: dim, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
