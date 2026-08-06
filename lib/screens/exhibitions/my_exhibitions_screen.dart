import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import 'exhibition_detail_screen.dart';
import 'exhibition_capacity_screen.dart';
import 'exhibition_add_screen.dart';

class MyExhibitionsScreen extends StatefulWidget {
  const MyExhibitionsScreen({super.key});

  @override
  State<MyExhibitionsScreen> createState() => _MyExhibitionsScreenState();
}

class _MyExhibitionsScreenState extends State<MyExhibitionsScreen> {
  // ── Now a mutable list that lives in the state ────────────────────
  List<Map<String, dynamic>> _exhibitions = [];

  int _selectedTabIndex = 0;
  String _searchQuery = '';
  final bool _isGeneratingAI = false;

  // ── Initial example data ───────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _exhibitions = [
      {
        'id': '1',
        'name': 'أسبوع الحرف اليدوية بعمّان',
        'nameEn': 'Amman Handmade Week',
        'status': 'Active',
        'type': 'Public',
        'location': 'عمّان',
        'locationEn': 'Amman',
        'startDate': '2026-07-01',
        'endDate': '2026-07-15',
        'interested': 150,
        'gradient': [const Color(0xFF1976D2), const Color(0xFF009688)],
        'description': 'معرض أسبوعي للحرف اليدوية',
        'dates': [], // not needed for display
        'crafts': ['Woodworking', 'Pottery'],
        'boothRows': 2,
        'boothColumns': 3,
        'boothPrice': 25.0,
        'venueType': 'Public Venue',
        'hasPermit': true,
        'hasBusinessLicense': false,
        'maxCapacity': 20,
        'country': 'الأردن',
        'city': 'عمّان',
        'street': '',
        'building': '',
        'extraDetails': '',
        'permitNumber': '',
        'issuerName': '',
        'issuerPhone': '',
        'issueDate': null,
        'expiryDate': null,
        'manualLocation': false,
        'latitude': null,
        'longitude': null,
        'eventType': 'Art Exhibition',
        'theme': 'Traditional',
        'targetAudience': 'General Public',
        'priceRange': 'Free',
      },
      {
        'id': '2',
        'name': 'سوق رمضان الحرفي',
        'nameEn': 'Ramadan Craft Market',
        'status': 'Past',
        'type': 'Public',
        'location': 'إربد',
        'locationEn': 'Irbid',
        'startDate': '2026-03-20',
        'endDate': '2026-03-30',
        'interested': 320,
        'gradient': [const Color(0xFFE64A19), const Color(0xFFD32F2F)],
        'description': 'سوق رمضان للحرف اليدوية',
      },
      {
        'id': '3',
        'name': 'معرض الفنون الشعبية',
        'nameEn': 'Folk Arts Fair',
        'status': 'Upcoming',
        'type': 'Private',
        'location': 'الزرقاء',
        'locationEn': 'Zarqa',
        'startDate': '2026-08-10',
        'endDate': '2026-08-20',
        'interested': 85,
        'gradient': [const Color(0xFF7B1FA2), const Color(0xFF3F51B5)],
        'description': 'معرض الفنون الشعبية التقليدية',
      },
      {
        'id': '4',
        'name': 'يرموك للحرف التراثية',
        'nameEn': 'Yarmouk Heritage Crafts',
        'status': 'Upcoming',
        'type': 'Public',
        'location': 'إربد',
        'locationEn': 'Irbid',
        'startDate': '2026-09-01',
        'endDate': '2026-09-07',
        'interested': 40,
        'gradient': [const Color(0xFF388E3C), const Color(0xFF00796B)],
        'description': 'معرض تراثي في جامعة اليرموك',
      },
      {
        'id': '5',
        'name': 'بازار الشتاء',
        'nameEn': 'Winter Bazaar',
        'status': 'Past',
        'type': 'Private',
        'location': 'عمّان',
        'locationEn': 'Amman',
        'startDate': '2025-12-15',
        'endDate': '2025-12-20',
        'interested': 210,
        'gradient': [const Color(0xFF455A64), const Color(0xFF1976D2)],
        'description': 'بازار شتوي للحرف اليدوية',
      },
      {
        'id': '6',
        'name': 'أسواق الأردن الحرفية',
        'nameEn': 'Jordan Craft Markets',
        'status': 'Active',
        'type': 'Public',
        'location': 'عمان',
        'locationEn': 'Amman',
        'startDate': '2026-07-05',
        'endDate': '2026-07-25',
        'interested': 450,
        'gradient': [const Color(0xFFFBC02D), const Color(0xFFF57C00)],
        'description': 'سوق حرفي شامل في عمان',
      },
    ];
  }

  String t(String ar, String en, AppState state) => state.isArabic ? ar : en;

  // ── Navigation to Add/Edit Exhibition ──────────────────────────────
  Future<void> _navigateToAddExhibition([Map<String, dynamic>? existing]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExhibitionAddScreen(existingExhibition: existing),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        final index = _exhibitions.indexWhere((e) => e['id'] == result['id']);
        if (index != -1) {
          // Update existing
          _exhibitions[index] = result;
        } else {
          // Add new
          _exhibitions.add(result);
        }
      });
    }
  }

  void _confirmDelete(Map<String, dynamic> ex) {
    final appState = context.read<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;

    final name = isArabic ? ex['name'] : ex['nameEn'];

    String t(String ar, String en) => isArabic ? ar : en;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: surface,
          title: Text(t('تأكيد الحذف', 'Confirm Delete'),
              style: GoogleFonts.cairo(color: text)),
          content: Text(
            isArabic
                ? 'هل أنت متأكد من حذف "$name"؟'
                : 'Are you sure you want to delete "$name"?',
            style: TextStyle(color: dim),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('إلغاء', 'Cancel'),
                  style: const TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                setState(() => _exhibitions.remove(ex));
                Navigator.pop(ctx);
              },
              child: Text(t('حذف', 'Delete'),
                  style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final bg = isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          title: Text(
            t('معارضي', 'My Exhibitions', appState),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () => _navigateToAddExhibition(),
                icon: const Icon(Icons.add, color: Colors.black),
                label: Text(
                  t('إضافة معرض', 'Add Exhibition', appState),
                  style: GoogleFonts.cairo(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                style: TextStyle(color: text),
                decoration: InputDecoration(
                  hintText: t('ابحث عن معرض...', 'Search exhibitions...', appState),
                  hintStyle: TextStyle(color: dim),
                  prefixIcon: Icon(Icons.search, color: dim),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildTab(0, t('الكل', 'All', appState), appState),
                  _buildTab(1, t('نشط', 'Active', appState), appState),
                  _buildTab(2, t('قادم', 'Upcoming', appState), appState),
                  _buildTab(3, t('منتهي', 'Past', appState), appState),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: _exhibitions.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.museum_outlined,
                        size: 60, color: dim.withValues(alpha: 0.4)),
                    const SizedBox(height: 16),
                    Text(
                      t('لا توجد معارض', 'No exhibitions yet', appState),
                      style: GoogleFonts.cairo(
                          color: text, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t('اضغط زر + لإضافة معرض جديد',
                          'Tap + to add your first exhibition', appState),
                      style: GoogleFonts.cairo(color: dim, fontSize: 14),
                    ),
                  ],
                ),
              )
                  : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.7,
                ),
                itemCount: _filteredExhibitions(appState).length,
                itemBuilder: (context, index) {
                  final ex = _filteredExhibitions(appState)[index];
                  return _buildExhibitionCard(ex, appState);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Filter logic ────────────────────────────────────────────────────
  List<Map<String, dynamic>> _filteredExhibitions(AppState appState) {
    final isArabic = appState.isArabic;
    return _exhibitions.where((ex) {
      final nameMatches = isArabic
          ? ex['name'].toString().contains(_searchQuery)
          : ex['nameEn'].toString().toLowerCase().contains(_searchQuery.toLowerCase());

      final statusMatches = _selectedTabIndex == 0 ||
          (_selectedTabIndex == 1 && ex['status'] == 'Active') ||
          (_selectedTabIndex == 2 && ex['status'] == 'Upcoming') ||
          (_selectedTabIndex == 3 && ex['status'] == 'Past');

      return nameMatches && statusMatches;
    }).toList();
  }

  // ── Tab builder ──────────────────────────────────────────────────────
  Widget _buildTab(int index, String label, AppState appState) {
    final isSelected = _selectedTabIndex == index;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);
    final isArabic = appState.isArabic;

    return GestureDetector(
      onTap: () => setState(() => _selectedTabIndex = index),
      child: Container(
        margin: EdgeInsets.only(
            left: isArabic ? 8 : 0, right: isArabic ? 0 : 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? accent : surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? accent : border),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: isSelected ? Colors.black : text,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ── Exhibition Card ─────────────────────────────────────────────────
  Widget _buildExhibitionCard(Map<String, dynamic> ex, AppState appState) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);

    final name = isArabic ? ex['name'] : ex['nameEn'];
    final location = isArabic ? ex['location'] : ex['locationEn'];
    final status = ex['status'];
    final type = ex['type'];
    final gradient = ex['gradient'] as List<Color>;

    Color statusColor = Colors.grey;
    String statusText = status;
    if (status == 'Active') {
      statusColor = Colors.green;
      statusText = t('نشط', 'Active', appState);
    } else if (status == 'Upcoming') {
      statusColor = Colors.amber;
      statusText = t('قادم', 'Upcoming', appState);
    } else if (status == 'Past') {
      statusText = t('منتهي', 'Past', appState);
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExhibitionDetailScreen(
              exhibition: ex,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: type == 'Public'
                            ? Colors.blue.withValues(alpha: 0.9)
                            : Colors.orange.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        type == 'Public'
                            ? t('عام', 'Public', appState)
                            : t('خاص', 'Private', appState),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.cairo(
                      color: text,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: dim),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          style: GoogleFonts.cairo(color: dim, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: dim),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${ex['startDate']}',
                          style: GoogleFonts.cairo(color: dim, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.people, size: 14, color: accent),
                          const SizedBox(width: 4),
                          Text(
                            '${ex['interested']}',
                            style: GoogleFonts.cairo(
                                color: text,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // ── EDIT BUTTON ────────────────────────────────
                          IconButton(
                            icon: Icon(Icons.edit, size: 16, color: accent),
                            onPressed: () => _navigateToAddExhibition(ex),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          // ── CAPACITY BUTTON ────────────────────────────
                          IconButton(
                            icon: Icon(Icons.people_alt, size: 16, color: accent),
                            tooltip: isArabic ? 'إدارة السعة والاحتياط' : 'Capacity & Standby',
                            onPressed: () {
                              final exName = isArabic ? ex['name'] as String : ex['nameEn'] as String;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ExhibitionCapacityScreen(
                                    exhibitionName: exName,
                                    maxCapacity: ex['maxCapacity'] ?? 10,
                                  ),
                                ),
                              );
                            },
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          // ── DELETE BUTTON ──────────────────────────────
                          IconButton(
                            icon: Icon(Icons.delete, size: 16, color: Colors.red),
                            onPressed: () => _confirmDelete(ex),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
