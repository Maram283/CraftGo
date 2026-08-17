import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../exhibitions/exhibition_registration_screen.dart';
import '../exhibitions/explore_exhibitions_screen.dart';
import 'package:craftgo/services/exhibitions_service.dart';
import '../../services/api_service.dart';
import '../../services/story_service.dart';
import '../../widgets/location_picker_screen.dart';
import '../../app_state.dart';
import 'craftsman_exhibition_detail_screen.dart';
import 'craftsman_stories_screen.dart';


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

  // ── Dashboard story preview ─────────────────────────────────────────────
  List<Map<String, dynamic>> _dashboardStories = [];
  bool _isLoadingStories = true;

  // ── Real profile and dashboard statistics ─────────────────────────────
  Map<String, dynamic>? _profile;
  bool _isLoadingProfile = true;
  String? _profileError;

  Map<String, dynamic>? _aiInsights;
  bool _isLoadingAiInsights = true;
  String? _aiInsightsError;

  double _releasedHireEarnings = 0;
  int _completedHireOrders = 0;

  Map<String, dynamic> get _stats {
    final raw = _profile?['stats'];
    return raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
  }

  double get _earnings =>
      (double.tryParse((_stats['earnings'] ?? 0).toString()) ?? 0) +
          _releasedHireEarnings;

  double? get _rating {
    final raw = _stats['rating'];
    if (raw == null) return null;
    return double.tryParse(raw.toString());
  }

  int get _completedOrders =>
      (int.tryParse((_stats['completedOrders'] ?? 0).toString()) ?? 0) +
          _completedHireOrders;

  int get _views =>
      int.tryParse((_stats['views'] ?? 0).toString()) ?? 0;

  String get _earningsText {
    final value = _earnings;
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    return '${localizeNumber(formatted)} JOD';
  }

  String get _ratingText {
    final value = _rating;
    if (value == null) return '—';
    return localizeNumber(value.toStringAsFixed(1));
  }

  String get _completedText =>
      localizeNumber(_completedOrders.toString());

  String get _viewsText => localizeNumber(_views.toString());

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

  // Prefer the real category returned by the backend profile.
  // Fall back to the category passed from CraftsmanShell only when the API
  // does not provide a usable category value.
  String get _activeCategory {
    final profile = _profile;

    String? readLocalizedCategory(dynamic raw) {
      if (raw == null) return null;

      if (raw is String) {
        final value = raw.trim();
        return value.isEmpty ? null : value;
      }

      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        final candidates = isArabic
            ? [
          map['nameAr'],
          map['titleAr'],
          map['categoryTitleAr'],
          map['ar'],
          map['name'],
          map['title'],
          map['nameEn'],
          map['titleEn'],
        ]
            : [
          map['nameEn'],
          map['titleEn'],
          map['categoryTitleEn'],
          map['en'],
          map['name'],
          map['title'],
          map['nameAr'],
          map['titleAr'],
        ];

        for (final candidate in candidates) {
          final value = candidate?.toString().trim() ?? '';
          if (value.isNotEmpty) return value;
        }
      }

      return null;
    }

    if (profile != null) {
      final directCandidates = <dynamic>[
        profile['primaryCategory'],
        profile['category'],
        profile['craftsmanCategory'],
        isArabic ? profile['categoryTitleAr'] : profile['categoryTitleEn'],
      ];

      for (final candidate in directCandidates) {
        final value = readLocalizedCategory(candidate);
        if (value != null) return value;
      }

      // Support APIs that wrap artisan data inside another object.
      for (final key in ['artisan', 'craftsman', 'user']) {
        final nested = profile[key];
        if (nested is Map) {
          final map = Map<String, dynamic>.from(nested);
          final nestedCandidates = <dynamic>[
            map['primaryCategory'],
            map['category'],
            map['craftsmanCategory'],
            isArabic ? map['categoryTitleAr'] : map['categoryTitleEn'],
          ];
          for (final candidate in nestedCandidates) {
            final value = readLocalizedCategory(candidate);
            if (value != null) return value;
          }
        }
      }
    }

    return isArabic ? widget.categoryTitleAr : widget.categoryTitleEn;
  }


  bool _blockPendingAction() {
    if (!widget.isPending) return false;
    _showPendingActionSheet();
    return true;
  }

  Future<void> _showPendingActionSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: SafeArea(
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: cardBorderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: secondaryTextColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      Icons.hourglass_top_rounded,
                      color: accent,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    t('حسابك قيد المراجعة', 'Account Under Review'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: primaryTextColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'يمكنك استكشاف لوحة الحرفي والتعرّف على الواجهات، لكن تنفيذ هذا الإجراء سيتاح بعد موافقة الإدارة وتفعيل حسابك. عادةً تستغرق المراجعة من 24 إلى 48 ساعة.',
                      'You can explore the artisan dashboard and its screens, but this action will be available after the admin approves and activates your account. Review usually takes 24–48 hours.',
                    ),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: secondaryTextColor,
                      fontSize: 14,
                      height: 1.65,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        t('حسنًا، فهمت', 'Got it'),
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String localizeNumber(String value) {
    if (!isArabic) return value;
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const ar = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    for (int i = 0; i < en.length; i++) {
      value = value.replaceAll(en[i], ar[i]);
    }
    return value;
  }

  // ── Fetch the logged-in artisan profile and real statistics ──────────
  Future<void> _fetchCraftsmanProfile() async {
    if (widget.craftsmanId.trim().isEmpty) {
      if (!mounted) return;
      setState(() {
        _profile = <String, dynamic>{
          'stats': <String, dynamic>{
            'earnings': 0,
            'rating': null,
            'completedOrders': 0,
            'views': 0,
          },
        };
        _isLoadingProfile = false;
        _profileError = null;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _isLoadingProfile = true;
        _profileError = null;
      });
    }

    try {
      final response =
      await ApiService.get('/craftsman/profile/${widget.craftsmanId}');

      if (response.statusCode != 200) {
        throw Exception('Profile request failed: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid artisan profile response');
      }

      if (!mounted) return;
      setState(() {
        _profile = Map<String, dynamic>.from(decoded);
        _isLoadingProfile = false;
        _profileError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        // Safe empty values: never replace missing backend data with demo stats.
        _profile = <String, dynamic>{
          'stats': <String, dynamic>{
            'earnings': 0,
            'rating': null,
            'completedOrders': 0,
            'views': 0,
          },
        };
        _isLoadingProfile = false;
        _profileError = error.toString();
      });
    }
  }

  Future<void> _fetchHireEarnings() async {
    if (widget.craftsmanId.trim().isEmpty) return;

    try {
      final response = await ApiService.get(
        '/payments/artisan/${widget.craftsmanId}/earnings',
      );
      if (response.statusCode != 200) return;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) return;

      final available =
          double.tryParse((decoded['available'] ?? 0).toString()) ?? 0;
      final rawTransactions = decoded['transactions'];
      final completedCount = rawTransactions is List
          ? rawTransactions.where((item) {
        return item is Map && item['escrowStatus'] == 'released';
      }).length
          : 0;

      if (!mounted) return;
      setState(() {
        _releasedHireEarnings = available;
        _completedHireOrders = completedCount;
      });
    } catch (error) {
      debugPrint('Hire earnings error: $error');
    }
  }

  Future<void> _loadUnifiedDashboardData() async {
    await Future.wait([
      _fetchCraftsmanProfile(),
      _fetchHireEarnings(),
    ]);

    if (!mounted) return;
    await _fetchAiInsights();
  }

  Future<void> _fetchAiInsights() async {
    if (widget.craftsmanId.trim().isEmpty || widget.isPending) {
      if (!mounted) return;
      setState(() {
        _aiInsights = null;
        _isLoadingAiInsights = false;
        _aiInsightsError = null;
      });
      return;
    }

    if (mounted) {
      setState(() {
        _isLoadingAiInsights = true;
        _aiInsightsError = null;
      });
    }

    try {
      final response = await ApiService.post(
        '/ai/artisan-dashboard-insights',
        body: {
          'language': isArabic ? 'ar' : 'en',
          'metrics': {
            'earnings': _earnings,
            'completedOrders': _completedOrders,
            'views': _views,
            'rating': _rating,
            'hireEarnings': _releasedHireEarnings,
            'hireCompletedOrders': _completedHireOrders,
          },
        },
      );

      if (response.statusCode != 200) {
        throw Exception('AI insights request failed: ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid AI insights response');
      }

      if (!mounted) return;
      setState(() {
        _aiInsights = Map<String, dynamic>.from(decoded);
        _isLoadingAiInsights = false;
        _aiInsightsError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _aiInsights = null;
        _isLoadingAiInsights = false;
        _aiInsightsError = error.toString();
      });
    }
  }

  // ── Fetch exhibitions (no fake fallback data) ───────────────────
  Future<void> _fetchDashboardExhibitions() async {
    if (mounted) {
      setState(() => _isLoadingExhibitions = true);
    }

    try {
      final list = await ExhibitionsService.getAllExhibitions();

      if (!mounted) return;
      setState(() {
        _exhibitions =
            list.take(3).cast<Map<String, dynamic>>().toList();
        _isLoadingExhibitions = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        // Do not show demo exhibitions when the API fails.
        _exhibitions = <Map<String, dynamic>>[];
        _isLoadingExhibitions = false;
      });
    }
  }

  // ── Calendar helpers ──────────────────────────────────────────────────
  List<DateTime> get _eventDates => <DateTime>[];

  List<Map<String, dynamic>> getEventsForDate(DateTime date) =>
      <Map<String, dynamic>>[];

  // ── Story creation ──────────────────────────────────────────────────
  Future<void> _openStoriesScreen() async {
    if (_blockPendingAction()) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CraftsmanStoriesScreen(
          isArabic: widget.isArabic,
          isDarkMode: widget.isDarkMode,
          artisanId: widget.craftsmanId,
        ),
      ),
    );
    await _fetchDashboardStories();
  }

  void _openStoryCreator() {
    _openStoriesScreen();
  }

  Future<void> _fetchDashboardStories() async {
    if (widget.craftsmanId.trim().isEmpty) {
      if (mounted) setState(() => _isLoadingStories = false);
      return;
    }

    if (mounted) setState(() => _isLoadingStories = true);
    final data = await StoryService.getByArtisan(widget.craftsmanId);
    if (!mounted) return;

    setState(() {
      _dashboardStories = data.take(5).map<Map<String, dynamic>>((raw) {
        final story = Map<String, dynamic>.from(raw);
        return {
          'id': story['id']?.toString() ?? '',
          'textAr': story['textAr']?.toString() ?? '',
          'textEn': (story['textEn'] ?? story['textAr'] ?? '').toString(),
          'image': story['imageUrl']?.toString(),
          'likes': story['likes'] ?? 0,
          'comments': story['commentsCount'] ?? 0,
          'liked': (story['likedBy'] is List) && (story['likedBy'] as List).map((e) => e.toString()).contains(widget.craftsmanId),
          'timeAr': '',
          'timeEn': '',
        };
      }).toList();
      _isLoadingStories = false;
    });
  }

  Future<void> _showDashboardStoryComments(
      Map<String, dynamic> story,
      ) async {
    final storyId = story['id']?.toString() ?? '';
    if (storyId.isEmpty) return;

    final controller = TextEditingController();
    List<Map<String, dynamic>> comments = [];
    bool loading = true;
    bool sending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          Future<void> load() async {
            final data = await StoryService.getComments(storyId);
            if (!sheetContext.mounted) return;
            setSheetState(() {
              comments = data;
              loading = false;
            });
          }

          if (loading && comments.isEmpty) Future.microtask(load);

          Future<void> send() async {
            final value = controller.text.trim();
            if (value.isEmpty || sending) return;
            setSheetState(() => sending = true);

            final created = await StoryService.addComment(storyId, value);
            if (!sheetContext.mounted) return;

            if (created != null) {
              controller.clear();
              setSheetState(() {
                comments.insert(0, created);
                sending = false;
              });
              if (mounted) {
                setState(() {
                  story['comments'] =
                      (int.tryParse((story['comments'] ?? 0).toString()) ?? 0) + 1;
                });
              }
            } else {
              setSheetState(() => sending = false);
            }
          }

          return Directionality(
            textDirection:
            isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: SafeArea(
                child: Container(
                  height: MediaQuery.of(sheetContext).size.height * 0.68,
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                    border: Border.all(color: cardBorderColor),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: secondaryTextColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Icon(Icons.forum_outlined, color: accent),
                            const SizedBox(width: 8),
                            Text(
                              t('التعليقات', 'Comments'),
                              style: GoogleFonts.cairo(
                                color: primaryTextColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: cardBorderColor),
                      Expanded(
                        child: loading
                            ? Center(
                          child: CircularProgressIndicator(color: accent),
                        )
                            : comments.isEmpty
                            ? Center(
                          child: Text(
                            t(
                              'لا توجد تعليقات بعد',
                              'No comments yet',
                            ),
                            style: GoogleFonts.cairo(
                              color: secondaryTextColor,
                            ),
                          ),
                        )
                            : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: comments.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final item = comments[index];
                            final name =
                            (item['userName'] ?? 'User').toString();
                            final avatar =
                                item['profileImage']?.toString() ?? '';
                            return Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor:
                                  accent.withValues(alpha: 0.15),
                                  backgroundImage: avatar.isNotEmpty
                                      ? NetworkImage(avatar)
                                      : null,
                                  child: avatar.isEmpty
                                      ? Text(
                                    name.isEmpty
                                        ? '?'
                                        : name.characters.first,
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? Colors.white.withValues(
                                        alpha: 0.045,
                                      )
                                          : Colors.black.withValues(
                                        alpha: 0.035,
                                      ),
                                      borderRadius:
                                      BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: GoogleFonts.cairo(
                                            color: primaryTextColor,
                                            fontWeight:
                                            FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          (item['text'] ?? '')
                                              .toString(),
                                          style: GoogleFonts.cairo(
                                            color: primaryTextColor,
                                            fontSize: 12,
                                            height: 1.45,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      Divider(height: 1, color: cardBorderColor),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: controller,
                                style:
                                GoogleFonts.cairo(color: primaryTextColor),
                                minLines: 1,
                                maxLines: 3,
                                onSubmitted: (_) => send(),
                                decoration: InputDecoration(
                                  hintText:
                                  t('اكتب تعليقاً...', 'Write a comment...'),
                                  hintStyle: GoogleFonts.cairo(
                                    color: secondaryTextColor,
                                  ),
                                  filled: true,
                                  fillColor: isDarkMode
                                      ? Colors.white.withValues(alpha: 0.045)
                                      : Colors.black.withValues(alpha: 0.035),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              onPressed: sending ? null : send,
                              icon: sending
                                  ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                                  : const Icon(Icons.send_rounded),
                              style: IconButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    controller.dispose();
  }

  void _showStoryViewer(Map<String, dynamic> story) {
    final storyText =
        (isArabic ? story['textAr'] : story['textEn'])?.toString().trim() ?? '';
    final imageUrl = (story['image'] ?? '').toString().trim();
    final isTextOnly = imageUrl.isEmpty;
    final profileImage =
    (_profile?['profileImage'] ?? '').toString().trim();
    final displayName =
    (_profile?['name'] ?? widget.name).toString().trim();

    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (dialogContext) {
        return Directionality(
          textDirection:
          isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
          child: Dialog.fullscreen(
            backgroundColor: Colors.black,
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 72, 16, 28),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight:
                          MediaQuery.of(dialogContext).size.height - 130,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 520),
                            child: Column(
                              mainAxisAlignment: isTextOnly
                                  ? MainAxisAlignment.center
                                  : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (imageUrl.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(22),
                                    child: AspectRatio(
                                      aspectRatio: 4 / 5,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: const Color(0xFF1C2431),
                                          alignment: Alignment.center,
                                          child: const Icon(
                                            Icons.broken_image_outlined,
                                            color: Colors.white54,
                                            size: 54,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (storyText.isNotEmpty) ...[
                                  SizedBox(height: isTextOnly ? 0 : 18),
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(isTextOnly ? 22 : 18),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1C2431),
                                      borderRadius: BorderRadius.circular(
                                        isTextOnly ? 24 : 18,
                                      ),
                                      border: Border.all(
                                        color: isTextOnly
                                            ? accent.withValues(alpha: 0.30)
                                            : Colors.white.withValues(alpha: 0.10),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                      children: [
                                        if (isTextOnly) ...[
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 22,
                                                backgroundColor:
                                                const Color(0xFF141B26),
                                                backgroundImage:
                                                profileImage.isNotEmpty
                                                    ? NetworkImage(profileImage)
                                                    : null,
                                                child: profileImage.isEmpty
                                                    ? Icon(
                                                  Icons.person_outline,
                                                  color: accent,
                                                )
                                                    : null,
                                              ),
                                              const SizedBox(width: 11),
                                              Expanded(
                                                child: Text(
                                                  displayName.isEmpty
                                                      ? t('حرفي', 'Artisan')
                                                      : displayName,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.cairo(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                Icons.format_quote_rounded,
                                                color: accent,
                                                size: 28,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 22),
                                        ],
                                        Text(
                                          storyText,
                                          textDirection: isArabic
                                              ? ui.TextDirection.rtl
                                              : ui.TextDirection.ltr,
                                          textAlign: isArabic
                                              ? TextAlign.right
                                              : TextAlign.left,
                                          softWrap: true,
                                          style: GoogleFonts.cairo(
                                            color: Colors.white,
                                            fontSize: isTextOnly ? 18 : 16,
                                            height: isTextOnly ? 1.8 : 1.7,
                                            fontWeight: isTextOnly
                                                ? FontWeight.w500
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                StatefulBuilder(
                                  builder: (statsContext, setStatsState) {
                                    final liked = story['liked'] == true;
                                    final likes = int.tryParse(
                                      (story['likes'] ?? 0).toString(),
                                    ) ??
                                        0;
                                    final comments = int.tryParse(
                                      (story['comments'] ?? 0).toString(),
                                    ) ??
                                        0;

                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF141B26),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.08),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          IconButton(
                                            tooltip: t('إعجاب', 'Like'),
                                            onPressed: () async {
                                              final storyId =
                                              (story['id'] ?? '').toString();
                                              final result =
                                              await StoryService.toggleLike(
                                                storyId,
                                              );
                                              if (result != null) {
                                                story['liked'] =
                                                    result['liked'] == true;
                                                story['likes'] =
                                                    result['likes'] ?? likes;
                                                setStatsState(() {});
                                                if (mounted) setState(() {});
                                              }
                                            },
                                            icon: Icon(
                                              liked
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              size: 20,
                                              color: liked
                                                  ? Colors.redAccent
                                                  : Colors.white70,
                                            ),
                                          ),
                                          Text(
                                            '$likes',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            tooltip: t('تعليقات', 'Comments'),
                                            onPressed: () async {
                                              await _showDashboardStoryComments(
                                                story,
                                              );
                                              setStatsState(() {});
                                            },
                                            icon: const Icon(
                                              Icons.chat_bubble_outline,
                                              size: 20,
                                              color: Colors.white70,
                                            ),
                                          ),
                                          Text(
                                            '$comments',
                                            style: const TextStyle(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          const Spacer(),
                                          Flexible(
                                            child: Text(
                                              isArabic
                                                  ? (story['timeAr'] ?? '')
                                                  .toString()
                                                  : (story['timeEn'] ?? '')
                                                  .toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white54,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final storyId =
                                    (story['id'] ?? '').toString().trim();
                                    if (storyId.isEmpty) return;

                                    final confirmed = await showDialog<bool>(
                                      context: dialogContext,
                                      builder: (confirmContext) => AlertDialog(
                                        backgroundColor: const Color(0xFF1C2431),
                                        title: Text(
                                          t('حذف القصة', 'Delete Story'),
                                          style: GoogleFonts.cairo(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Text(
                                          t(
                                            'هل أنت متأكد من حذف هذه القصة؟',
                                            'Are you sure you want to delete this story?',
                                          ),
                                          style: GoogleFonts.cairo(
                                            color: Colors.white70,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(confirmContext, false),
                                            child: Text(t('إلغاء', 'Cancel')),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(confirmContext, true),
                                            child: Text(
                                              t('حذف', 'Delete'),
                                              style: const TextStyle(
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirmed != true) return;

                                    final deleted =
                                    await StoryService.deleteStory(storyId);
                                    if (!mounted) return;
                                    if (!dialogContext.mounted) return;

                                    if (deleted) {
                                      Navigator.pop(dialogContext);
                                      setState(() {
                                        _dashboardStories.removeWhere(
                                              (item) =>
                                          item['id']?.toString() == storyId,
                                        );
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            t('تم حذف القصة', 'Story deleted'),
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            t(
                                              'فشل حذف القصة',
                                              'Failed to delete story',
                                            ),
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                  label: Text(
                                    t('حذف القصة', 'Delete Story'),
                                    style: GoogleFonts.cairo(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(50),
                                    side: const BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 12,
                    start: 12,
                    child: IconButton.filled(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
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
                  if (_blockPendingAction()) return;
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
        if (_blockPendingAction()) return;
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
                      if (_blockPendingAction()) return;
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
    if (_blockPendingAction()) return;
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Icon(
                Icons.event_busy_outlined,
                color: secondaryTextColor,
                size: 34,
              ),
              const SizedBox(height: 10),
              Text(
                t(
                  'لا توجد دعوات أو فعاليات مرتبطة بحسابك حتى الآن',
                  'No invites or events are linked to your account yet',
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  color: secondaryTextColor,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  // ── Stories section ──────────────────────────────────────────────────
  List<Map<String, dynamic>> get _myStories => _dashboardStories;

  Widget _buildStoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              t('قصصي والتحديثات', 'My Stories & Feed'),
              style: GoogleFonts.cairo(
                color: primaryTextColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: _openStoriesScreen,
              child: Text(
                t('عرض التحديثات', 'View Feed'),
                style: GoogleFonts.cairo(
                  color: accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 94,
          child: _isLoadingStories
              ? Align(
            alignment: isArabic ? Alignment.centerRight : Alignment.centerLeft,
            child: SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: accent,
              ),
            ),
          )
              : ListView(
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
                image: story['image']?.toString(),
                storyText: (isArabic ? story['textAr'] : story['textEn'])
                    ?.toString(),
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
    String? storyText,
  }) {
    final imageUrl = (image ?? '').trim();
    final hasImage = imageUrl.isNotEmpty;
    final hasText = (storyText ?? '').trim().isNotEmpty;
    final profileImage =
    (_profile?['profileImage'] ?? '').toString().trim();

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
                  color: isAdd ? accent : accent.withValues(alpha: 0.72),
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
                    : ClipOval(
                  child: hasImage
                      ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _buildTextStoryCircle(
                          profileImage: profileImage,
                          hasText: hasText,
                        ),
                  )
                      : _buildTextStoryCircle(
                    profileImage: profileImage,
                    hasText: hasText,
                  ),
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

  Widget _buildTextStoryCircle({
    required String profileImage,
    required bool hasText,
  }) {
    if (profileImage.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            profileImage,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFF1C2431),
              alignment: Alignment.center,
              child: Icon(
                hasText ? Icons.format_quote_rounded : Icons.person_outline,
                color: accent,
                size: 25,
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              margin: const EdgeInsets.all(3),
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: const Color(0xFF1C2431),
                shape: BoxShape.circle,
                border: Border.all(color: accent, width: 1),
              ),
              child: Icon(
                Icons.format_quote_rounded,
                color: accent,
                size: 12,
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      color: const Color(0xFF1C2431),
      alignment: Alignment.center,
      child: Icon(
        hasText ? Icons.format_quote_rounded : Icons.person_outline,
        color: accent,
        size: 26,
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
    _loadUnifiedDashboardData();
    _fetchDashboardExhibitions();
    _fetchDashboardStories();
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
    final activeCategory = _activeCategory;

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
                  // ── Top bar: Language + Theme toggles ───────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Language toggle
                      GestureDetector(
                        onTap: widget.onToggleLanguage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: cardBorderColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.language, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                isArabic ? 'EN' : 'عر',
                                style: TextStyle(
                                  color: primaryTextColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Dark mode toggle
                      GestureDetector(
                        onTap: widget.onToggleTheme,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: cardBorderColor),
                          ),
                          child: Icon(
                            isDarkMode
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            color: accent,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (widget.isPending) ...[
                    GestureDetector(
                      onTap: _showPendingActionSheet,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.visibility_outlined, color: accent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                t(
                                  'أنت الآن في وضع الاستكشاف. يمكنك مشاهدة الواجهات، وسيُفتح التفاعل بعد تفعيل الحساب.',
                                  'You are in preview mode. You can explore the screens, and actions will unlock after account approval.',
                                ),
                                style: GoogleFonts.cairo(
                                  color: primaryTextColor,
                                  fontSize: 12.5,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.lock_outline, color: accent, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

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
                        child: CircleAvatar(
                          backgroundColor: const Color(0xFF1C2431),
                          backgroundImage: ((_profile?['profileImage'] ?? '').toString().trim().isNotEmpty)
                              ? NetworkImage((_profile!['profileImage']).toString())
                              : null,
                          child: ((_profile?['profileImage'] ?? '').toString().trim().isEmpty)
                              ? const Icon(
                            Icons.person,
                            color: Color(0xFFD4A017),
                            size: 32,
                          )
                              : null,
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
                                    // Always read from AppState so the real registered name shows
                                    context.watch<AppState>().userName ?? widget.name,
                                    style: TextStyle(
                                      color: primaryTextColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                // if (widget.isVerified) ...[
                                //   const SizedBox(width: 6),
                                //   const Icon(Icons.verified,
                                //       color: Color(0xFFD4A017), size: 18),
                                // ],
                              ],
                            ),
                            // City: only show if not empty AND not pending
                            if (widget.city.isNotEmpty) ...[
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
                                ],
                              ),
                            ],
                            // Experience: only show if not empty AND not pending
                            if (!widget.isPending &&
                                widget.experience.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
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
                              ),
                            ],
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
                  if (_isLoadingProfile)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border:
                        Border.all(color: cardBorderColor, width: 1.5),
                        color: surfaceColor,
                      ),
                      child: Center(
                        child: CircularProgressIndicator(color: accent),
                      ),
                    )
                  else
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
                            _earningsText,
                            Icons.account_balance_wallet_outlined,
                          ),
                          _buildStatDivider(),
                          _buildStatItem(
                            t("التقييم", "Rating"),
                            _ratingText,
                            Icons.star_outline,
                          ),
                          _buildStatDivider(),
                          _buildStatItem(
                            t("مكتمل", "Completed"),
                            _completedText,
                            Icons.done_all_outlined,
                          ),
                          _buildStatDivider(),
                          _buildStatItem(
                            t("مشاهدات", "Views"),
                            _viewsText,
                            Icons.remove_red_eye_outlined,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),

                  // ── AI Insights ──────────────────────────────────────
                  _buildAiInsightsCard(),
                  const SizedBox(height: 24),

                  // ── Stories ─────────────────────────────────────────
                  _buildStoriesSection(),
                  const SizedBox(height: 24),

                  // ── Map / Exhibitions ───────────────────────────────
                  _buildMapSection(),
                  const SizedBox(height: 24),

                  // ── Calendar ─────────────────────────────────────────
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

  Widget _buildAiInsightsCard() {
    final data = _aiInsights;
    final summary = (data?['summary'] ?? '').toString().trim();
    final label = (data?['performanceLabel'] ?? '').toString().trim();

    final highlights = data?['highlights'] is List
        ? List<dynamic>.from(data!['highlights'])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .take(3)
        .toList()
        : <String>[];

    final recommendations = data?['recommendations'] is List
        ? List<dynamic>.from(data!['recommendations'])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .take(3)
        .toList()
        : <String>[];

    final metrics = data?['metrics'] is Map
        ? Map<String, dynamic>.from(data!['metrics'])
        : <String, dynamic>{};

    final source = (data?['source'] ?? '').toString();
    final isGroq = source == 'groq';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: 0.3),
          width: 1.5,
        ),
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
                child: Icon(Icons.auto_awesome, color: accent, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  t('رؤى الذكاء الاصطناعي', 'AI Insights'),
                  style: GoogleFonts.cairo(
                    color: primaryTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!_isLoadingAiInsights && data != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isGroq ? Colors.green : accent)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isGroq ? 'Groq AI' : t('بيانات حقيقية', 'Real Data'),
                    style: GoogleFonts.cairo(
                      color: isGroq ? Colors.green : accent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (_isLoadingAiInsights)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: CircularProgressIndicator(color: accent, strokeWidth: 2.5),
              ),
            )
          else if (_aiInsightsError != null)
            Column(
              children: [
                Center(
                  child: Icon(
                    Icons.cloud_off_outlined,
                    color: secondaryTextColor,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    t(
                      'تعذر تحميل التحليل حالياً',
                      'Could not load AI insights right now',
                    ),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: primaryTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: _fetchAiInsights,
                    icon: Icon(Icons.refresh_rounded, color: accent),
                    label: Text(
                      t('إعادة المحاولة', 'Retry'),
                      style: GoogleFonts.cairo(
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else if (data == null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    t(
                      'ستظهر الرؤى بعد تفعيل الحساب وبدء استقبال بيانات حقيقية.',
                      'Insights will appear after the account is active and real data is collected.',
                    ),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      color: secondaryTextColor,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
              )
            else ...[
                if (label.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: Text(
                      label,
                      style: GoogleFonts.cairo(
                        color: accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    summary,
                    style: GoogleFonts.cairo(
                      color: primaryTextColor,
                      fontSize: 13,
                      height: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (metrics.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          t('المشاهدات', 'Views'),
                          _viewsText,
                          accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          t('الطلبات', 'Completed'),
                          _completedText,
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricTile(
                          t('الأرباح', 'Earnings'),
                          _earningsText,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
                if (highlights.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    t('أبرز النتائج', 'Highlights'),
                    style: GoogleFonts.cairo(
                      color: primaryTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...highlights.map(
                        (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_graph_rounded, color: accent, size: 17),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: GoogleFonts.cairo(
                                color: secondaryTextColor,
                                fontSize: 12,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (recommendations.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    t('اقتراحات لتحسين الأداء', 'Recommended Actions'),
                    style: GoogleFonts.cairo(
                      color: primaryTextColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...recommendations.map(
                        (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            color: accent,
                            size: 17,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: GoogleFonts.cairo(
                                color: secondaryTextColor,
                                fontSize: 12,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                  child: IconButton(
                    tooltip: t('تحديث التحليل', 'Refresh insights'),
                    onPressed: _fetchAiInsights,
                    icon: Icon(Icons.refresh_rounded, color: accent, size: 20),
                  ),
                ),
              ],
        ],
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
