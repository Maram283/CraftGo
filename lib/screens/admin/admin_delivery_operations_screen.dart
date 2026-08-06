import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminDeliveryOperationsScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const AdminDeliveryOperationsScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<AdminDeliveryOperationsScreen> createState() =>
      _AdminDeliveryOperationsScreenState();
}

class _AdminDeliveryOperationsScreenState
    extends State<AdminDeliveryOperationsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _sosPulse = false;
  Timer? _sosTimer;

  String t(String ar, String en) => widget.isArabic ? ar : en;
  Color get bg => widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface => widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white60 : Colors.black54;
  Color get accent => const Color(0xFFD4A017);
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);

  final List<Map<String, dynamic>> _sosAlerts = [
    {
      'driver': '√Õ„œ «·„‰œÊ»',
      'driverEn': 'Ahmed Driver',
      'location': '‘«—⁄ «·‰“Â…° —«„ «··Â',
      'locationEn': 'Al-Nuzha St, Ramallah',
      'time': '„‰– 2 œﬁÌﬁ…',
      'timeEn': '2 mins ago',
    },
  ];

  final List<Map<String, dynamic>> _fraudAlerts = [
    {
      'driver': 'ﬂ—Ì„ «· Ê’Ì·',
      'driverEn': 'Kareem Delivery',
      'issue': '€Ì¯— Õ«·… «·ÿ·» ≈·Ï " „ «· Ê’Ì·" ÊÂÊ ⁄·Ï »ı⁄œ 4.2 ﬂ„ „‰ «·“»Ê‰!',
      'issueEn': 'Marked order as "Delivered" while being 4.2 km away from customer!',
      'risk': 0.87,
      'order': '#ORD-8821',
      'time': '„‰– 5 œﬁ«∆ﬁ',
      'timeEn': '5 mins ago',
    },
    {
      'driver': '”«„— «·‘„«·Ì',
      'driverEn': 'Samer Al-Shamali',
      'issue': '« Œ– „”«—« √ÿÊ· »‹ 8 ﬂ„ „‰ «·„”«— «·„Ê’Ï »Â!',
      'issueEn': 'Took a route 8 km longer than the recommended path!',
      'risk': 0.61,
      'order': '#ORD-9002',
      'time': '„‰– 12 œﬁÌﬁ…',
      'timeEn': '12 mins ago',
    },
  ];

  final List<Map<String, dynamic>> _leaderboard = [
    {'rank': 1, 'name': '√Õ„œ «·„‰œÊ»', 'nameEn': 'Ahmed Driver', 'deliveries': 142, 'rating': 4.9, 'avgTime': '18 œﬁÌﬁ…', 'avgTimeEn': '18 min', 'badge': '??'},
    {'rank': 2, 'name': 'ÌÊ”› «·ÿÌ«—', 'nameEn': 'Yousef Al-Tayyar', 'deliveries': 118, 'rating': 4.8, 'avgTime': '21 œﬁÌﬁ…', 'avgTimeEn': '21 min', 'badge': '??'},
    {'rank': 3, 'name': '„Õ„Êœ «·”—Ì⁄', 'nameEn': 'Mahmoud Al-Sari', 'deliveries': 97, 'rating': 4.7, 'avgTime': '23 œﬁÌﬁ…', 'avgTimeEn': '23 min', 'badge': '??'},
    {'rank': 4, 'name': 'Œ«·œ «·√„Ì‰', 'nameEn': 'Khalid Al-Amin', 'deliveries': 85, 'rating': 4.6, 'avgTime': '26 œﬁÌﬁ…', 'avgTimeEn': '26 min', 'badge': '?'},
    {'rank': 5, 'name': '‰Ê— «·ÂœÏ', 'nameEn': 'Nour Al-Huda', 'deliveries': 79, 'rating': 4.5, 'avgTime': '28 œﬁÌﬁ…', 'avgTimeEn': '28 min', 'badge': '?'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _sosTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {
      if (mounted) setState(() => _sosPulse = !_sosPulse);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _sosTimer?.cancel();
    super.dispose();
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
          title: Text(t('«·⁄„·Ì«  «·„Ìœ«‰Ì…', 'Field Operations'), style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold)),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: accent,
            labelColor: accent,
            unselectedLabelColor: dim,
            labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
            unselectedLabelStyle: GoogleFonts.cairo(fontSize: 12),
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _sosPulse && _sosAlerts.isNotEmpty ? Colors.red : Colors.red.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(t('«” €«À…', 'SOS')),
                  ],
                ),
              ),
              Tab(text: t(' ‰»ÌÂ«  AI', 'AI Fraud')),
              Tab(text: t('·ÊÕ… «·‘—›', 'Leaderboard')),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildSOSTab(),
            _buildFraudTab(),
            _buildLeaderboardTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSTab() {
    if (_sosAlerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            Text(t('·«  ÊÃœ Õ«·«  «” €«À… ‰‘ÿ…', 'No active SOS alerts'), style: GoogleFonts.cairo(color: dim, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sosAlerts.length,
      itemBuilder: (_, i) => _buildSOSCard(_sosAlerts[i]),
    );
  }

  Widget _buildSOSCard(Map<String, dynamic> alert) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _sosPulse ? Colors.red : Colors.red.withValues(alpha: 0.4), width: 2),
        boxShadow: [BoxShadow(color: Colors.red.withValues(alpha: _sosPulse ? 0.25 : 0.1), blurRadius: 20, spreadRadius: 2)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18)),
            ),
            child: Row(
              children: [
                const Icon(Icons.crisis_alert, color: Colors.red, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t('‰œ«¡ «” €«À… ÿ«—∆!', 'Emergency SOS!'), style: GoogleFonts.cairo(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(t(alert['driver'], alert['driverEn']), style: GoogleFonts.cairo(color: text, fontSize: 14, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Text(t(alert['time'], alert['timeEn']), style: GoogleFonts.cairo(color: Colors.red.shade300, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.redAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(t(alert['location'], alert['locationEn']), style: GoogleFonts.cairo(color: text, fontSize: 14))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _handleSOSResponse(alert),
                        icon: const Icon(Icons.phone, color: Colors.white, size: 18),
                        label: Text(t('« ’«· ÿ«—∆', 'Emergency Call'), style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _dismissSOS(alert),
                        icon: const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                        label: Text(t(' „ «·Õ·', 'Resolved'), style: GoogleFonts.cairo(color: Colors.green, fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.green), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFraudTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _fraudAlerts.length,
      itemBuilder: (_, i) => _buildFraudCard(_fraudAlerts[i]),
    );
  }

  Widget _buildFraudCard(Map<String, dynamic> alert) {
    final risk = alert['risk'] as double;
    final isHighRisk = risk > 0.75;
    final riskColor = isHighRisk ? Colors.red : Colors.orange;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: riskColor.withValues(alpha: 0.4)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: riskColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.psychology_outlined, color: riskColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t(alert['driver'], alert['driverEn']), style: GoogleFonts.cairo(color: text, fontSize: 14, fontWeight: FontWeight.bold)),
                    Text(alert['order'], style: GoogleFonts.cairo(color: accent, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(t('Œÿ— «·«Õ Ì«·', 'Fraud Risk'), style: GoogleFonts.cairo(color: dim, fontSize: 10)),
                  Text('${(risk * 100).toInt()}%', style: GoogleFonts.cairo(color: riskColor, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: risk, backgroundColor: riskColor.withValues(alpha: 0.15), valueColor: AlwaysStoppedAnimation<Color>(riskColor), minHeight: 6),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: riskColor.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(10)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, color: riskColor, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(t(alert['issue'], alert['issueEn']), style: GoogleFonts.cairo(color: text, fontSize: 12, height: 1.4))),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(t(alert['time'], alert['timeEn']), style: GoogleFonts.cairo(color: dim, fontSize: 11)),
              const Spacer(),
              TextButton(onPressed: () => _dismissFraud(alert), child: Text(t(' Ã«Â·', 'Dismiss'), style: GoogleFonts.cairo(color: dim, fontSize: 12))),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _suspendDriver(alert),
                style: ElevatedButton.styleFrom(backgroundColor: riskColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8)),
                child: Text(t('≈Ìﬁ«› «·„‰œÊ»', 'Suspend Driver'), style: GoogleFonts.cairo(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accent.withValues(alpha: 0.2), accent.withValues(alpha: 0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _statItem(t('≈Ã„«·Ì «· Ê’Ì·« ', 'Total Deliveries'), '521'),
              Container(width: 1, height: 40, color: accent.withValues(alpha: 0.3)),
              _statItem(t('„ Ê”ÿ «· ﬁÌÌ„', 'Avg Rating'), '4.7 ?'),
              Container(width: 1, height: 40, color: accent.withValues(alpha: 0.3)),
              _statItem(t('√›÷· Êﬁ ', 'Best Time'), '18 min'),
            ],
          ),
        ),
        ...List.generate(_leaderboard.length, (i) => _buildLeaderCard(_leaderboard[i])),
      ],
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.cairo(color: accent, fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.cairo(color: dim, fontSize: 11)),
      ],
    );
  }

  Widget _buildLeaderCard(Map<String, dynamic> driver) {
    final rank = driver['rank'] as int;
    final isTop3 = rank <= 3;
    final rankColor = rank == 1 ? const Color(0xFFFFD700) : rank == 2 ? const Color(0xFFC0C0C0) : rank == 3 ? const Color(0xFFCD7F32) : dim;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTop3 ? rankColor.withValues(alpha: 0.07) : surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isTop3 ? rankColor.withValues(alpha: 0.3) : border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: isTop3 ? rankColor.withValues(alpha: 0.15) : border, shape: BoxShape.circle),
            child: Center(child: Text(driver['badge'], style: TextStyle(fontSize: isTop3 ? 22 : 16))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t(driver['name'], driver['nameEn']), style: GoogleFonts.cairo(color: text, fontSize: 14, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Icon(Icons.delivery_dining, size: 12, color: dim),
                    const SizedBox(width: 4),
                    Text('${driver['deliveries']} ${t(' Ê’Ì·…', 'deliveries')}', style: GoogleFonts.cairo(color: dim, fontSize: 11)),
                    const SizedBox(width: 8),
                    Icon(Icons.timer_outlined, size: 12, color: dim),
                    const SizedBox(width: 4),
                    Text(t(driver['avgTime'], driver['avgTimeEn']), style: GoogleFonts.cairo(color: dim, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${driver['rating']} ?', style: GoogleFonts.cairo(color: isTop3 ? rankColor : dim, fontWeight: FontWeight.bold, fontSize: 14)),
              if (rank == 1)
                TextButton(
                  onPressed: _sendReward,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  child: Text(t('?? „‰Õ „ﬂ«›√…', '?? Give Reward'), style: GoogleFonts.cairo(color: accent, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleSOSResponse(Map<String, dynamic> alert) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('Ã«—Ú «·« ’«· »‹ ${alert["driver"]}...', 'Calling ${alert["driverEn"]}...')), backgroundColor: Colors.red));
  }

  void _dismissSOS(Map<String, dynamic> alert) {
    setState(() => _sosAlerts.remove(alert));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(' „  „ÌÌ“ «·»·«€ ﬂ‹ "„Õ·Ê·"', 'SOS marked as resolved')), backgroundColor: Colors.green));
  }

  void _dismissFraud(Map<String, dynamic> alert) => setState(() => _fraudAlerts.remove(alert));

  void _suspendDriver(Map<String, dynamic> alert) {
    setState(() => _fraudAlerts.remove(alert));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(' „ ≈Ìﬁ«› ${alert["driver"]} „ƒﬁ «', '${alert["driverEn"]} has been suspended')), backgroundColor: Colors.orange));
  }

  void _sendReward() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('??  „ ≈—”«· «·„ﬂ«›√… ··„‰œÊ» «·√Ê·!', '?? Reward sent to top driver!')), backgroundColor: Colors.green));
  }
}
