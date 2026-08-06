import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'delivery_order_detail_screen.dart';

class DeliveryDashboardScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;

  const DeliveryDashboardScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
  });

  @override
  State<DeliveryDashboardScreen> createState() =>
      _DeliveryDashboardScreenState();
}

class _DeliveryDashboardScreenState extends State<DeliveryDashboardScreen> {
  bool _isOnline = true;

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final isDark = widget.isDarkMode;

    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0x66FFFFFF) : const Color(0xFF999999);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isAr ? 'لوحة القيادة (Dashboard)' : 'Dashboard',
          style: TextStyle(
              color: textColor, fontWeight: FontWeight.bold, fontSize: 18),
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
          const SizedBox(width: 8),
          _PulsingSOSButton(
            isAr: isAr,
            onPressed: () => _showSOSDialog(context, isAr),
          ),
          const SizedBox(width: 8),
          Row(
            children: [
              Text(
                _isOnline
                    ? (isAr ? 'متصل' : 'Online')
                    : (isAr ? 'غير متصل' : 'Offline'),
                style: TextStyle(
                    color: _isOnline ? Colors.green : Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
              Switch(
                value: _isOnline,
                onChanged: (val) => setState(() => _isOnline = val),
                activeThumbColor: Colors.green,
                activeTrackColor: Colors.green.withValues(alpha: 0.4),
                inactiveThumbColor: Colors.grey,
                inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
              ),
            ],
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. AI Heatmap / Map Section
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    image: const DecorationImage(
                      image: NetworkImage(
                          'https://maps.googleapis.com/maps/api/staticmap?center=Nablus,Palestine&zoom=13&size=600x300&maptype=roadmap&style=feature:all|element:labels.text.fill|color:0xffffffff&style=feature:all|element:labels.text.stroke|color:0x00000000&style=feature:all|element:labels.icon|visibility:off&style=feature:administrative|element:geometry.fill|color:0x000000&style=feature:administrative|element:geometry.stroke|color:0x144b53&style=feature:landscape|element:all|color:0x08304b&style=feature:poi|element:geometry|color:0x0c4152&style=feature:poi.park|element:geometry|color:0x023e58&style=feature:road|element:geometry.fill|color:0x000000&style=feature:road|element:geometry.stroke|color:0x20495f&style=feature:road|element:labels|visibility:off&style=feature:transit|element:geometry|color:0x000000&style=feature:water|element:all|color:0x021019'),
                      fit: BoxFit.cover,
                      opacity: 0.8,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Simulated AI Heatmap Glow overlay
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(0.2, 0.1),
                              radius: 0.8,
                              colors: [
                                Colors.red.withValues(alpha: 0.5),
                                Colors.orange.withValues(alpha: 0.2),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black87,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFFE8B84B), width: 1),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_awesome,
                                  color: Color(0xFFE8B84B), size: 14),
                              const SizedBox(width: 6),
                              Text(
                                isAr
                                    ? 'مناطق ذات طلب مرتفع (AI)'
                                    : 'High Demand Zones (AI)',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                isAr ? 'الطلبات المتاحة حالياً' : 'Available Orders Nearby',
                style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (!_isOnline)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: Text(
                      isAr
                          ? 'أنت غير متصل الآن. قم بالاتصال لتلقي الطلبات.'
                          : 'You are offline. Go online to receive orders.',
                      style: TextStyle(color: subColor),
                    ),
                  ),
                )
              else ...[
                // Simulated Order Card
                _AvailableOrderCard(
                  orderId: '#ORD-9021',
                  pickupLocation: isAr
                      ? 'مشغل الفن الجميل - البلدة القديمة'
                      : 'Beautiful Art Studio - Old Town',
                  dropoffLocation: isAr
                      ? 'حي رفيديا - بجانب المستشفى'
                      : 'Rafidia Area - Near Hospital',
                  distance: '1.2 km',
                  estimatedEarning: '₪ 15',
                  isDark: isDark,
                  isAr: isAr,
                  onAccept: () => _showOrderDetailsSheet(context, isAr, isDark),
                ),
                const SizedBox(height: 12),
                _AvailableOrderCard(
                  orderId: '#ORD-8832',
                  pickupLocation: isAr
                      ? 'متجر الصدف - شارع فيصل'
                      : 'Shell Shop - Faisal St',
                  dropoffLocation:
                      isAr ? 'المخفية - شارع 15' : 'Al-Makhfiya - St 15',
                  distance: '3.5 km',
                  estimatedEarning: '₪ 25',
                  isDark: isDark,
                  isAr: isAr,
                  onAccept: () {},
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showSOSDialog(BuildContext context, bool isAr) {
    showDialog(
      context: context,
      barrierColor: Colors.red.withValues(alpha: 0.3),
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C0000),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.red, width: 2)),
        title: Row(
          children: [
            const Icon(Icons.crisis_alert, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text(isAr ? 'زر الطوارئ' : 'Emergency SOS',
                style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isAr
                  ? 'هل تواجه حالة طارئة؟\nسيتم إرسال موقعك الدقيق للإدارة فوراً.'
                  : 'Are you in an emergency?\nYour exact location will be sent to admin immediately.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.3))),
              child: Row(
                children: [
                  const Icon(Icons.location_on,
                      color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                      isAr
                          ? 'الموقع الحالي سيتم إرساله'
                          : 'Current location will be shared',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel',
                style: const TextStyle(color: Colors.white54)),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isAr
                      ? '🆘 تم إرسال نداء الاستغاثة! الإدارة على علم بموقعك.'
                      : '🆘 SOS sent! Admin has been notified of your location.'),
                  backgroundColor: Colors.red,
                  duration: const Duration(seconds: 4),
                ),
              );
            },
            icon: const Icon(Icons.sos, color: Colors.white),
            label: Text(isAr ? 'إرسال استغاثة!' : 'Send SOS!',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsSheet(BuildContext context, bool isAr, bool isDark) {
    final bg = isDark ? const Color(0xFF141414) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white70 : Colors.black87;
    final highlight = const Color(0xFFE8B84B);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isAr ? 'تفاصيل الشحنة' : 'Shipment Details',
                    style: GoogleFonts.cairo(
                        color: textColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: highlight.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '₪ 15',
                      style: GoogleFonts.cairo(
                          color: highlight,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined, color: subColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                      isAr
                          ? '3 قطع فخار (قابلة للكسر)'
                          : '3 Pottery Items (Fragile)',
                      style: GoogleFonts.cairo(color: textColor, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.scale_outlined, color: subColor, size: 20),
                  const SizedBox(width: 8),
                  Text(isAr ? 'الوزن التقريبي: 2.5 كجم' : 'Est. Weight: 2.5 kg',
                      style: GoogleFonts.cairo(color: textColor, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orangeAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isAr
                          ? 'ملاحظة: يرجى الحذر الشديد عند النقل وتجنب المطبات.'
                          : 'Note: Please handle with extreme care and avoid bumps.',
                      style: GoogleFonts.cairo(
                          color: Colors.orangeAccent, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: subColor),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isAr ? 'تراجع' : 'Cancel',
                          style: GoogleFonts.cairo(
                              color: textColor, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const DeliveryOrderDetailScreen()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: highlight,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(isAr ? 'تأكيد الاستلام' : 'Confirm Pickup',
                          style:
                              GoogleFonts.cairo(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AvailableOrderCard extends StatelessWidget {
  final String orderId;
  final String pickupLocation;
  final String dropoffLocation;
  final String distance;
  final String estimatedEarning;
  final bool isDark;
  final bool isAr;
  final VoidCallback onAccept;

  const _AvailableOrderCard({
    required this.orderId,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.distance,
    required this.estimatedEarning,
    required this.isDark,
    required this.isAr,
    required this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0x0DFFFFFF) : Colors.white;
    final border = isDark ? const Color(0x1FFFFFFF) : const Color(0xFFE5E0D8);
    final textColor = isDark ? Colors.white : Colors.black;
    final subColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: const TextStyle(
                    color: Color(0xFFE8B84B), fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8B84B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(
                  estimatedEarning,
                  style: const TextStyle(
                      color: Color(0xFFE8B84B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.store_mall_directory_outlined,
                  color: Colors.blueAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(pickupLocation,
                    style: TextStyle(color: textColor, fontSize: 14)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
            child: Container(
                width: 2, height: 16, color: subColor.withValues(alpha: 0.3)),
          ),
          Row(
            children: [
              const Icon(Icons.location_on_outlined,
                  color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(dropoffLocation,
                    style: TextStyle(color: textColor, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.directions_car_outlined,
                      color: subColor, size: 16),
                  const SizedBox(width: 4),
                  Text(distance,
                      style: TextStyle(color: subColor, fontSize: 12)),
                ],
              ),
              ElevatedButton(
                onPressed: onAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8B84B),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  minimumSize: const Size(100, 36),
                ),
                child: Text(isAr ? 'قبول الطلب' : 'Accept'),
              )
            ],
          ),
        ],
      ),
    );
  }
}

// ── Pulsing SOS Button ────────────────────────────────────────────────────────
class _PulsingSOSButton extends StatefulWidget {
  final bool isAr;
  final VoidCallback onPressed;
  const _PulsingSOSButton({required this.isAr, required this.onPressed});

  @override
  State<_PulsingSOSButton> createState() => _PulsingSOSButtonState();
}

class _PulsingSOSButtonState extends State<_PulsingSOSButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => Transform.scale(
        scale: _pulse.value,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            margin: const EdgeInsets.only(left: 4, right: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF1744), Color(0xFFB71C1C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withValues(alpha: 0.55),
                  blurRadius: 14,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.sos_rounded, color: Colors.white, size: 22),
              ],
            ),
          ),
        ),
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
