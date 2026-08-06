import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';

enum CraftsmanStatus { confirmed, standby, absent }

class ExhibitionCraftsman {
  final String id;
  final String nameAr;
  final String nameEn;
  final String specialtyAr;
  final String specialtyEn;
  final String city;
  final double rating;
  final int commitmentScore;
  final double distanceKm;
  final String phone;
  CraftsmanStatus status;
  int? standbyOrder;
  bool respondedToAlert;

  ExhibitionCraftsman({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.specialtyAr,
    required this.specialtyEn,
    required this.city,
    required this.rating,
    required this.commitmentScore,
    required this.distanceKm,
    required this.phone,
    this.status = CraftsmanStatus.confirmed,
    this.standbyOrder,
    this.respondedToAlert = false,
  });

  double aiMatchScore(ExhibitionCraftsman missing) {
    double score = 0;
    if (specialtyAr == missing.specialtyAr) score += 50;
    score += (rating / 5.0) * 20;
    score += (commitmentScore / 100.0) * 20;
    score += max(0, (1 - distanceKm / 100)) * 10;
    return score;
  }
}

class AbsenceAlert {
  final String craftsmanId;
  final String reason;
  final DateTime reportedAt;
  bool resolved;
  AbsenceAlert({
    required this.craftsmanId,
    required this.reason,
    required this.reportedAt,
    this.resolved = false,
  });
}

class ExhibitionCapacityScreen extends StatefulWidget {
  final String exhibitionName;
  final int maxCapacity;

  const ExhibitionCapacityScreen({
    super.key,
    required this.exhibitionName,
    this.maxCapacity = 10,
  });

  @override
  State<ExhibitionCapacityScreen> createState() =>
      _ExhibitionCapacityScreenState();
}

