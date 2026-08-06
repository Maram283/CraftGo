import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DeliveryHistoryScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  
  const DeliveryHistoryScreen({
    super.key, 
    required this.isArabic, 
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
  });

  @override
  State<DeliveryHistoryScreen> createState() => _DeliveryHistoryScreenState();
}

class _DeliveryHistoryScreenState extends State<DeliveryHistoryScreen> {
  // Mock data for history
  final List<Map<String, dynamic>> _historyData = [
    {
      'id': 'ORD-9021',
      'date': 'اليوم, 01:30 م',
      'earnings': '+15 ₪',
      'distance': '1.2 km',
      'rating': 5.0,
      'shop': 'مشغل الفن الجميل',
      'customer': 'أحمد محمود',
    },
    {
      'id': 'ORD-8832',
      'date': 'أمس, 11:15 ص',
      'earnings': '+25 ₪',
      'distance': '3.5 km',
      'rating': 4.5,
      'shop': 'متجر الصدف',
      'customer': 'سارة عمر',
    },
    {
      'id': 'ORD-8710',
      'date': 'أمس, 09:00 ص',
      'earnings': '+12 ₪',
      'distance': '0.8 km',
      'rating': 5.0,
      'shop': 'فن النحاسيات',
      'customer': 'خالد محمد',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final isDark = widget.isDarkMode;

    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0x66FFFFFF) : const Color(0xFF999999);
    final cardBg = isDark ? const Color(0x0DFFFFFF) : Colors.white;
    final cardBorder = isDark ? const Color(0x1FFFFFFF) : const Color(0xFFE5E0D8);
    final highlight = const Color(0xFFD4A017); // Gold
    final success = Colors.greenAccent.shade400;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isAr ? 'السجل (History)' : 'History',
          style: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          _topBarButton(
            icon: Icons.language,
            label: isAr ? "EN" : "عربي",
            onTap: widget.onToggleLanguage,
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _topBarButton(
            icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            label: "",
            onTap: widget.onToggleTheme,
            isDark: isDark,
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: _statCard(
                      title: isAr ? 'هذا الأسبوع' : 'This Week',
                      value: '₪ 145',
                      icon: Icons.account_balance_wallet,
                      color: highlight,
                      cardBg: cardBg,
                      cardBorder: cardBorder,
                      textColor: textColor,
                      subColor: subColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: isAr ? 'المشاوير' : 'Deliveries',
                      value: '12',
                      icon: Icons.local_shipping,
                      color: Colors.blueAccent,
                      cardBg: cardBg,
                      cardBorder: cardBorder,
                      textColor: textColor,
                      subColor: subColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      title: isAr ? 'المسافة' : 'Distance',
                      value: '34 km',
                      icon: Icons.map,
                      color: success,
                      cardBg: cardBg,
                      cardBorder: cardBorder,
                      textColor: textColor,
                      subColor: subColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _historyData.length,
                itemBuilder: (context, index) {
                  final item = _historyData[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item['date'],
                              style: GoogleFonts.cairo(color: subColor, fontSize: 12),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: success.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                item['earnings'],
                                style: GoogleFonts.cairo(color: success, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '#${item['id']}',
                              style: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${item['rating']}',
                                  style: GoogleFonts.cairo(color: textColor, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 24, color: Colors.white10),
                        Row(
                          children: [
                            Icon(Icons.storefront, color: subColor, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              item['shop'],
                              style: GoogleFonts.cairo(color: textColor, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.person_outline, color: subColor, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              item['customer'],
                              style: GoogleFonts.cairo(color: textColor, fontSize: 13),
                            ),
                            const Spacer(),
                            Icon(Icons.directions_car_outlined, color: subColor, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              item['distance'],
                              style: GoogleFonts.cairo(color: subColor, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color cardBg,
    required Color cardBorder,
    required Color textColor,
    required Color subColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.cairo(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: GoogleFonts.cairo(color: subColor, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

Widget _topBarButton({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
  required bool isDark,
}) {
  return InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C2431) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: isDark ? Colors.white : Colors.black87),
          if (label.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
