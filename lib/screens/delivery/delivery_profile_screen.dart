import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:craftgo/services/session_service.dart';
import 'package:craftgo/app_state.dart';

class DeliveryProfileScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  final String deliveryName;

  const DeliveryProfileScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.deliveryName,
  });

  @override
  State<DeliveryProfileScreen> createState() => _DeliveryProfileScreenState();
}

class _DeliveryProfileScreenState extends State<DeliveryProfileScreen> {
  final double _walletBalance = 435.50;
  final String _bankAccountName = 'البنك العربي - حساب توفير';
  final String _bankAccountNumber = '**** **** **** 1234';

  Color get _bg => widget.isDarkMode ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
  Color get _textColor => widget.isDarkMode ? Colors.white : const Color(0xFF1A1A1A);
  Color get _subColor => widget.isDarkMode ? const Color(0x99FFFFFF) : const Color(0xFF888888);
  Color get _cardBg => widget.isDarkMode ? const Color(0xFF1A1A1A) : Colors.white;
  Color get _cardBorder => widget.isDarkMode ? const Color(0x33FFFFFF) : const Color(0xFFE5E0D8);
  static const Color _highlight = Color(0xFFE8B84B);

  String get _initials {
    final parts = widget.deliveryName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}';
    return parts[0].isNotEmpty ? parts[0][0] : 'م';
  }

  @override
  Widget build(BuildContext context) {
    final isAr = widget.isArabic;
    final isDark = widget.isDarkMode;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Header Section ──────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _highlight.withValues(alpha: 0.12),
                      _bg,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  children: [
                    // Top Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isAr ? 'حسابي' : 'My Profile',
                          style: GoogleFonts.cairo(
                            color: _textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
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
                            IconButton(
                              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 22),
                              onPressed: () => _handleLogout(context),
                              tooltip: isAr ? 'تسجيل خروج' : 'Logout',
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Avatar with Initials
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 94,
                          height: 94,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE8B84B), Color(0xFFD4A017)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _highlight.withValues(alpha: 0.45),
                                blurRadius: 24,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _initials,
                              style: GoogleFonts.cairo(
                                color: Colors.black87,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        // Online indicator
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: _bg, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withValues(alpha: 0.5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Name
                    Text(
                      widget.deliveryName,
                      style: GoogleFonts.cairo(
                        color: _textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Role Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: _highlight.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _highlight.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        isAr ? '🚗  مندوب توصيل معتمد' : '🚗  Certified Delivery Agent',
                        style: GoogleFonts.cairo(
                          color: _highlight,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Wallet Card ──────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _highlight.withValues(alpha: 0.18),
                            _highlight.withValues(alpha: 0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: _highlight.withValues(alpha: 0.35)),
                        boxShadow: [
                          BoxShadow(
                            color: _highlight.withValues(alpha: 0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isAr ? 'المحفظة' : 'Wallet',
                                style: GoogleFonts.cairo(color: _subColor, fontSize: 14),
                              ),
                              const Icon(Icons.account_balance_wallet_rounded, color: _highlight, size: 22),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₪ ${_walletBalance.toStringAsFixed(2)}',
                            style: GoogleFonts.cairo(
                              color: _highlight,
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            isAr ? 'الرصيد المتاح للسحب' : 'Available Balance',
                            style: GoogleFonts.cairo(color: _subColor, fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.arrow_circle_down_rounded, size: 18),
                            label: Text(
                              isAr ? 'سحب الرصيد' : 'Request Payout',
                              style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _highlight,
                              foregroundColor: Colors.black87,
                              minimumSize: const Size(double.infinity, 50),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Performance ──────────────────────────────────
                    Text(
                      isAr ? 'الأداء' : 'Performance',
                      style: GoogleFonts.cairo(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _metricCard(value: '98%', label: isAr ? 'معدل الإكمال' : 'Completion', icon: Icons.check_circle_outline_rounded, color: Colors.greenAccent.shade400)),
                        const SizedBox(width: 10),
                        Expanded(child: _metricCard(value: '4.9 ⭐', label: isAr ? 'التقييم' : 'Rating', icon: Icons.star_border_rounded, color: Colors.amber)),
                        const SizedBox(width: 10),
                        Expanded(child: _metricCard(value: '234', label: isAr ? 'مشوار' : 'Trips', icon: Icons.local_shipping_outlined, color: Colors.blueAccent)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Bank Account ─────────────────────────────────
                    Text(
                      isAr ? 'الحساب البنكي' : 'Bank Account',
                      style: GoogleFonts.cairo(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blueAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.account_balance_rounded, color: Colors.blueAccent, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_bankAccountName, style: GoogleFonts.cairo(color: _textColor, fontWeight: FontWeight.bold)),
                                Text(_bankAccountNumber, style: GoogleFonts.cairo(color: _subColor, fontSize: 13)),
                              ],
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: _highlight.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.edit_rounded, color: _highlight, size: 18),
                              onPressed: () => _showEditBankDialog(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Settings ─────────────────────────────────────
                    Text(
                      isAr ? 'الإعدادات' : 'Settings',
                      style: GoogleFonts.cairo(color: _textColor, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: _iconBox(Icons.directions_car_rounded, Colors.deepPurpleAccent),
                            title: Text(isAr ? 'مركبة التوصيل' : 'Vehicle', style: GoogleFonts.cairo(color: _textColor)),
                            subtitle: Text('Skoda Octavia - 2018', style: GoogleFonts.cairo(color: _subColor, fontSize: 12)),
                            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                          ),
                          Divider(height: 1, color: _cardBorder),
                          ListTile(
                            leading: _iconBox(Icons.language_rounded, Colors.blue),
                            title: Text(isAr ? 'اللغة' : 'Language', style: GoogleFonts.cairo(color: _textColor)),
                            trailing: GestureDetector(
                              onTap: widget.onToggleLanguage,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _highlight.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _highlight.withValues(alpha: 0.3)),
                                ),
                                child: Text(
                                  isAr ? 'عربي' : 'English',
                                  style: GoogleFonts.cairo(color: _highlight, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ),
                          ),
                          Divider(height: 1, color: _cardBorder),
                          ListTile(
                            leading: _iconBox(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, Colors.orangeAccent),
                            title: Text(isAr ? 'المظهر' : 'Theme', style: GoogleFonts.cairo(color: _textColor)),
                            trailing: Switch(
                              value: isDark,
                              activeThumbColor: _highlight,
                              activeTrackColor: _highlight.withValues(alpha: 0.4),
                              onChanged: (_) => widget.onToggleTheme(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Logout Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _handleLogout(context),
                        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                        label: Text(
                          isAr ? 'تسجيل الخروج' : 'Logout',
                          style: GoogleFonts.cairo(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _metricCard({required String value, required String label, required IconData icon, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.cairo(color: _textColor, fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          Text(label, style: GoogleFonts.cairo(color: _subColor, fontSize: 10), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  void _showEditBankDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          widget.isArabic ? 'تعديل الحساب البنكي' : 'Edit Bank Account',
          style: GoogleFonts.cairo(color: _textColor, fontWeight: FontWeight.bold),
        ),
        content: Text(
          widget.isArabic ? 'هذه الميزة ستكون متاحة قريباً.' : 'This feature will be available soon.',
          style: GoogleFonts.cairo(color: _subColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(widget.isArabic ? 'حسناً' : 'OK', style: GoogleFonts.cairo(color: _highlight)),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await SessionService.clearSession();
    if (!mounted) return;
    await context.read<AppState>().logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/onboarding',
      (route) => false,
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