class _ExhibitionCapacityScreenState extends State<ExhibitionCapacityScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _aiCtrl;
  late Animation<double> _pulseAnim;
  late Animation<double> _aiAnim;

  int _tabIndex = 0;
  bool _isAiAnalyzing = false;
  String _aiInsight = '';
  AbsenceAlert? _activeAlert;
  ExhibitionCraftsman? _suggestedReplacement;
  late List<ExhibitionCraftsman> _craftsmen;

  String t(String ar, String en, AppState state) => state.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _aiCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _aiAnim = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _aiCtrl, curve: Curves.easeOut));
    _craftsmen = _generateMockCraftsmen();
  }

  List<ExhibitionCraftsman> _generateMockCraftsmen() {
    return [
      ExhibitionCraftsman(id: '1', nameAr: 'أحمد الحداد', nameEn: 'Ahmad Al-Haddad', specialtyAr: 'نجارة', specialtyEn: 'Carpentry', city: 'عمان', rating: 4.9, commitmentScore: 95, distanceKm: 5, phone: '+962 79 111 2233', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '2', nameAr: 'سارة الزهراني', nameEn: 'Sara Al-Zahrani', specialtyAr: 'مجوهرات', specialtyEn: 'Jewelry', city: 'عمان', rating: 4.8, commitmentScore: 90, distanceKm: 8, phone: '+962 79 222 3344', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '3', nameAr: 'محمد العمري', nameEn: 'Mohammad Al-Omari', specialtyAr: 'فخار', specialtyEn: 'Pottery', city: 'الزرقاء', rating: 4.7, commitmentScore: 88, distanceKm: 22, phone: '+962 78 333 4455', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '4', nameAr: 'ريم الخالدي', nameEn: 'Reem Al-Khalidi', specialtyAr: 'نسيج', specialtyEn: 'Weaving', city: 'عمان', rating: 4.6, commitmentScore: 92, distanceKm: 12, phone: '+962 77 444 5566', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '5', nameAr: 'خالد الشمري', nameEn: 'Khalid Al-Shamri', specialtyAr: 'خزف', specialtyEn: 'Ceramics', city: 'اربد', rating: 4.5, commitmentScore: 80, distanceKm: 85, phone: '+962 79 555 6677', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '6', nameAr: 'نور الدين السعيد', nameEn: 'Nour Al-Saeed', specialtyAr: 'رسم', specialtyEn: 'Painting', city: 'عمان', rating: 4.9, commitmentScore: 97, distanceKm: 6, phone: '+962 78 666 7788', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '7', nameAr: 'هيام القاسم', nameEn: 'Hayam Al-Qasem', specialtyAr: 'تطريز', specialtyEn: 'Embroidery', city: 'عمان', rating: 4.7, commitmentScore: 85, distanceKm: 9, phone: '+962 79 777 8899', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '8', nameAr: 'يوسف المصري', nameEn: 'Yousef Al-Masri', specialtyAr: 'نحاسيات', specialtyEn: 'Copperwork', city: 'السلط', rating: 4.4, commitmentScore: 78, distanceKm: 35, phone: '+962 77 888 9900', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '9', nameAr: 'لمياء الحسن', nameEn: 'Lamia Al-Hassan', specialtyAr: 'صباغة', specialtyEn: 'Dyeing', city: 'عمان', rating: 4.6, commitmentScore: 88, distanceKm: 11, phone: '+962 79 999 0011', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '10', nameAr: 'عمر الصافي', nameEn: 'Omar Al-Safi', specialtyAr: 'جلديات', specialtyEn: 'Leatherwork', city: 'عمان', rating: 4.8, commitmentScore: 93, distanceKm: 7, phone: '+962 78 100 1122', status: CraftsmanStatus.confirmed),
      ExhibitionCraftsman(id: '11', nameAr: 'فاطمة النجار', nameEn: 'Fatima Al-Najjar', specialtyAr: 'نجارة', specialtyEn: 'Carpentry', city: 'عمان', rating: 4.7, commitmentScore: 91, distanceKm: 4, phone: '+962 79 201 1234', status: CraftsmanStatus.standby, standbyOrder: 1),
      ExhibitionCraftsman(id: '12', nameAr: 'باسم قطيشات', nameEn: 'Basem Qateeshat', specialtyAr: 'فخار', specialtyEn: 'Pottery', city: 'الزرقاء', rating: 4.5, commitmentScore: 87, distanceKm: 25, phone: '+962 77 302 5678', status: CraftsmanStatus.standby, standbyOrder: 2),
      ExhibitionCraftsman(id: '13', nameAr: 'روان الطراونة', nameEn: 'Rawan Al-Tarawneh', specialtyAr: 'مجوهرات', specialtyEn: 'Jewelry', city: 'عمان', rating: 4.9, commitmentScore: 96, distanceKm: 3, phone: '+962 79 403 9012', status: CraftsmanStatus.standby, standbyOrder: 3),
      ExhibitionCraftsman(id: '14', nameAr: 'تامر ابو خضر', nameEn: 'Tamer Abu Khudur', specialtyAr: 'خزف', specialtyEn: 'Ceramics', city: 'اربد', rating: 4.3, commitmentScore: 75, distanceKm: 90, phone: '+962 78 504 3456', status: CraftsmanStatus.standby, standbyOrder: 4),
      ExhibitionCraftsman(id: '15', nameAr: 'سلمى البطاينة', nameEn: 'Salma Al-Bataineh', specialtyAr: 'نسيج', specialtyEn: 'Weaving', city: 'عمان', rating: 4.6, commitmentScore: 89, distanceKm: 14, phone: '+962 77 605 7890', status: CraftsmanStatus.standby, standbyOrder: 5),
    ];
  }

  List<ExhibitionCraftsman> get _confirmed =>
      _craftsmen.where((c) => c.status == CraftsmanStatus.confirmed).toList();
  List<ExhibitionCraftsman> get _standby {
    final list = _craftsmen.where((c) => c.status == CraftsmanStatus.standby).toList();
    list.sort((a, b) => (a.standbyOrder ?? 99).compareTo(b.standbyOrder ?? 99));
    return list;
  }

  bool get isFull => _confirmed.length >= widget.maxCapacity;
  double get fillPercent => _confirmed.length / widget.maxCapacity;

  Future<void> _runAiAnalysis() async {
    setState(() { _isAiAnalyzing = true; _aiInsight = ''; });
    _aiCtrl.forward(from: 0);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final appState = context.read<AppState>();
    final int highRisk = _confirmed.where((c) => c.commitmentScore < 85).length;
    final List<ExhibitionCraftsman> distant = _confirmed.where((c) => c.distanceKm > 50).toList();
    String insight;
    if (appState.isArabic) {
      insight = 'تحليل الذكاء الاصطناعي:\n\n'
          '• ${_confirmed.length} حرفي مؤكد من اصل ${widget.maxCapacity}\n'
          '• ${_standby.length} في قائمة الاحتياط\n'
          '• $highRisk حرفي لديهم سجل التزام اقل من 85% ← خطر غياب\n'
          '${distant.isNotEmpty ? "• ${distant.map((c) => c.nameAr).join("، ")} يقعون على بعد اكثر من 50 كم\n" : ""}'
          '\n توصية: اضف ${max(0, 3 - _standby.length)} احتياطي اضافي';
    } else {
      insight = 'AI Analysis:\n\n'
          '• ${_confirmed.length} confirmed of ${widget.maxCapacity} max\n'
          '• ${_standby.length} on standby\n'
          '• $highRisk craftsmen have commitment below 85% ← absence risk\n'
          '${distant.isNotEmpty ? "• ${distant.map((c) => c.nameEn).join(", ")} are 50+ km away\n" : ""}'
          '\n Recommendation: Add ${max(0, 3 - _standby.length)} more standby members';
    }
    if (mounted) setState(() { _isAiAnalyzing = false; _aiInsight = insight; });
  }

  void _reportAbsence(ExhibitionCraftsman craftsman) {
    final appState = context.read<AppState>();
    setState(() { craftsman.status = CraftsmanStatus.absent; });
    _activeAlert = AbsenceAlert(craftsmanId: craftsman.id, reason: t('اعتذار مفاجئ', 'Sudden cancellation', appState), reportedAt: DateTime.now());
    final standbyList = _standby.toList();
    if (standbyList.isNotEmpty) {
      standbyList.sort((a, b) => b.aiMatchScore(craftsman).compareTo(a.aiMatchScore(craftsman)));
      _suggestedReplacement = standbyList.first;
    }
    setState(() {});
    _showAbsenceDialog(craftsman);
  }

  void _showAbsenceDialog(ExhibitionCraftsman absent) {
    final appState = context.read<AppState>();
    showDialog(
      context: context, barrierDismissible: false,
      builder: (ctx) => _AbsenceAlertDialog(
        absent: absent, suggested: _suggestedReplacement,
        onConfirm: () { Navigator.pop(ctx); if (_suggestedReplacement != null) _promoteStandby(_suggestedReplacement!); },
        onSkip: () => Navigator.pop(ctx),
      ),
    );
  }

  void _promoteStandby(ExhibitionCraftsman standby) {
    final appState = context.read<AppState>();
    setState(() {
      standby.status = CraftsmanStatus.confirmed;
      standby.standbyOrder = null;
      int order = 1;
      for (final c in _standby) { c.standbyOrder = order++; }
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: Text('${t('تمت ترقية', 'Promoted', appState)} ${appState.isArabic ? standby.nameAr : standby.nameEn}', style: GoogleFonts.cairo(color: Colors.white)),
      duration: const Duration(seconds: 4),
    ));
  }

  @override
  void dispose() { _pulseCtrl.dispose(); _aiCtrl.dispose(); super.dispose(); }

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
          backgroundColor: surface, elevation: 0,
          leading: IconButton(icon: Icon(Icons.arrow_back_ios_new, color: text, size: 20), onPressed: () => Navigator.pop(context)),
          title: Column(children: [
            Text(widget.exhibitionName, style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(t('ادارة الطاقة الاستيعابية', 'Capacity Management', appState), style: GoogleFonts.cairo(color: dim, fontSize: 11)),
          ]),
          centerTitle: true,
          actions: [IconButton(
            icon: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (c, ch) => Transform.scale(scale: _isAiAnalyzing ? _pulseAnim.value : 1.0, child: ch),
              child: Icon(Icons.auto_awesome, color: _isAiAnalyzing ? Colors.purpleAccent : accent),
            ),
            onPressed: _runAiAnalysis,
          )],
        ),
        body: Column(children: [
          _buildCapacityHeader(appState),
          _buildTabBar(appState),
          Expanded(child: IndexedStack(index: _tabIndex, children: [
            _buildConfirmedList(appState),
            _buildStandbyList(appState),
            _buildAlertsTab(appState),
          ])),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _runAiAnalysis,
          backgroundColor: Colors.purpleAccent,
          icon: AnimatedBuilder(animation: _pulseAnim, builder: (c, ch) => Transform.scale(scale: _isAiAnalyzing ? _pulseAnim.value : 1.0, child: ch!), child: const Icon(Icons.auto_awesome, color: Colors.white)),
          label: Text(t('تحليل AI', 'AI Analysis', appState), style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildCapacityHeader(AppState appState) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final accent = const Color(0xFFD4A017);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isFull ? [const Color(0xFF7B0000), const Color(0xFF1C0000)] : [accent.withValues(alpha: 0.15), const Color(0xFF0D1420)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isFull ? Colors.redAccent.withValues(alpha: 0.4) : accent.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isFull ? t('المعرض ممتلئ', 'Exhibition Full', appState) : t('مقاعد متاحة', 'Seats Available', appState),
                style: GoogleFonts.cairo(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(isFull ? t('التسجيل الجديد ← قائمة الاحتياط', 'New registrations → Standby', appState) : t('${widget.maxCapacity - _confirmed.length} مقعد متبقي', '${widget.maxCapacity - _confirmed.length} seats left', appState),
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12)),
          ])),
          SizedBox(width: 70, height: 70, child: Stack(alignment: Alignment.center, children: [
            CircularProgressIndicator(value: fillPercent.clamp(0.0, 1.0), strokeWidth: 7, backgroundColor: Colors.white.withValues(alpha: 0.1), valueColor: AlwaysStoppedAnimation<Color>(isFull ? Colors.redAccent : accent)),
            Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${_confirmed.length}', style: GoogleFonts.cairo(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              Text('/${widget.maxCapacity}', style: GoogleFonts.cairo(color: Colors.white54, fontSize: 10)),
            ]),
          ])),
        ]),
        const SizedBox(height: 16),
        _buildSeatGrid(),
        const SizedBox(height: 12),
        Row(children: [
          _buildLegend(isFull ? Colors.redAccent : accent, t('مؤكد', 'Confirmed', appState)),
          const SizedBox(width: 16), _buildLegend(Colors.amber, t('احتياط', 'Standby', appState)),
          const SizedBox(width: 16), _buildLegend(Colors.white.withValues(alpha: 0.2), t('متاح', 'Available', appState)),
        ]),
        if (_aiInsight.isNotEmpty) ...[
          const SizedBox(height: 12),
          AnimatedBuilder(animation: _aiAnim, builder: (c, ch) => Opacity(opacity: _aiAnim.value, child: ch!), child: Container(
            width: double.infinity, padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.purpleAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3))),
            child: Text(_aiInsight, style: GoogleFonts.cairo(color: Colors.white, fontSize: 11, height: 1.6)),
          )),
        ],
        if (_isAiAnalyzing) ...[
          const SizedBox(height: 12),
          Row(children: [
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.purpleAccent))),
            const SizedBox(width: 8),
            Text(t('الذكاء الاصطناعي يحلل...', 'AI analyzing...', appState), style: GoogleFonts.cairo(color: Colors.purpleAccent, fontSize: 12)),
          ]),
        ],
      ]),
    );
  }

  Widget _buildSeatGrid() {
    final total = widget.maxCapacity + _standby.length;
    final accent = const Color(0xFFD4A017);
    return Wrap(spacing: 4, runSpacing: 4, children: List.generate(total, (i) {
      Color color;
      if (i < _confirmed.length) {
        color = isFull ? Colors.redAccent : accent;
      } else if (i < widget.maxCapacity) {
        color = Colors.white.withValues(alpha: 0.15);
      } else {
        color = Colors.amber.withValues(alpha: 0.6);
      }
      return AnimatedContainer(duration: Duration(milliseconds: 300 + (i * 30)), width: 20, height: 20,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)));
    }));
  }

  Widget _buildLegend(Color color, String label) {
    return Row(children: [
      Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 4),
      Text(label, style: GoogleFonts.cairo(color: Colors.white70, fontSize: 11)),
    ]);
  }

  Widget _buildTabBar(AppState appState) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final accent = const Color(0xFFD4A017);

    final tabs = [
      (Icons.verified_user_outlined, t('مؤكدون', 'Confirmed', appState), _confirmed.length, Colors.green),
      (Icons.hourglass_empty, t('احتياط', 'Standby', appState), _standby.length, Colors.amber),
      (Icons.notifications_active_outlined, t('تنبيهات', 'Alerts', appState), _activeAlert != null ? 1 : 0, Colors.redAccent),
    ];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Row(children: tabs.asMap().entries.map((entry) {
        final i = entry.key; final tab = entry.value; final selected = _tabIndex == i;
        return Expanded(child: GestureDetector(onTap: () => setState(() => _tabIndex = i), child: AnimatedContainer(
          duration: const Duration(milliseconds: 250), margin: const EdgeInsets.all(4), padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: selected ? accent : Colors.transparent, borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            Stack(alignment: Alignment.topRight, children: [
              Icon(tab.$1, color: selected ? Colors.black : dim, size: 20),
              if (tab.$3 > 0) Container(width: 14, height: 14, decoration: BoxDecoration(color: tab.$4, shape: BoxShape.circle),
                  child: Center(child: Text('${tab.$3}', style: const TextStyle(color: Colors.white, fontSize: 8)))),
            ]),
            const SizedBox(height: 2),
            Text(tab.$2, style: GoogleFonts.cairo(color: selected ? Colors.black : dim, fontSize: 11, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ]),
        )));
      }).toList()),
    );
  }

  Widget _buildConfirmedList(AppState appState) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;

    final absent = _craftsmen.where((c) => c.status == CraftsmanStatus.absent).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      if (absent.isNotEmpty) ...[
        _sectionHeader(Icons.warning_amber_rounded, t('غائبون (${absent.length})', 'Absent (${absent.length})', appState), Colors.redAccent),
        ...absent.map((c) => _craftsmanCard(c, appState, isAbsent: true)),
        const SizedBox(height: 12),
      ],
      _sectionHeader(Icons.check_circle_outline, t('مؤكدون (${_confirmed.length}/${widget.maxCapacity})', 'Confirmed (${_confirmed.length}/${widget.maxCapacity})', appState), Colors.green),
      ..._confirmed.map((c) => _craftsmanCard(c, appState)),
    ]);
  }

  Widget _buildStandbyList(AppState appState) {
    if (_standby.isEmpty) return _emptyState(appState, Icons.hourglass_empty, t('لا يوجد احتياط بعد', 'No standby yet', appState), t('يمكن للحرفيين التسجيل كاحتياط عندما يمتلئ المعرض', 'Craftsmen can join standby when exhibition is full', appState));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.amber.withValues(alpha: 0.3))),
        child: Row(children: [
          const Icon(Icons.auto_awesome, color: Colors.amber, size: 18), const SizedBox(width: 8),
          Expanded(child: Text(t('الترتيب مدعوم بالذكاء الاصطناعي — التخصص، التقييم، الالتزام، المسافة', 'AI-powered ordering — specialty, rating, commitment, distance', appState), style: GoogleFonts.cairo(color: Colors.amber, fontSize: 11))),
        ]),
      ),
      const SizedBox(height: 12),
      ..._standby.asMap().entries.map((e) => _standbyCard(e.value, e.key + 1, appState)),
    ]);
  }

  Widget _buildAlertsTab(AppState appState) {
    if (_activeAlert == null) return _emptyState(appState, Icons.notifications_none, t('لا يوجد تنبيهات', 'No alerts', appState), t('ستظهر هنا تنبيهات الغياب والاستبدال', 'Absence and replacement alerts appear here', appState));
    final absent = _craftsmen.firstWhere((c) => c.id == _activeAlert!.craftsmanId);
    return ListView(padding: const EdgeInsets.all(16), children: [
      _alertCard(absent, appState),
      if (_suggestedReplacement != null) ...[const SizedBox(height: 12), _aiRecommendationCard(_suggestedReplacement!, absent, appState)],
      const SizedBox(height: 16),
      _alertTimeline(appState),
    ]);
  }

  Widget _sectionHeader(IconData icon, String title, Color color) {
    final appState = context.watch<AppState>();
    final textColor = appState.isDarkMode ? Colors.white : Colors.black87;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            title,
            style: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _craftsmanCard(ExhibitionCraftsman c, AppState appState, {bool isAbsent = false}) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);

    final Color sc = isAbsent ? Colors.redAccent : c.commitmentScore >= 90 ? Colors.green : c.commitmentScore >= 80 ? Colors.amber : Colors.orange;
    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: isAbsent ? Colors.redAccent.withValues(alpha: 0.4) : border)),
      child: Row(children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(shape: BoxShape.circle, color: sc.withValues(alpha: 0.15), border: Border.all(color: sc.withValues(alpha: 0.4))),
            child: Center(child: Text((isArabic ? c.nameAr : c.nameEn).substring(0, 1), style: TextStyle(color: sc, fontWeight: FontWeight.bold, fontSize: 18)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(isArabic ? c.nameAr : c.nameEn, style: GoogleFonts.cairo(color: isAbsent ? Colors.redAccent : text, fontWeight: FontWeight.bold, fontSize: 13))),
            if (isAbsent) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)), child: Text(t('غائب', 'Absent', appState), style: const TextStyle(color: Colors.redAccent, fontSize: 10)))],
          ]),
          Row(children: [
            Icon(Icons.handyman_outlined, color: dim, size: 12), const SizedBox(width: 3),
            Text(isArabic ? c.specialtyAr : c.specialtyEn, style: GoogleFonts.cairo(color: dim, fontSize: 11)),
            const SizedBox(width: 6), Icon(Icons.location_on_outlined, color: dim, size: 12),
            Text(c.city, style: GoogleFonts.cairo(color: dim, fontSize: 11)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.star, color: Colors.amber, size: 12), const SizedBox(width: 2),
            Text(c.rating.toStringAsFixed(1), style: GoogleFonts.cairo(color: Colors.amber, fontSize: 11)),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(t('الالتزام', 'Commitment', appState), style: GoogleFonts.cairo(color: dim, fontSize: 9)),
                Text('${c.commitmentScore}%', style: GoogleFonts.cairo(color: sc, fontSize: 9, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 2),
              ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: c.commitmentScore / 100, minHeight: 4, backgroundColor: sc.withValues(alpha: 0.15), valueColor: AlwaysStoppedAnimation<Color>(sc))),
            ])),
          ]),
        ])),
        if (!isAbsent) IconButton(icon: const Icon(Icons.person_remove_outlined, color: Colors.redAccent, size: 18), tooltip: t('الإبلاغ عن غياب', 'Report absence', appState), onPressed: () => _reportAbsence(c)),
      ]),
    );
  }

  Widget _standbyCard(ExhibitionCraftsman c, int rank, AppState appState) {
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);

    return Container(
      margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: rank == 1 ? Colors.amber.withValues(alpha: 0.5) : border)),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, color: rank == 1 ? Colors.amber.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05), border: Border.all(color: rank == 1 ? Colors.amber : border)),
            child: Center(child: Text('#$rank', style: GoogleFonts.cairo(color: rank == 1 ? Colors.amber : dim, fontWeight: FontWeight.bold, fontSize: 12)))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(child: Text(isArabic ? c.nameAr : c.nameEn, style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 13))),
            if (rank == 1) ...[const SizedBox(width: 6), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)), child: Text(t('الاول للاستدعاء', 'First to call', appState), style: const TextStyle(color: Colors.amber, fontSize: 9)))],
          ]),
          Text('${isArabic ? c.specialtyAr : c.specialtyEn} • ${c.city} • ${c.distanceKm.toInt()} كم', style: GoogleFonts.cairo(color: dim, fontSize: 11)),
          Row(children: [const Icon(Icons.star, color: Colors.amber, size: 12), Text(' ${c.rating}', style: GoogleFonts.cairo(color: Colors.amber, fontSize: 11)), const SizedBox(width: 8), Icon(Icons.history, color: dim, size: 12), Text(' ${c.commitmentScore}%', style: GoogleFonts.cairo(color: dim, fontSize: 11))]),
        ])),
        Column(children: [
          IconButton(icon: const Icon(Icons.phone_outlined, color: Colors.green, size: 18), tooltip: t('اتصال', 'Call', appState), onPressed: () => _showContactDialog(c, appState)),
          IconButton(icon: Icon(Icons.upgrade, color: accent, size: 18), tooltip: t('ترقية الى مؤكد', 'Promote to confirmed', appState), onPressed: () => _promoteStandby(c)),
        ]),
      ]),
    );
  }

  Widget _alertCard(ExhibitionCraftsman absent, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20), const SizedBox(width: 8), Text(t('تنبيه غياب!', 'Absence Alert!', appState), style: GoogleFonts.cairo(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16))]),
        const SizedBox(height: 10),
        Text(t('${absent.nameAr} (${absent.specialtyAr}) ابلغ عن اعتذاره من المعرض.', '${absent.nameEn} (${absent.specialtyEn}) has reported inability to attend.', appState), style: GoogleFonts.cairo(color: text, fontSize: 13)),
        const SizedBox(height: 8),
        Text(t('السبب: ${_activeAlert!.reason}', 'Reason: ${_activeAlert!.reason}', appState), style: GoogleFonts.cairo(color: dim, fontSize: 12)),
        Text('${t("التوقيت:", "Reported:", appState)} ${_activeAlert!.reportedAt.hour}:${_activeAlert!.reportedAt.minute.toString().padLeft(2, '0')}', style: GoogleFonts.cairo(color: dim, fontSize: 12)),
      ]),
    );
  }

  Widget _aiRecommendationCard(ExhibitionCraftsman suggested, ExhibitionCraftsman absent, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final isArabic = appState.isArabic;
    final int matchScore = suggested.aiMatchScore(absent).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.purpleAccent.withValues(alpha: 0.1), Colors.blue.withValues(alpha: 0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.4))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 18), const SizedBox(width: 8),
          Text(t('توصية الذكاء الاصطناعي', 'AI Recommendation', appState), style: GoogleFonts.cairo(color: Colors.purpleAccent, fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.purpleAccent.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)), child: Text('تطابق $matchScore%', style: const TextStyle(color: Colors.purpleAccent, fontSize: 11, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 12),
        Text(t('الانسب للاستبدال هو ${suggested.nameAr} (${suggested.specialtyAr}) - تقييم ${suggested.rating} - التزام ${suggested.commitmentScore}% - ${suggested.distanceKm.toInt()} كم.', 'Best match: ${suggested.nameEn} (${suggested.specialtyEn}) — rating ${suggested.rating}, commitment ${suggested.commitmentScore}%, ${suggested.distanceKm.toInt()} km.', appState), style: GoogleFonts.cairo(color: text, fontSize: 12, height: 1.6)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ElevatedButton.icon(onPressed: () => _showContactDialog(suggested, appState), style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)), icon: const Icon(Icons.send, size: 14), label: Text(t('ارسال دعوة', 'Send Invite', appState), style: GoogleFonts.cairo(fontWeight: FontWeight.bold)))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => _promoteStandby(suggested), style: OutlinedButton.styleFrom(foregroundColor: Colors.purpleAccent, side: const BorderSide(color: Colors.purpleAccent), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(vertical: 10)), icon: const Icon(Icons.upgrade, size: 14), label: Text(t('ترقية مباشرة', 'Promote Now', appState), style: GoogleFonts.cairo(fontWeight: FontWeight.bold)))),
        ]),
      ]),
    );
  }

  Widget _alertTimeline(AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final border = isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);

    final hour = _activeAlert!.reportedAt.hour;
    final min = _activeAlert!.reportedAt.minute.toString().padLeft(2, '0');
    final events = [
      (Icons.person_remove, Colors.redAccent, t('تم الإبلاغ عن الغياب', 'Absence reported', appState), '$hour:$min', true),
      (Icons.auto_awesome, Colors.purpleAccent, t('الذكاء الاصطناعي اختار افضل بديل', 'AI selected best replacement', appState), t('الان', 'Now', appState), true),
      (Icons.send, Colors.blue, t('في انتظار الرد من الاحتياط', 'Waiting for standby response', appState), t('قيد الانتظار...', 'Pending...', appState), false),
      (Icons.check_circle_outline, Colors.green, t('تأكيد الحرفي الجديد', 'New craftsman confirmed', appState), t('قريبا', 'Soon', appState), false),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t('خط سير الاستبدال', 'Replacement Timeline', appState), style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 12),
        ...events.asMap().entries.map((entry) {
          final i = entry.key; final ev = entry.value; final isLast = i == events.length - 1;
          return IntrinsicHeight(child: Row(children: [
            Column(children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, color: ev.$2.withValues(alpha: ev.$5 ? 0.2 : 0.05), border: Border.all(color: ev.$2.withValues(alpha: ev.$5 ? 0.8 : 0.3))), child: Icon(ev.$1, color: ev.$2, size: 16)),
              if (!isLast) Container(width: 2, height: 30, color: i == 0 ? ev.$2.withValues(alpha: 0.5) : border),
            ]),
            const SizedBox(width: 12),
            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ev.$3, style: GoogleFonts.cairo(color: ev.$5 ? text : dim, fontWeight: ev.$5 ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
              Text(ev.$4, style: GoogleFonts.cairo(color: dim, fontSize: 11)),
            ]))),
          ]));
        }),
      ]),
    );
  }

  Widget _emptyState(AppState appState, IconData icon, String title, String subtitle) {
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;

    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 72, color: dim.withValues(alpha: 0.4)), const SizedBox(height: 16),
      Text(title, style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 40), child: Text(subtitle, textAlign: TextAlign.center, style: GoogleFonts.cairo(color: dim, fontSize: 13, height: 1.5))),
    ]));
  }

  void _showContactDialog(ExhibitionCraftsman c, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final accent = const Color(0xFFD4A017);
    final isArabic = appState.isArabic;

    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(t('التواصل مع الحرفي', 'Contact Craftsman', appState), style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(isArabic ? c.nameAr : c.nameEn, style: GoogleFonts.cairo(color: accent, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8), Text(c.phone, style: GoogleFonts.cairo(color: dim)),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.purpleAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3))),
            child: Text(t('رسالة AI:\n\nمرحباً ${isArabic ? c.nameAr : c.nameEn}! تخصصك في ${isArabic ? c.specialtyAr : c.specialtyEn} مطلوب في ${widget.exhibitionName}. احد الحرفيين المؤكدين اعتذر. هل يمكنك الحضور؟', 'AI Message:\n\nHello ${isArabic ? c.nameAr : c.nameEn}! Your ${isArabic ? c.specialtyAr : c.specialtyEn} expertise is needed at ${widget.exhibitionName}. A confirmed craftsman has cancelled. Can you attend?', appState),
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12, height: 1.5))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('الغاء', 'Cancel', appState), style: GoogleFonts.cairo(color: dim))),
        ElevatedButton(onPressed: () {
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green.shade700, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), content: Text(t('تم ارسال الدعوة!', 'Invite sent!', appState), style: GoogleFonts.cairo(color: Colors.white))));
        },
            style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text(t('ارسال', 'Send', appState), style: GoogleFonts.cairo(fontWeight: FontWeight.bold))),
      ],
    ));
  }
}

