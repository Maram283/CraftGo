import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart'; // adjust path if needed

class DeliveryOrderDetailScreen extends StatefulWidget {
  const DeliveryOrderDetailScreen({super.key});

  @override
  State<DeliveryOrderDetailScreen> createState() =>
      _DeliveryOrderDetailScreenState();
}

class _DeliveryOrderDetailScreenState extends State<DeliveryOrderDetailScreen> {
  int _orderStatus = 0; // 0: Heading to Pickup, 1: Picked Up, 2: Delivered
  bool _isAIVerifying = false;
  bool _aiVerified = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>(); // ✅ use Provider
    final isAr = appState.isArabic;
    final isDark = appState.isDarkMode;

    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final cardBg = isDark ? const Color(0x0DFFFFFF) : Colors.white;
    final cardBorder =
        isDark ? const Color(0x1FFFFFFF) : const Color(0xFFE5E0D8);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFFE8B84B), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAr ? 'تتبع الطلب #ORD-9021' : 'Track Order #ORD-9021',
          style: TextStyle(
              color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // 1. Simulated Live Map with Route (Top Half)
          Expanded(
            flex: 4,
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: NetworkImage(
                      'https://maps.googleapis.com/maps/api/staticmap?center=32.2227,35.2621&zoom=14&size=600x400&maptype=roadmap&path=color:0xff0000ff|weight:5|32.2217,35.2611|32.2250,35.2650|32.2300,35.2700&style=feature:all|element:labels.text.fill|color:0xffffffff&style=feature:administrative|element:geometry.fill|color:0x000000&style=feature:landscape|element:all|color:0x08304b'),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5)),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.alt_route,
                              color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            isAr ? 'مسار محسّن (AI)' : 'AI Optimized Route',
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

          // 2. Order Details and Action Buttons (Bottom Half)
          Expanded(
            flex: 5,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30)),
                border: Border(top: BorderSide(color: cardBorder, width: 1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _orderStatus == 0
                        ? (isAr ? 'متوجه لاستلام الطلب' : 'Heading to Pickup')
                        : (_orderStatus == 1
                            ? (isAr
                                ? 'في الطريق للزبون'
                                : 'Heading to Customer')
                            : (isAr ? 'تم التوصيل' : 'Delivered')),
                    style: const TextStyle(
                        color: Color(0xFFE8B84B),
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  // Location Info
                  Row(
                    children: [
                      const Icon(Icons.store_mall_directory,
                          color: Colors.blueAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isAr ? 'موقع الاستلام' : 'Pickup Location',
                                style: TextStyle(
                                    color: textColor.withValues(alpha: 0.5),
                                    fontSize: 12)),
                            Text(
                                isAr
                                    ? 'مشغل الفن الجميل'
                                    : 'Beautiful Art Studio',
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.call, color: Colors.green))
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isAr ? 'موقع التسليم' : 'Dropoff Location',
                                style: TextStyle(
                                    color: textColor.withValues(alpha: 0.5),
                                    fontSize: 12)),
                            Text(
                                isAr
                                    ? 'حي رفيديا - بجانب المستشفى'
                                    : 'Rafidia Area - Near Hospital',
                                style: TextStyle(
                                    color: textColor,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.call, color: Colors.green))
                    ],
                  ),
                  const Spacer(),

                  // AI Proof of Delivery / Actions
                  if (_orderStatus == 1) ...[
                    GestureDetector(
                      onTap: () async {
                        setState(() => _isAIVerifying = true);
                        await Future.delayed(const Duration(
                            seconds: 3)); // Simulate AI processing picture
                        if (mounted) {
                          setState(() {
                            _isAIVerifying = false;
                            _aiVerified = true;
                            _orderStatus = 2; // Delivered
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _aiVerified
                              ? Colors.green.withValues(alpha: 0.2)
                              : const Color(0xFFE8B84B).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: _aiVerified
                                  ? Colors.green
                                  : const Color(0xFFE8B84B)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_isAIVerifying)
                              const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Color(0xFFE8B84B)))
                            else
                              Icon(
                                  _aiVerified
                                      ? Icons.check_circle
                                      : Icons.camera_alt,
                                  color: _aiVerified
                                      ? Colors.green
                                      : const Color(0xFFE8B84B)),
                            const SizedBox(width: 12),
                            Text(
                              _isAIVerifying
                                  ? (isAr
                                      ? 'الذكاء الاصطناعي يتحقق من الصورة...'
                                      : 'AI verifying image...')
                                  : (_aiVerified
                                      ? (isAr
                                          ? 'تم التحقق والتسليم بنجاح'
                                          : 'Verified & Delivered')
                                      : (isAr
                                          ? 'تأكيد التسليم الذكي (صوّر الطرد)'
                                          : 'AI Proof of Delivery (Take Photo)')),
                              style: TextStyle(
                                color: _aiVerified
                                    ? Colors.green
                                    : const Color(0xFFE8B84B),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_orderStatus == 0)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => _showQRScanDialog(context, isAr,
                            () => setState(() => _orderStatus = 1)),
                        icon: const Icon(Icons.qr_code_scanner,
                            color: Colors.black),
                        label: Text(
                            isAr
                                ? 'مسح QR وتأكيد الاستلام'
                                : 'Scan QR & Confirm Pickup',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE8B84B),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),

                  if (_orderStatus == 2)
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _showRateCraftsmanDialog(context, isAr),
                            icon: const Icon(Icons.star_rate_rounded,
                                color: Colors.white),
                            label: Text(
                                isAr
                                    ? 'قيّم الحرفي (سرعة التجهيز)'
                                    : 'Rate Craftsman (Prep Speed)',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade800,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text(
                                isAr ? 'العودة للرئيسية' : 'Back to Dashboard',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showQRScanDialog(
      BuildContext context, bool isAr, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C2431),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isAr ? 'مسح باركود الطرد' : 'Scan Package QR Code',
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Icon(Icons.qr_code_scanner,
                    size: 100, color: Color(0xFFE8B84B)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isAr
                  ? 'اقترب من الطرد وصوّر الباركود لتأكيد الاستلام'
                  : 'Point camera at the package QR code to confirm pickup',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAr ? 'إلغاء' : 'Cancel',
                style: const TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isAr
                      ? '✅ تم مسح الباركود وتأكيد الاستلام!'
                      : '✅ QR scanned! Pickup confirmed!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8B84B)),
            child: Text(isAr ? 'تأكيد الاستلام' : 'Confirm Pickup',
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRateCraftsmanDialog(BuildContext context, bool isAr) {
    int selectedStars = 5;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1C2431),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isAr ? 'تقييم الحرفي' : 'Rate the Craftsman',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('مشغل الفن الجميل',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    5,
                    (i) => GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedStars = i + 1),
                          child: Icon(
                            i < selectedStars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFF7B500),
                            size: 36,
                          ),
                        )),
              ),
              const SizedBox(height: 12),
              Text(
                isAr
                    ? 'هل كان الطرد جاهزاً وبالتوقيت المحدد؟'
                    : 'Was the package ready and on time?',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isAr ? 'إلغاء' : 'Skip',
                  style: const TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isAr
                        ? '⭐ شكراً! تم إرسال تقييمك للحرفي.'
                        : '⭐ Thanks! Rating sent to craftsman.'),
                    backgroundColor: Colors.blueAccent,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8B84B)),
              child: Text(isAr ? 'إرسال التقييم' : 'Submit Rating',
                  style: const TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
