import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../exhibitions/exhibition_registration_screen.dart';
import '../exhibitions/explore_exhibitions_screen.dart';
import '../../services/exhibitions_service.dart';
import '../../widgets/location_picker_screen.dart';
import 'craftsman_exhibition_detail_screen.dart';

class CraftsmanDashboard extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  final String categoryTitleAr;
  final String categoryTitleEn;
  final String name;
  final String city;
  final String experience;
  final String bio;
  final bool isVerified;
  final bool isPending;
  final String craftsmanId;

  const CraftsmanDashboard({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.categoryTitleAr,
    required this.categoryTitleEn,
    required this.name,
    required this.city,
    required this.experience,
    required this.bio,
    this.isVerified = true,
    this.isPending = false,
    required this.craftsmanId,
  });

  @override
  State<CraftsmanDashboard> createState() => _CraftsmanDashboardState();
}

class _CraftsmanDashboardState extends State<CraftsmanDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeIn;

  GoogleMapController? _mapController;
  final LatLng _defaultLocation = const LatLng(31.9539, 35.9106);

  // ── Calendar state ──────────────────────────────────────────────────
  DateTime _calendarMonth = DateTime.now();
  DateTime? _selectedDate;
  List<Map<String, dynamic>> _selectedDayEvents = [];

  // ── Exhibitions ──────────────────────────────────────────────────
  List<Map<String, dynamic>> _exhibitions = [];
  bool _isLoadingExhibitions = true;

  // ── Theme getters ──────────────────────────────────────────────────
  bool get isArabic => widget.isArabic;
  bool get isDarkMode => widget.isDarkMode;
  bool get _isMobile => !kIsWeb; // ✅ fix: use kIsWeb

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);

  Color get primaryTextColor => isDarkMode ? Colors.white : Colors.black87;

  Color get secondaryTextColor => isDarkMode ? Colors.white70 : Colors.black54;

  Color get cardBorderColor => isDarkMode
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.black.withValues(alpha: 0.08);

  Color get surfaceColor => isDarkMode ? const Color(0xFF1C2431) : Colors.white;

  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => isArabic ? ar : en;

  String localizeNumber(String value) {
    if (!isArabic) return value;
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < en.length; i++) {
      value = value.replaceAll(en[i], ar[i]);
    }
    return value;
  }

  // ── Fetch exhibitions (with mock fallback) ──────────────────────
  Future<void> _fetchDashboardExhibitions() async {
    setState(() => _isLoadingExhibitions = true);
    try {
      final list = await ExhibitionsService.getAllExhibitions();
      final filtered = list.where((e) => true).toList();
      setState(() {
        _exhibitions = filtered.take(3).cast<Map<String, dynamic>>().toList();
        _isLoadingExhibitions = false;
      });
    } catch (e) {
      // ✅ fallback mock data when API fails
      setState(() {
        _exhibitions = [
          {
            'id': '1',
            'name': 'أسبوع الحرف اليدوية بعمّان',
            'nameEn': 'Amman Handmade Week',
            'location': 'عمّان',
            'locationEn': 'Amman',
            'startDate': '2026-07-01',
            'endDate': '2026-07-15',
            'artisans': 15,
            'maxCapacity': 30,
            'gradient': [const Color(0xFF1976D2), const Color(0xFF009688)],
            'registered': false,
          },
          {
            'id': '2',
            'name': 'معرض الصيف الحرفي',
            'nameEn': 'Summer Craft Fair',
            'location': 'الزرقاء',
            'locationEn': 'Zarqa',
            'startDate': '2026-08-10',
            'endDate': '2026-08-20',
            'artisans': 8,
            'maxCapacity': 20,
            'gradient': [const Color(0xFFE64A19), const Color(0xFFD32F2F)],
            'registered': false,
          },
          {
            'id': '3',
            'name': 'معرض الفنون الشعبية',
            'nameEn': 'Folk Arts Fair',
            'location': 'الزرقاء',
            'locationEn': 'Zarqa',
            'startDate': '2026-08-10',
            'endDate': '2026-08-20',
            'artisans': 4,
            'maxCapacity': 15,
            'gradient': [const Color(0xFF7B1FA2), const Color(0xFF3F51B5)],
            'registered': false,
          },
        ];
        _isLoadingExhibitions = false;
      });
    }
  }

  // ── Calendar helpers ──────────────────────────────────────────────────
  List<DateTime> get _eventDates {
    final dates = <DateTime>[];
    dates.add(DateTime(2026, 7, 28));
    dates.add(DateTime(2026, 8, 5));
    dates.add(DateTime(2026, 8, 15));
    dates.add(DateTime(2026, 8, 20));
    return dates;
  }

  List<Map<String, dynamic>> getEventsForDate(DateTime date) {
    final events = <Map<String, dynamic>>[];
    if (date.year == 2026 && date.month == 7 && date.day == 28) {
      events.add({
        'type': 'exhibition',
        'titleAr': 'معرض الحرف اليدوية',
        'titleEn': 'Handicraft Fair',
        'time': '10:00 - 18:00',
        'color': Colors.green,
      });
    }
    if (date.year == 2026 && date.month == 8 && date.day == 5) {
      events.add({
        'type': 'deadline',
        'titleAr': 'تسليم طلب مخصص #123',
        'titleEn': 'Custom Order #123 Deadline',
        'time': '23:59',
        'color': Colors.red,
      });
    }
    if (date.year == 2026 && date.month == 8 && date.day == 15) {
      events.add({
        'type': 'onsite',
        'titleAr': 'عمل في الموقع - تركيب مطبخ',
        'titleEn': 'On‑site job - Kitchen Installation',
        'time': '09:00 - 14:00',
        'color': Colors.blue,
      });
      events.add({
        'type': 'exhibition',
        'titleAr': 'معرض الصيف الحرفي',
        'titleEn': 'Summer Craft Fair',
        'time': '10:00 - 20:00',
        'color': Colors.green,
      });
    }
    if (date.year == 2026 && date.month == 8 && date.day == 20) {
      events.add({
        'type': 'deadline',
        'titleAr': 'تسليم مشروع خشبي',
        'titleEn': 'Woodwork Project Deadline',
        'time': '17:00',
        'color': Colors.red,
      });
    }
    return events;
  }

  // ── Story creation ──────────────────────────────────────────────────
  void _openStoryCreator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: cardBorderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: secondaryTextColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t('انشر قصة', 'Post a Story'),
              style: GoogleFonts.cairo(
                color: primaryTextColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('سيتم فتح اختيار الصور',
                              'Image picker will open')),
                          backgroundColor: accent,
                        ),
                      );
                    },
                    icon: Icon(Icons.image_outlined, color: secondaryTextColor),
                    label: Text(
                      t('صورة', 'Image'),
                      style: TextStyle(color: secondaryTextColor),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cardBorderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('سيتم فتح اختيار الفيديو',
                              'Video picker will open')),
                          backgroundColor: accent,
                        ),
                      );
                    },
                    icon: Icon(Icons.video_camera_back_outlined,
                        color: secondaryTextColor),
                    label: Text(
                      t('فيديو', 'Video'),
                      style: TextStyle(color: secondaryTextColor),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: cardBorderColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              maxLines: 3,
              style: TextStyle(color: primaryTextColor),
              decoration: InputDecoration(
                hintText: t('أضف نصاً (اختياري)', 'Add a caption (optional)'),
                hintStyle: TextStyle(color: secondaryTextColor),
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(t('تم نشر القصة!', 'Story posted!')),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  t('نشر', 'Post'),
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showStoryViewer(Map<String, dynamic> story) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isArabic ? story['textAr'] : story['textEn'],
                      style: TextStyle(color: primaryTextColor, fontSize: 16),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: secondaryTextColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.favorite_border,
                        size: 16, color: secondaryTextColor),
                    const SizedBox(width: 4),
                    Text('${story['likes']}',
                        style: TextStyle(color: secondaryTextColor)),
                    const SizedBox(width: 16),
                    Icon(Icons.chat_bubble_outline,
                        size: 16, color: secondaryTextColor),
                    const SizedBox(width: 4),
                    Text('${story['comments']}',
                        style: TextStyle(color: secondaryTextColor)),
                    const Spacer(),
                    Text(
                      isArabic ? story['timeAr'] : story['timeEn'],
                      style: TextStyle(color: secondaryTextColor, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(t('تم حذف القصة', 'Story deleted')),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        icon:
                            Icon(Icons.delete_outline, color: Colors.redAccent),
                        label: Text(
                          t('حذف', 'Delete'),
                          style: TextStyle(color: Colors.redAccent),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Calendar widget ──────────────────────────────────────────────────
  Widget _buildCalendar() {
    final firstDayOfMonth =
        DateTime(_calendarMonth.year, _calendarMonth.month, 1);
    final daysInMonth =
        DateTime(_calendarMonth.year, _calendarMonth.month + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday;
    final offset = startWeekday - 1;
    final monthName = DateFormat('MMMM yyyy').format(_calendarMonth);
    final weekDays = isArabic
        ? ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    List<Widget> dayWidgets = [];
    for (int i = 0; i < offset; i++) {
      dayWidgets.add(Container());
    }

    final eventDates = _eventDates;

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_calendarMonth.year, _calendarMonth.month, day);
      final hasEvent = eventDates.any((d) =>
          d.year == date.year && d.month == date.month && d.day == date.day);
      final isSelected = _selectedDate != null &&
          _selectedDate!.year == date.year &&
          _selectedDate!.month == date.month &&
          _selectedDate!.day == date.day;
      final isToday = DateTime.now().year == date.year &&
          DateTime.now().month == date.month &&
          DateTime.now().day == date.day;

      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = date;
              _selectedDayEvents = getEventsForDate(date);
            });
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? accent
                  : (isToday
                      ? accent.withValues(alpha: 0.15)
                      : Colors.transparent),
              border: isToday ? Border.all(color: accent, width: 1.5) : null,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: TextStyle(
                      color: isSelected ? Colors.black : primaryTextColor,
                      fontWeight: isSelected || isToday
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  if (hasEvent)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                      ),
                    )
                  else
                    const SizedBox(height: 5),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _calendarMonth =
                      DateTime(_calendarMonth.year, _calendarMonth.month - 1);
                  _selectedDate = null;
                  _selectedDayEvents = [];
                });
              },
            ),
            Text(
              monthName,
              style: TextStyle(
                color: primaryTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _calendarMonth =
                      DateTime(_calendarMonth.year, _calendarMonth.month + 1);
                  _selectedDate = null;
                  _selectedDayEvents = [];
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.2,
          children: weekDays
              .map((e) => Center(
                    child: Text(
                      e,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.2,
          children: dayWidgets,
        ),
        const SizedBox(height: 16),
        if (_selectedDate != null && _selectedDayEvents.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMM yyyy').format(_selectedDate!),
                  style: TextStyle(
                    color: primaryTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ..._selectedDayEvents.map((event) => Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: event['color'].withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: event['color'].withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 30,
                            color: event['color'],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isArabic
                                      ? event['titleAr']
                                      : event['titleEn'],
                                  style: TextStyle(
                                    color: primaryTextColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  event['time'],
                                  style: TextStyle(
                                      color: secondaryTextColor, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            _getEventIcon(event['type']),
                            color: event['color'],
                            size: 18,
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
      ],
    );
  }

  IconData _getEventIcon(String type) {
    switch (type) {
      case 'exhibition':
        return Icons.event;
      case 'deadline':
        return Icons.alarm;
      case 'onsite':
        return Icons.work;
      default:
        return Icons.circle;
    }
  }

  // ── Map / Exhibition List Section ──────────────────────────────────
  Widget _buildMapSection() {
    if (_isMobile) {
      // Android/iOS: show interactive map
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('الموقع', 'Location'),
                style: GoogleFonts.cairo(
                  color: primaryTextColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _openLocationPicker,
                child: Text(
                  t('فتح الخريطة', 'Open Map'),
                  style: TextStyle(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _openLocationPicker,
            child: Container(
              height: 140,
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorderColor),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GoogleMap(
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: _defaultLocation,
                    zoom: 12.0,
                  ),
                  markers: {
                    Marker(
                      markerId: const MarkerId('preview_location'),
                      position: _defaultLocation,
                      infoWindow: InfoWindow(
                        title: t('عمان، الأردن', 'Amman, Jordan'),
                      ),
                    ),
                  },
                  zoomControlsEnabled: false,
                  myLocationEnabled: false,
                  scrollGesturesEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  zoomGesturesEnabled: false,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      // Web: show list of exhibitions
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('معارض قريبة', 'Nearby Exhibitions'),
                style: GoogleFonts.cairo(
                  color: primaryTextColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ExploreExhibitionsScreen(),
                    ),
                  );
                },
                child: Text(
                  t('استكشف الكل', 'Explore All'),
                  style: TextStyle(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingExhibitions)
            const Center(child: CircularProgressIndicator())
          else if (_exhibitions.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorderColor),
              ),
              child: Center(
                child: Text(
                  t('لا توجد معارض قريبة حالياً', 'No nearby exhibitions'),
                  style: TextStyle(color: secondaryTextColor),
                ),
              ),
            )
          else
            ..._exhibitions.map((ex) => _buildExhibitionCard(ex)),
        ],
      );
    }
  }

  // ── Exhibition Card ──────────────────────────────────────────────────
  Widget _buildExhibitionCard(Map<String, dynamic> ex) {
    final name = isArabic ? ex['name'] : ex['nameEn'];
    final location = isArabic ? ex['location'] : ex['locationEn'];
    final startDate = ex['startDate'] ?? '';
    final endDate = ex['endDate'] ?? '';
    final registered = ex['registered'] ?? false;
    final gradient =
        ex['gradient'] as List<Color>? ?? [Colors.blue, Colors.green];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CraftsmanExhibitionDetailScreen(
              exhibition: ex,
              craftsmanId: widget.craftsmanId,
              isArabic: isArabic,
              isDarkMode: isDarkMode,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: gradient),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.event, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          color: primaryTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined,
                              size: 12, color: secondaryTextColor),
                          const SizedBox(width: 4),
                          Text('$startDate - $endDate',
                              style: TextStyle(
                                  color: secondaryTextColor, fontSize: 11)),
                        ],
                      ),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 12, color: secondaryTextColor),
                          const SizedBox(width: 4),
                          Text(location,
                              style: TextStyle(
                                  color: secondaryTextColor, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (registered)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      t('مسجل', 'Registered'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  t('${ex['artisans'] ?? 0} / ${ex['maxCapacity'] ?? 0} حرفي',
                      '${ex['artisans'] ?? 0} / ${ex['maxCapacity'] ?? 0} artisans'),
                  style: TextStyle(color: secondaryTextColor, fontSize: 12),
                ),
                const Spacer(),
                if (!registered)
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExhibitionRegistrationScreen(
                            isArabic: isArabic,
                            isDarkMode: isDarkMode,
                            exhibition: ex,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    child: Text(
                      t('سجل الآن', 'Register Now'),
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  )
                else
                  Text(
                    t('انقر للتفاصيل', 'Tap for details'),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openLocationPicker() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          isArabic: isArabic,
          isDarkMode: isDarkMode,
          initialLocation: null,
          initialAddress: null,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {});
    }
  }

  // ── Events/Invites section ──────────────────────────────────────────
  Widget _buildEventsSection() {
    final events = [
      {
        'id': '1',
        'nameAr': 'أسبوع الحرف اليدوية',
        'nameEn': 'Handicraft Week',
        'locationAr': 'عمّان',
        'locationEn': 'Amman',
        'date': '2026-07-28',
        'time': '10:00 - 18:00',
        'invited': true,
        'registered': false,
        'image': null,
      },
      {
        'id': '2',
        'nameAr': 'معرض الصيف الحرفي',
        'nameEn': 'Summer Craft Fair',
        'locationAr': 'الزرقاء',
        'locationEn': 'Zarqa',
        'date': '2026-08-15',
        'time': '10:00 - 20:00',
        'invited': false,
        'registered': false,
        'image': null,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('الدعوات والفعاليات', 'Invites & Events'),
          style: GoogleFonts.cairo(
            color: primaryTextColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...events.map((event) => _buildEventCard(event)),
      ],
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final name = isArabic ? event['nameAr'] : event['nameEn'];
    final location = isArabic ? event['locationAr'] : event['locationEn'];
    final date = event['date'];
    final time = event['time'];
    final invited = event['invited'];
    final registered = event['registered'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.event, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: primaryTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 14, color: secondaryTextColor),
                        const SizedBox(width: 4),
                        Text(location,
                            style: TextStyle(
                                color: secondaryTextColor, fontSize: 12)),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 14, color: secondaryTextColor),
                        const SizedBox(width: 4),
                        Text('$date  $time',
                            style: TextStyle(
                                color: secondaryTextColor, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              if (invited)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    t('دعوة', 'Invite'),
                    style: TextStyle(
                        color: Colors.blue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (invited) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('تم رفض الدعوة', 'Invite declined')),
                          backgroundColor: Colors.red,
                        ),
                      );
                    },
                    icon: Icon(Icons.close, color: Colors.red),
                    label: Text(
                      t('رفض', 'Decline'),
                      style: TextStyle(
                          color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExhibitionRegistrationScreen(
                            isArabic: isArabic,
                            isDarkMode: isDarkMode,
                            exhibition: {
                              'id': event['id'],
                              'name': event['nameAr'],
                              'nameEn': event['nameEn'],
                              'location': event['locationAr'],
                              'locationEn': event['locationEn'],
                              'startDate': event['date'],
                              'endDate': event['date'],
                            },
                          ),
                        ),
                      );
                    },
                    icon: Icon(Icons.check, color: Colors.black),
                    label: Text(
                      t('قبول', 'Accept'),
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ] else if (!registered) ...[
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExhibitionRegistrationScreen(
                            isArabic: isArabic,
                            isDarkMode: isDarkMode,
                            exhibition: {
                              'id': event['id'],
                              'name': event['nameAr'],
                              'nameEn': event['nameEn'],
                              'location': event['locationAr'],
                              'locationEn': event['locationEn'],
                              'startDate': event['date'],
                              'endDate': event['date'],
                            },
                          ),
                        ),
                      );
                    },
                    icon: Icon(Icons.event_available, color: Colors.black),
                    label: Text(
                      t('سجل الآن', 'Register Now'),
                      style: TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  t('مسجل', 'Registered'),
                  style: TextStyle(
                      color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ── Stories section ──────────────────────────────────────────────────
  List<Map<String, dynamic>> get _myStories => [
        {
          'id': '1',
          'textAr': 'أنهيت للتو طاولة طعام من خشب البلوط',
          'textEn': 'Just finished an oak dining table',
          'image': null,
          'timeAr': 'منذ ساعتين',
          'timeEn': '2 hours ago',
          'likes': 12,
          'comments': 3,
        },
        {
          'id': '2',
          'textAr': 'بدأت مشروعاً جديداً لتصميم خزانة حائطية',
          'textEn': 'Started a new wall cabinet project',
          'image': null,
          'timeAr': 'منذ 5 ساعات',
          'timeEn': '5 hours ago',
          'likes': 8,
          'comments': 2,
        },
      ];

  Widget _buildStoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('قصصي', 'My Stories'),
          style: GoogleFonts.cairo(
            color: primaryTextColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _storyCircle(
                onTap: _openStoryCreator,
                icon: Icons.add,
                label: t('أضف', 'Add'),
                isAdd: true,
              ),
              ..._myStories.map((story) => _storyCircle(
                    onTap: () => _showStoryViewer(story),
                    icon: Icons.person,
                    label: t('قصتي', 'My Story'),
                    isAdd: false,
                    image: null,
                  )),
            ],
          ),
        ),
      ],
    );
  }

  Widget _storyCircle({
    required VoidCallback onTap,
    required IconData icon,
    required String label,
    required bool isAdd,
    String? image,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isAdd ? accent : accent.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: isAdd
                    ? Container(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: accent, size: 28),
                      )
                    : CircleAvatar(
                        backgroundImage:
                            image != null ? AssetImage(image) : null,
                        backgroundColor: Colors.grey.shade300,
                        child: image == null
                            ? Icon(Icons.person, color: Colors.white)
                            : null,
                      ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isAdd ? accent : secondaryTextColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeIn = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fetchDashboardExhibitions();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final direction = isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr;
    final activeCategory =
        isArabic ? widget.categoryTitleAr : widget.categoryTitleEn;

    return Directionality(
      textDirection: direction,
      child: Container(
        color: backgroundColor,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeIn,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Profile Header ──────────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: accent, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: accent.withValues(alpha: 0.2),
                              blurRadius: 15,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const CircleAvatar(
                          backgroundColor: Color(0xFF1C2431),
                          child: Icon(Icons.person,
                              color: Color(0xFFD4A017), size: 32),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.name,
                                    style: TextStyle(
                                      color: primaryTextColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (widget.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified,
                                      color: Color(0xFFD4A017), size: 18),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined,
                                    size: 14, color: secondaryTextColor),
                                const SizedBox(width: 4),
                                Text(widget.city,
                                    style: TextStyle(
                                        color: secondaryTextColor,
                                        fontSize: 12)),
                                if (widget.experience.isNotEmpty) ...[
                                  const SizedBox(width: 12),
                                  Icon(Icons.workspace_premium_outlined,
                                      size: 14, color: secondaryTextColor),
                                  const SizedBox(width: 4),
                                  Text(
                                    localizeNumber(widget.experience),
                                    style: TextStyle(
                                        color: secondaryTextColor,
                                        fontSize: 12),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: accent.withValues(alpha: 0.4),
                                    width: 1),
                              ),
                              child: Text(
                                activeCategory,
                                style: TextStyle(
                                    color: accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Stats Bar ──────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: cardBorderColor, width: 1.5),
                      color: surfaceColor,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          t("الأرباح", "Earnings"),
                          widget.isPending ? "0 JOD" : "1,250 JOD",
                          Icons.account_balance_wallet_outlined,
                        ),
                        _buildStatDivider(),
                        _buildStatItem(
                          t("التقييم", "Rating"),
                          widget.isPending ? "—" : "4.9",
                          Icons.star_outline,
                        ),
                        _buildStatDivider(),
                        _buildStatItem(
                          t("مكتمل", "Completed"),
                          widget.isPending ? "0" : "24",
                          Icons.done_all_outlined,
                        ),
                        _buildStatDivider(),
                        _buildStatItem(
                          t("مشاهدات", "Views"),
                          widget.isPending ? "0" : "3.2K",
                          Icons.remove_red_eye_outlined,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── AI Insights ──────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: accent.withValues(alpha: 0.3), width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.auto_awesome,
                                  color: accent, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              t('رؤى الذكاء الاصطناعي', 'AI Insights'),
                              style: GoogleFonts.cairo(
                                color: primaryTextColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              t('تحديث فوري', 'Live'),
                              style: GoogleFonts.cairo(
                                color: accent,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricTile(
                                t('الطلب المحلي', 'Local Demand'),
                                '92%',
                                accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricTile(
                                t('التفاعل', 'Engagement'),
                                '4.8x',
                                accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricTile(
                                t('فرصة البيع', 'Sales Chance'),
                                t('عالية', 'High'),
                                accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(color: cardBorderColor),
                        const SizedBox(height: 12),
                        _buildInsightItem(
                          icon: Icons.trending_up,
                          color: Colors.green,
                          text: t(
                            'يتوقع الAI زيادة في المبيعات 15% الأسبوع القادم (موسم العيد)',
                            'AI predicts 15% sales increase next week (holiday season)',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildInsightItem(
                          icon: Icons.local_offer,
                          color: accent,
                          text: t(
                            'خصم 10% على منتجات الخشب يرفع سرعة البيع 2.4 ضعفاً',
                            '10% discount on wood products increases sales speed 2.4x',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildInsightItem(
                          icon: Icons.whatshot,
                          color: Colors.orange,
                          text: t(
                            'الأكثر طلباً: أعمال الخشب في عمّان (ارتفاع 40%)',
                            'Trending: Woodwork in Amman (+40%)',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Stories ──────────────────────────────────────────
                  _buildStoriesSection(),
                  const SizedBox(height: 24),

                  // ── Map / Exhibitions ──────────────────────────────
                  _buildMapSection(),
                  const SizedBox(height: 24),

                  // ── Calendar ──────────────────────────────────────────
                  _buildCalendar(),
                  const SizedBox(height: 24),

                  // ── Events & Invites ─────────────────────────────────
                  _buildEventsSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper Widgets ──────────────────────────────────────────────────

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: accent, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
              color: primaryTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: secondaryTextColor, fontSize: 11)),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(width: 1, height: 40, color: cardBorderColor);
  }

  Widget _buildMetricTile(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.cairo(
              color: secondaryTextColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.cairo(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem({
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.cairo(
              color: primaryTextColor.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'craftsman_exhibitions_screen.dart';
// import '../exhibitions/explore_exhibitions_screen.dart';
// import '../custom_order/artisan_templates_screen.dart';
// import 'craftsman_offers_screen.dart'; // new

// class CraftsmanDashboard extends StatefulWidget {
//   final bool isArabic;
//   final bool isDarkMode;
//   final VoidCallback onToggleLanguage;
//   final VoidCallback onToggleTheme;
//   final String categoryTitleAr;
//   final String categoryTitleEn;
//   final String name;
//   final String city;
//   final String experience;
//   final String bio;
//   final bool isVerified;
//   final bool isPending;

//   const CraftsmanDashboard({
//     super.key,
//     required this.isArabic,
//     required this.isDarkMode,
//     required this.onToggleLanguage,
//     required this.onToggleTheme,
//     required this.categoryTitleAr,
//     required this.categoryTitleEn,
//     required this.name,
//     required this.city,
//     required this.experience,
//     required this.bio,
//     this.isVerified = true,
//     this.isPending = false,
//   });

//   @override
//   State<CraftsmanDashboard> createState() => _CraftsmanDashboardState();
// }

// class _CraftsmanDashboardState extends State<CraftsmanDashboard> {
//   // ── Theme getters (always use widget values) ──────────────────────
//   bool get isArabic => widget.isArabic;
//   bool get isDarkMode => widget.isDarkMode;

//   Color get backgroundColor =>
//       isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);

//   Color get primaryTextColor => isDarkMode ? Colors.white : Colors.black87;

//   Color get secondaryTextColor => isDarkMode ? Colors.white70 : Colors.black54;

//   Color get cardBorderColor => isDarkMode
//       ? Colors.white.withValues(alpha: 0.12)
//       : Colors.black.withValues(alpha: 0.08);

//   Color get topIconColor => isDarkMode ? Colors.white : Colors.black87;

//   Color get topButtonBackground =>
//       isDarkMode ? const Color(0xFF1C2431) : Colors.white;

//   Color get chipBorderColor => isDarkMode ? Colors.white12 : Colors.black12;

//   // ── Navigation shortcuts ─────────────────────────────────────────────
//   void _goToExhibitions() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CraftsmanExhibitionsScreen(
//           isArabic: isArabic,
//           isDarkMode: isDarkMode,
//         ),
//       ),
//     );
//   }

//   void _goToExploreExhibitions() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => const ExploreExhibitionsScreen(),
//       ),
//     );
//   }

//   void _goToTemplates() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ArtisanTemplatesScreen(
//           isArabic: isArabic,
//           isDarkMode: isDarkMode,
//           artisanId: 'artisan-amjad', // TODO: real ID
//         ),
//       ),
//     );
//   }

//   void _goToOffers() {
//     // Navigate to the "My Offers" tab by popping and changing the shell index?
//     // For simplicity, we just push a new screen (or use a route).
//     // Since the shell manages tabs, we can use a named route or just push.
//     // Here we push the screen directly (this will add it on top).
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CraftsmanOffersScreen(
//           isArabic: isArabic,
//           isDarkMode: isDarkMode,
//           artisanId: 'artisan-amjad',
//         ),
//       ),
//     );
//   }

//   void _addNewWork() {
//     // Show a simple dialog to add a new portfolio item (placeholder)
//     final nameController = TextEditingController();
//     final descController = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: isDarkMode ? const Color(0xFF1C2431) : Colors.white,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text(t('إضافة عمل جديد', 'Add New Work'),
//             style: TextStyle(color: primaryTextColor, fontWeight: FontWeight.bold)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: nameController,
//               style: TextStyle(color: primaryTextColor),
//               decoration: InputDecoration(
//                 labelText: t('اسم العمل', 'Work Name'),
//                 labelStyle: TextStyle(color: secondaryTextColor),
//               ),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: descController,
//               style: TextStyle(color: primaryTextColor),
//               maxLines: 3,
//               decoration: InputDecoration(
//                 labelText: t('وصف مختصر', 'Brief Description'),
//                 labelStyle: TextStyle(color: secondaryTextColor),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text(t('إلغاء', 'Cancel'), style: TextStyle(color: secondaryTextColor)),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text(t('تمت إضافة العمل بنجاح ✅', 'Work added successfully ✅')),
//                   backgroundColor: Colors.green,
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4A017)),
//             child: Text(t('حفظ', 'Save'), style: const TextStyle(color: Colors.black)),
//           ),
//         ],
//       ),
//     );
//   }

//   void _submitBid() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(t('سيتم فتح نموذج تقديم العرض', 'Bid form will open')),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   String t(String ar, String en) => isArabic ? ar : en;

//   String localizeNumber(String value) {
//     if (!isArabic) return value;
//     const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
//     const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
//     for (int i = 0; i < en.length; i++) {
//       value = value.replaceAll(en[i], ar[i]);
//     }
//     return value;
//   }

//   // ── Data helpers ──────────────────────────────────────────────────────
//   List<String> getCategoryAssets() {
//     if (widget.isPending) return [];
//     final title = widget.categoryTitleEn.toLowerCase();
//     if (title.contains('crochet')) {
//       return ['assets/images/crochet.jpg', 'assets/images/crochet.jpg'];
//     } else if (title.contains('pottery')) {
//       return ['assets/images/pottery.jpg', 'assets/images/plate.jpg'];
//     } else if (title.contains('jewelry')) {
//       return ['assets/images/jewelry.jpg', 'assets/images/jewelry.jpg'];
//     } else if (title.contains('weaving')) {
//       return ['assets/images/basket.jpg', 'assets/images/basket.jpg'];
//     } else {
//       return ['assets/images/pottery.jpg', 'assets/images/plate.jpg'];
//     }
//   }

//   List<Map<String, String>> getCategoryOrders() {
//     if (widget.isPending) return [];
//     final title = widget.categoryTitleEn.toLowerCase();
//     if (title.contains('crochet')) {
//       return [
//         {
//           "titleAr": "تطريز ثوب تقليدي كامل",
//           "titleEn": "Embroider traditional dress",
//           "price": "250 JOD",
//           "client": "أميرة أحمد",
//           "time": "منذ ساعتين",
//         },
//         {
//           "titleAr": "دمية كروشيه مخصصة للأطفال",
//           "titleEn": "Custom crochet toy for kids",
//           "price": "35 JOD",
//           "client": "سارة علي",
//           "time": "منذ 4 ساعات",
//         },
//       ];
//     } else if (title.contains('pottery')) {
//       return [
//         {
//           "titleAr": "صناعة طقم أواني فخارية من 6 قطع",
//           "titleEn": "Handmade 6-piece clay cookware",
//           "price": "180 JOD",
//           "client": "محمد إبراهيم",
//           "time": "منذ ساعة",
//         },
//         {
//           "titleAr": "لوحة سيراميك مزخرفة للمنزل",
//           "titleEn": "Decorated ceramic wall plate",
//           "price": "90 JOD",
//           "client": "رائد فهد",
//           "time": "منذ يوم",
//         },
//       ];
//     } else if (title.contains('jewelry')) {
//       return [
//         {
//           "titleAr": "خاتم فضة عيار 925 بحجر عقيق مخصص",
//           "titleEn": "Custom 925 silver ring with agate",
//           "price": "120 JOD",
//           "client": "خالد عمر",
//           "time": "منذ 3 ساعات",
//         },
//         {
//           "titleAr": "عقد ذهبي مصمم يدوياً بالكامل",
//           "titleEn": "Fully custom designed gold necklace",
//           "price": "450 JOD",
//           "client": "هدى سليم",
//           "time": "منذ 6 ساعات",
//         },
//       ];
//     } else {
//       return [
//         {
//           "titleAr": "طلب عمل قطعة خشبية فنية للمكتب",
//           "titleEn": "Wooden artistic desk organizer",
//           "price": "75 JOD",
//           "client": "يوسف محمود",
//           "time": "منذ 5 ساعات",
//         },
//         {
//           "titleAr": "لوحة جدارية بخط عربي أصيل",
//           "titleEn": "Arabic calligraphy canvas mural",
//           "price": "150 JOD",
//           "client": "ليلى حسن",
//           "time": "منذ يوم",
//         },
//       ];
//     }
//   }

//   // ── Build ────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final direction = isArabic ? TextDirection.rtl : TextDirection.ltr;
//     final activeCategory = isArabic ? widget.categoryTitleAr : widget.categoryTitleEn;
//     final assets = getCategoryAssets();
//     final orders = getCategoryOrders();

//     return Directionality(
//       textDirection: direction,
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: SafeArea(
//           child: Scrollbar(
//             thumbVisibility: true,
//             child: SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // ── Top Bar ──────────────────────────────────────────
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         _topBarButton(
//                           icon: isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
//                           label: "",
//                           onTap: () => Navigator.pop(context),
//                         ),
//                         Row(
//                           children: [
//                             _topBarButton(
//                               icon: Icons.language,
//                               label: isArabic ? "EN" : "عربي",
//                               onTap: widget.onToggleLanguage,
//                             ),
//                             const SizedBox(width: 10),
//                             _topBarButton(
//                               icon: isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
//                               label: "",
//                               onTap: widget.onToggleTheme,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 25),

//                     // ── Profile Header ──────────────────────────────────
//                     Row(
//                       children: [
//                         Container(
//                           width: 75,
//                           height: 75,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.circle,
//                             border: Border.all(color: const Color(0xFFD4A017), width: 2),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: const Color(0xFFD4A017).withValues(alpha: 0.2),
//                                 blurRadius: 15,
//                                 spreadRadius: 1,
//                               ),
//                             ],
//                           ),
//                           child: const CircleAvatar(
//                             backgroundColor: Color(0xFF1C2431),
//                             child: Icon(Icons.person, color: Color(0xFFD4A017), size: 36),
//                           ),
//                         ),
//                         const SizedBox(width: 16),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Text(
//                                     widget.name,
//                                     style: TextStyle(
//                                       color: primaryTextColor,
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   if (widget.isVerified) ...[
//                                     const SizedBox(width: 6),
//                                     const Icon(Icons.verified, color: Color(0xFFD4A017), size: 18),
//                                   ],
//                                 ],
//                               ),
//                               const SizedBox(height: 4),
//                               Row(
//                                 children: [
//                                   Icon(Icons.location_on_outlined, size: 14, color: secondaryTextColor),
//                                   const SizedBox(width: 4),
//                                   Text(widget.city, style: TextStyle(color: secondaryTextColor, fontSize: 12)),
//                                   if (widget.experience.isNotEmpty) ...[
//                                     const SizedBox(width: 12),
//                                     Icon(Icons.workspace_premium_outlined, size: 14, color: secondaryTextColor),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       widget.experience.contains('سنة') || widget.experience.contains('years')
//                                           ? localizeNumber(widget.experience)
//                                           : "${localizeNumber(widget.experience)} ${isArabic ? 'سنوات خبرة' : 'years exp'}",
//                                       style: TextStyle(color: secondaryTextColor, fontSize: 12),
//                                     ),
//                                   ],
//                                 ],
//                               ),
//                               const SizedBox(height: 8),
//                               Container(
//                                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFFD4A017).withValues(alpha: 0.12),
//                                   borderRadius: BorderRadius.circular(12),
//                                   border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: 0.4), width: 1),
//                                 ),
//                                 child: Text(
//                                   activeCategory,
//                                   style: const TextStyle(color: Color(0xFFD4A017), fontSize: 12, fontWeight: FontWeight.bold),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 25),

//                     // ── Profile Completion Card ──────────────────────────
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(16),
//                         color: const Color(0xFFD4A017).withValues(alpha: 0.1),
//                         border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: 0.3)),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 isArabic ? "اكتمال الملف الشخصي" : "Profile Completion",
//                                 style: TextStyle(color: primaryTextColor, fontWeight: FontWeight.bold),
//                               ),
//                               Text(
//                                 localizeNumber("85%"),
//                                 style: const TextStyle(color: Color(0xFFD4A017), fontWeight: FontWeight.bold),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 10),
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(5),
//                             child: LinearProgressIndicator(
//                               value: 0.85,
//                               backgroundColor: const Color(0xFFD4A017).withValues(alpha: 0.2),
//                               valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD4A017)),
//                               minHeight: 8,
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           Text(
//                             isArabic
//                                 ? "أضف رابط حسابك على إنستغرام لزيادة الموثوقية"
//                                 : "Add your Instagram link to increase trust",
//                             style: TextStyle(color: secondaryTextColor, fontSize: 12),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 20),

//                     // ── AI Analytics ──────────────────────────────────────
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(24),
//                       child: Container(
//                         padding: const EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           color: isDarkMode
//                               ? const Color(0xFF1C2431).withValues(alpha: 0.75)
//                               : Colors.white.withValues(alpha: 0.90),
//                           borderRadius: BorderRadius.circular(24),
//                           border: Border.all(
//                             color: const Color(0xFFD4A017).withValues(alpha: 0.35),
//                             width: 1.5,
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: const Color(0xFFD4A017).withValues(alpha: 0.08),
//                               blurRadius: 20,
//                               spreadRadius: 2,
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Container(
//                                       padding: const EdgeInsets.all(10),
//                                       decoration: BoxDecoration(
//                                         color: const Color(0xFFD4A017).withValues(alpha: 0.15),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: const Icon(Icons.psychology, color: Color(0xFFD4A017), size: 22),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           isArabic ? 'تحليلات AI الذكية' : 'Smart AI Insights',
//                                           style: GoogleFonts.cairo(
//                                             color: primaryTextColor,
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                         Text(
//                                           isArabic ? 'تحديث فوري • نشط' : 'Real-time • Active',
//                                           style: GoogleFonts.cairo(
//                                             color: const Color(0xFFD4A017),
//                                             fontSize: 10,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                   decoration: BoxDecoration(
//                                     color: Colors.green.withValues(alpha: 0.12),
//                                     borderRadius: BorderRadius.circular(20),
//                                     border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       const Icon(Icons.trending_up, color: Colors.green, size: 12),
//                                       const SizedBox(width: 4),
//                                       Text(
//                                         isArabic ? 'ممتاز' : 'Optimal',
//                                         style: GoogleFonts.cairo(
//                                           color: Colors.green,
//                                           fontSize: 10,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 20),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildMetricTile(
//                                     isArabic ? 'الطلب المحلي' : 'Local Demand',
//                                     '92%',
//                                     Colors.purpleAccent,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: _buildMetricTile(
//                                     isArabic ? 'تفاعل الزبائن' : 'Engagement',
//                                     '4.8x',
//                                     const Color(0xFFD4A017),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 18),
//                             SingleChildScrollView(
//                               scrollDirection: Axis.horizontal,
//                               child: Row(
//                                 children: [
//                                   _buildTrendChip(
//                                     icon: Icons.whatshot,
//                                     label: isArabic ? 'طلب مرتفع' : 'Trending',
//                                     color: Colors.redAccent,
//                                   ),
//                                   const SizedBox(width: 8),
//                                   _buildTrendChip(
//                                     icon: Icons.location_on,
//                                     label: widget.city,
//                                     color: Colors.blueAccent,
//                                   ),
//                                   const SizedBox(width: 8),
//                                   GestureDetector(
//                                     onTap: _goToExhibitions,
//                                     child: _buildTrendChip(
//                                       icon: Icons.festival,
//                                       label: isArabic ? 'معارضي' : 'My Exhibitions',
//                                       color: const Color(0xFFD4A017),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   GestureDetector(
//                                     onTap: _goToExploreExhibitions,
//                                     child: _buildTrendChip(
//                                       icon: Icons.search,
//                                       label: isArabic ? 'استكشف المعارض' : 'Explore',
//                                       color: Colors.green,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const Divider(height: 24, color: Colors.white10),
//                             _buildRecommendationItem(
//                               icon: Icons.trending_up,
//                               color: Colors.green,
//                               text: isArabic
//                                   ? 'يتوقع الـ AI زيادة في حجم المبيعات بنسبة 15% الأسبوع المقبل بمناسبة العيد.'
//                                   : 'AI predicts a 15% increase in orders next week due to holiday shopping.',
//                             ),
//                             const SizedBox(height: 12),
//                             _buildRecommendationItem(
//                               icon: Icons.local_offer,
//                               color: const Color(0xFFD4A017),
//                               text: isArabic
//                                   ? 'توصية تسعير: تقديم خصم 10% على "طقم خشبي" سيرفع سرعة المبيعات بمعدل 2.4 ضعفاً.'
//                                   : 'Pricing recommendation: Offering 10% discount on "Wooden Set" will speed up sales by 2.4x.',
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),

//                     // ── Stats Panel ──────────────────────────────────────
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: cardBorderColor, width: 1.5),
//                         color: isDarkMode
//                             ? Colors.white.withValues(alpha: 0.04)
//                             : Colors.black.withValues(alpha: 0.02),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceAround,
//                         children: [
//                           _buildStatItem(
//                             isArabic ? "الأرباح" : "Earnings",
//                             widget.isPending ? "0 JOD" : "1,250 JOD",
//                             Icons.account_balance_wallet_outlined,
//                           ),
//                           _buildStatDivider(),
//                           _buildStatItem(
//                             isArabic ? "التقييم" : "Rating",
//                             widget.isPending ? "—" : "4.9 ★",
//                             Icons.star_outline,
//                           ),
//                           _buildStatDivider(),
//                           _buildStatItem(
//                             isArabic ? "الطلبات" : "Completed",
//                             widget.isPending ? "0" : "24",
//                             Icons.done_all_outlined,
//                           ),
//                           _buildStatDivider(),
//                           _buildStatItem(
//                             isArabic ? "المشاهدات" : "Views",
//                             widget.isPending ? "0" : "3.2K",
//                             Icons.remove_red_eye_outlined,
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 35),

//                     // ── Portfolio Gallery ──────────────────────────────
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           isArabic ? "معرض أعمالك المميزة" : "Your Featured Portfolio",
//                           style: GoogleFonts.arefRuqaa(
//                             color: primaryTextColor,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         TextButton.icon(
//                           onPressed: _addNewWork,
//                           icon: Icon(Icons.add_circle_outline, color: const Color(0xFFD4A017), size: 18),
//                           label: Text(
//                             t('إضافة', 'Add'),
//                             style: TextStyle(color: const Color(0xFFD4A017), fontWeight: FontWeight.bold),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 15),
//                     SizedBox(
//                       height: 160,
//                       child: Scrollbar(
//                         thumbVisibility: true,
//                         child: ListView.builder(
//                           physics: const BouncingScrollPhysics(),
//                           scrollDirection: Axis.horizontal,
//                           itemCount: assets.length + 1,
//                           itemBuilder: (context, index) {
//                             if (index == assets.length) {
//                               return _buildAddWorkCard();
//                             }
//                             return _buildPortfolioCard(assets[index]);
//                           },
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 35),

//                     // ── Quick Shortcuts Cards ──────────────────────────
//                     // 1. My Offers
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       margin: const EdgeInsets.only(bottom: 12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             const Color(0xFFD4A017).withValues(alpha: 0.08),
//                             const Color(0xFFD4A017).withValues(alpha: 0.02),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(
//                           color: const Color(0xFFD4A017).withValues(alpha: 0.25),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFD4A017).withValues(alpha: 0.15),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Icon(Icons.storefront_outlined, color: Color(0xFFD4A017), size: 24),
//                           ),
//                           const SizedBox(width: 14),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   t('إدارة عروضي', 'Manage My Offers'),
//                                   style: GoogleFonts.cairo(
//                                     color: primaryTextColor,
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Text(
//                                   t('منتجات جاهزة، قوالب مخصصة، وخدمات في الموقع', 'Ready-made, custom templates, and on-site services'),
//                                   style: GoogleFonts.cairo(
//                                     color: secondaryTextColor,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                             decoration: BoxDecoration(
//                               gradient: const LinearGradient(
//                                 colors: [Color(0xFFF7B500), Color(0xFFD89A00)],
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: GestureDetector(
//                               onTap: _goToOffers,
//                               child: Text(
//                                 t('فتح', 'Open'),
//                                 style: GoogleFonts.cairo(
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // 2. Custom Templates (already exists)
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       margin: const EdgeInsets.only(bottom: 12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             const Color(0xFFD4A017).withValues(alpha: 0.08),
//                             const Color(0xFFD4A017).withValues(alpha: 0.02),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(
//                           color: const Color(0xFFD4A017).withValues(alpha: 0.25),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFD4A017).withValues(alpha: 0.15),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Icon(Icons.palette_outlined, color: Color(0xFFD4A017), size: 24),
//                           ),
//                           const SizedBox(width: 14),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   t('إدارة قوالب الطلبات المخصصة', 'Manage Custom Order Templates'),
//                                   style: GoogleFonts.cairo(
//                                     color: primaryTextColor,
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Text(
//                                   t('أنشئ قوالب ليتمكن الزبائن من تقديم طلبات مخصصة', 'Create templates for customers to submit custom orders'),
//                                   style: GoogleFonts.cairo(
//                                     color: secondaryTextColor,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                             decoration: BoxDecoration(
//                               gradient: const LinearGradient(
//                                 colors: [Color(0xFFF7B500), Color(0xFFD89A00)],
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: GestureDetector(
//                               onTap: _goToTemplates,
//                               child: Text(
//                                 t('فتح', 'Open'),
//                                 style: GoogleFonts.cairo(
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),

//                     // 3. Exhibitions
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       margin: const EdgeInsets.only(bottom: 12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             const Color(0xFFD4A017).withValues(alpha: 0.08),
//                             const Color(0xFFD4A017).withValues(alpha: 0.02),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(
//                           color: const Color(0xFFD4A017).withValues(alpha: 0.25),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFD4A017).withValues(alpha: 0.15),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Icon(Icons.festival, color: Color(0xFFD4A017), size: 24),
//                           ),
//                           const SizedBox(width: 14),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   t('المعارض والفعاليات', 'Exhibitions & Events'),
//                                   style: GoogleFonts.cairo(
//                                     color: primaryTextColor,
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Text(
//                                   t('شارك في المعارض القادمة أو اعرض معارضك الحالية', 'Participate in upcoming exhibitions or view your current ones'),
//                                   style: GoogleFonts.cairo(
//                                     color: secondaryTextColor,
//                                     fontSize: 12,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                             decoration: BoxDecoration(
//                               gradient: const LinearGradient(
//                                 colors: [Color(0xFFF7B500), Color(0xFFD89A00)],
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: GestureDetector(
//                               onTap: _goToExhibitions,
//                               child: Text(
//                                 t('فتح', 'Open'),
//                                 style: GoogleFonts.cairo(
//                                   color: Colors.black,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 35),

//                     // ── Available Orders ────────────────────────────────
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           isArabic ? "طلبات متاحة لمجالك" : "Available Orders in your field",
//                           style: GoogleFonts.arefRuqaa(
//                             color: primaryTextColor,
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Icon(Icons.bolt, color: const Color(0xFFD4A017), size: 24),
//                       ],
//                     ),
//                     const SizedBox(height: 15),

//                     if (widget.isPending)
//                       Container(
//                         padding: const EdgeInsets.all(20),
//                         margin: const EdgeInsets.only(top: 10),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFD4A017).withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(16),
//                           border: Border.all(
//                             color: const Color(0xFFD4A017).withValues(alpha: 0.3),
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.info_outline, color: Color(0xFFD4A017)),
//                             const SizedBox(width: 15),
//                             Expanded(
//                               child: Text(
//                                 isArabic
//                                     ? "حسابك قيد المراجعة. لن تتمكن من استقبال الطلبات حتى يتم توثيق حسابك بالكامل."
//                                     : "Account pending verification. You cannot receive orders until your account is fully verified.",
//                                 style: TextStyle(color: primaryTextColor, height: 1.5),
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                     else
//                       ListView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: orders.length,
//                         itemBuilder: (context, index) {
//                           final order = orders[index];
//                           return _buildOrderCard(
//                             title: isArabic ? order["titleAr"]! : order["titleEn"]!,
//                             client: order["client"]!,
//                             price: order["price"]!,
//                             time: order["time"]!,
//                             onBid: _submitBid,
//                           );
//                         },
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Helper Widgets ──────────────────────────────────────────────────

//   Widget _buildStatItem(String label, String value, IconData icon) {
//     return Column(
//       children: [
//         Icon(icon, color: const Color(0xFFD4A017), size: 22),
//         const SizedBox(height: 6),
//         Text(
//           value,
//           style: TextStyle(color: primaryTextColor, fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 4),
//         Text(label, style: TextStyle(color: secondaryTextColor, fontSize: 11)),
//       ],
//     );
//   }

//   Widget _buildStatDivider() {
//     return Container(width: 1, height: 40, color: cardBorderColor);
//   }

//   Widget _buildPortfolioCard(String assetPath) {
//     return Container(
//       width: 140,
//       margin: const EdgeInsets.only(left: 16, right: 4),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: cardBorderColor, width: 1.5),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.2),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(16),
//         child: Image.asset(assetPath, fit: BoxFit.cover),
//       ),
//     );
//   }

//   Widget _buildAddWorkCard() {
//     return GestureDetector(
//       onTap: _addNewWork,
//       child: Container(
//         width: 140,
//         margin: const EdgeInsets.only(left: 16, right: 4),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: cardBorderColor, width: 1.5),
//           color: isDarkMode ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.02),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(16),
//           child: BackdropFilter(
//             filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(Icons.add_photo_alternate_outlined, color: const Color(0xFFD4A017), size: 36),
//                 const SizedBox(height: 8),
//                 Text(
//                   isArabic ? "أضف عملاً جديداً" : "Add New Work",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: primaryTextColor, fontSize: 12, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildOrderCard({
//     required String title,
//     required String client,
//     required String price,
//     required String time,
//     required VoidCallback onBid,
//   }) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(22),
//         border: Border.all(color: cardBorderColor, width: 1.5),
//         color: isDarkMode ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.02),
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(20),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//           child: Padding(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         CircleAvatar(
//                           radius: 14,
//                           backgroundColor: const Color(0xFFD4A017).withValues(alpha: 0.12),
//                           child: const Icon(Icons.person, size: 16, color: Color(0xFFD4A017)),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           client,
//                           style: TextStyle(color: secondaryTextColor, fontSize: 12.5, fontWeight: FontWeight.w600),
//                         ),
//                       ],
//                     ),
//                     Text(
//                       time,
//                       style: TextStyle(color: secondaryTextColor.withValues(alpha: 0.6), fontSize: 11),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   title,
//                   style: TextStyle(color: primaryTextColor, fontSize: 15.5, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       price,
//                       style: const TextStyle(color: Color(0xFFD4A017), fontSize: 18, fontWeight: FontWeight.bold),
//                     ),
//                     Container(
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: const Color(0xFFD4A017).withValues(alpha: 0.4), width: 1),
//                         gradient: LinearGradient(
//                           colors: [
//                             const Color(0xFFF7B500).withValues(alpha: 0.1),
//                             const Color(0xFFD89A00).withValues(alpha: 0.02),
//                           ],
//                         ),
//                       ),
//                       child: TextButton(
//                         style: TextButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                         ),
//                         onPressed: onBid,
//                         child: Text(
//                           isArabic ? "تقديم عرض" : "Submit Bid",
//                           style: const TextStyle(color: Color(0xFFD4A017), fontSize: 13, fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _topBarButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(20),
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: topButtonBackground,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: chipBorderColor),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 18, color: topIconColor),
//             if (label.isNotEmpty) ...[
//               const SizedBox(width: 6),
//               Text(
//                 label,
//                 style: TextStyle(color: topIconColor, fontSize: 13, fontWeight: FontWeight.w600),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMetricTile(String title, String value, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: isDarkMode ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.02),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: color.withValues(alpha: 0.2)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: GoogleFonts.cairo(
//               color: secondaryTextColor,
//               fontSize: 11,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: GoogleFonts.cairo(
//               color: color,
//               fontSize: 22,
//               fontWeight: FontWeight.w800,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTrendChip({required IconData icon, required String label, required Color color}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 6),
//           Text(
//             label,
//             style: GoogleFonts.cairo(
//               color: color,
//               fontSize: 11,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRecommendationItem({required IconData icon, required Color color, required String text}) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             color: color.withValues(alpha: 0.12),
//             shape: BoxShape.circle,
//           ),
//           child: Icon(icon, color: color, size: 14),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Text(
//             text,
//             style: GoogleFonts.cairo(
//               color: primaryTextColor.withValues(alpha: 0.85),
//               fontSize: 12,
//               height: 1.5,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