class _AbsenceAlertDialog extends StatefulWidget {
  final ExhibitionCraftsman absent;
  final ExhibitionCraftsman? suggested;
  final VoidCallback onConfirm;
  final VoidCallback onSkip;

  const _AbsenceAlertDialog({
    required this.absent,
    required this.suggested,
    required this.onConfirm,
    required this.onSkip,
  });

  @override
  State<_AbsenceAlertDialog> createState() => _AbsenceAlertDialogState();
}
class _AbsenceAlertDialogState extends State<_AbsenceAlertDialog> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..forward();
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;

    String t(String ar, String en) => isArabic ? ar : en;

    return ScaleTransition(scale: _scaleAnim, child: AlertDialog(
      backgroundColor: surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.all(20),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.redAccent.withValues(alpha: 0.15)), child: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 36)),
        const SizedBox(height: 12),
        Text(t('تنبيه غياب', 'Absence Alert'), style: GoogleFonts.cairo(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        Text(t('${widget.absent.nameAr} (${widget.absent.specialtyAr}) غائب عن المعرض', '${widget.absent.nameEn} (${widget.absent.specialtyEn}) absent from exhibition'), textAlign: TextAlign.center, style: GoogleFonts.cairo(color: text, fontSize: 13)),
        if (widget.suggested != null) ...[
          const SizedBox(height: 16),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.purpleAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3))), child: Column(children: [
            Row(children: [const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 16), const SizedBox(width: 6), Text(t('اقتراح الذكاء الاصطناعي:', 'AI Suggestion:'), style: GoogleFonts.cairo(color: Colors.purpleAccent, fontWeight: FontWeight.bold, fontSize: 13))]),
            const SizedBox(height: 8),
            Text(t('${widget.suggested!.nameAr} (${widget.suggested!.specialtyAr}) - تقييم ${widget.suggested!.rating} - ${widget.suggested!.distanceKm.toInt()} كم', '${widget.suggested!.nameEn} (${widget.suggested!.specialtyEn}) — Rating ${widget.suggested!.rating} — ${widget.suggested!.distanceKm.toInt()} km'), textAlign: TextAlign.center, style: GoogleFonts.cairo(color: text, fontSize: 12)),
          ])),
        ],
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: widget.onSkip, style: OutlinedButton.styleFrom(foregroundColor: dim, side: BorderSide(color: dim.withValues(alpha: 0.4)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)), child: Text(t('لاحقا', 'Later'), style: GoogleFonts.cairo(fontWeight: FontWeight.bold)))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton.icon(onPressed: widget.onConfirm, style: ElevatedButton.styleFrom(backgroundColor: Colors.purpleAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)), icon: const Icon(Icons.upgrade, size: 16), label: Text(t('ترقية', 'Promote'), style: GoogleFonts.cairo(fontWeight: FontWeight.bold)))),
        ]),
      ])),
    ));
  }
}
