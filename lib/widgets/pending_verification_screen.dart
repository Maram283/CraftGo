import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/session_service.dart';
import '../screens/artisan/craftsman_dashboard.dart';

class PendingVerificationScreen extends StatelessWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  // Optional: kept for backward compat with registration flow
  final Map<String, dynamic> selectedCategory;

  const PendingVerificationScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    this.selectedCategory = const {},
  });

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get primaryTextColor => isDarkMode ? Colors.white : Colors.black87;
  Color get secondaryTextColor => isDarkMode ? Colors.white70 : Colors.black54;
  Color get topButtonBackground =>
      isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get chipBorderColor => isDarkMode ? Colors.white12 : Colors.black12;
  Color get topIconColor => isDarkMode ? Colors.white : Colors.black87;

  void _logout(BuildContext context) async {
    await SessionService.clearSession();
    if (context.mounted) {
      context.read<AppState>().logout();
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }


  Future<void> _continueInPreviewMode(BuildContext context) async {
    final session = await SessionService.getSession();
    if (!context.mounted) return;

    final categoryTitleAr =
    (selectedCategory['titleAr'] ?? selectedCategory['nameAr'] ?? 'الحرف اليدوية')
        .toString();
    final categoryTitleEn =
    (selectedCategory['titleEn'] ?? selectedCategory['nameEn'] ?? 'Handcrafts')
        .toString();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => CraftsmanDashboard(
          isArabic: isArabic,
          isDarkMode: isDarkMode,
          onToggleLanguage: onToggleLanguage,
          onToggleTheme: onToggleTheme,
          categoryTitleAr: categoryTitleAr,
          categoryTitleEn: categoryTitleEn,
          name: (session['name'] ?? 'Craftsman').toString(),
          city: (session['city'] ?? '').toString(),
          experience: '',
          bio: '',
          isVerified: false,
          isPending: true,
          craftsmanId: (session['userId'] ?? '').toString(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final direction = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: direction,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logout button
                    _topBarButton(
                      icon: Icons.logout,
                      label: isArabic ? 'خروج' : 'Logout',
                      onTap: () => _logout(context),
                    ),
                    // Language & Theme toggles
                    Row(
                      children: [
                        _topBarButton(
                          icon: Icons.language,
                          label: isArabic ? 'EN' : 'عربي',
                          onTap: onToggleLanguage,
                        ),
                        const SizedBox(width: 10),
                        _topBarButton(
                          icon: isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          label: '',
                          onTap: onToggleTheme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(30, 10, 30, 30),
                  child: Column(
                    children: [
                      // Animated Icon
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4A017).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD4A017).withValues(alpha: 0.3),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.hourglass_bottom,
                          size: 60,
                          color: Color(0xFFD4A017),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Title
                      Text(
                        isArabic
                            ? 'حسابك قيد المراجعة'
                            : 'Account Pending Verification',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.arefRuqaa(
                          color: primaryTextColor,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Message
                      Text(
                        isArabic
                            ? 'شكراً لتسجيلك معنا!\nتم استلام بيانات حسابك ونماذج أعمالك وهي الآن قيد المراجعة.\nيمكنك استكشاف الواجهات إلى حين تفعيل الحساب.'
                            : 'Thank you for registering!\nYour account details and portfolio are now under review.\nYou can explore the screens while waiting for activation.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Time badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD4A017).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFD4A017).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Color(0xFFD4A017),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isArabic
                                  ? 'المراجعة تستغرق عادةً 24 - 48 ساعة'
                                  : 'Review usually takes 24 - 48 hours',
                              style: const TextStyle(
                                color: Color(0xFFD4A017),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),

                      // Info card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? const Color(0xFF1C2431)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: chipBorderColor),
                        ),
                        child: Column(
                          children: [
                            _infoRow(
                              Icons.verified_user_outlined,
                              isArabic
                                  ? 'بمجرد الموافقة ستتمكن من استقبال الطلبات ونشر منتجاتك'
                                  : 'Once approved, you can receive orders and publish products',
                            ),
                            const SizedBox(height: 12),
                            _infoRow(
                              Icons.email_outlined,
                              isArabic
                                  ? 'سيتم إشعارك عبر البريد الإلكتروني عند الموافقة'
                                  : 'You will be notified via email when approved',
                            ),
                            const SizedBox(height: 12),
                            _infoRow(
                              Icons.lock_outline,
                              isArabic
                                  ? 'حسابك محمي ولن يتمكن أحد من الوصول لبياناتك'
                                  : 'Your account is secure and your data is protected',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () => _continueInPreviewMode(context),
                          icon: const Icon(Icons.visibility_outlined),
                          label: Text(
                            isArabic
                                ? 'استكشاف لوحة الحرفي'
                                : 'Explore Artisan Dashboard',
                            style: GoogleFonts.cairo(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4A017),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        isArabic
                            ? 'يمكنك مشاهدة جميع الواجهات، لكن ستبقى الإجراءات مقفلة حتى موافقة الإدارة.'
                            : 'You can browse all screens, but actions remain locked until admin approval.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 12.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFFD4A017), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: secondaryTextColor, fontSize: 13, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _topBarButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: topButtonBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: chipBorderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: topIconColor),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: topIconColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
