import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/delivery/delivery_dashboard_screen.dart';
import '../screens/delivery/delivery_history_screen.dart';
import '../screens/delivery/delivery_profile_screen.dart';
import 'package:craftgo/services/session_service.dart';

class DeliveryShell extends StatefulWidget {
  const DeliveryShell({super.key});

  @override
  State<DeliveryShell> createState() => _DeliveryShellState();
}

class _DeliveryShellState extends State<DeliveryShell> {
  int _currentIndex = 2; // Start on map tab
  bool _isArabic = true;
  bool _isDarkMode = true;
  String _deliveryName = 'مندوب';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final name = await SessionService.getName();
    if (mounted) setState(() => _deliveryName = name ?? 'مندوب');
  }

  void _toggleLanguage() => setState(() => _isArabic = !_isArabic);
  void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);

  Color get _bg =>
      _isDarkMode ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
  Color get _surface => _isDarkMode ? const Color(0xFF141414) : Colors.white;
  Color get _accent => const Color(0xFFE8B84B);
  Color get _unselected => _isDarkMode ? Colors.white38 : Colors.black38;

  @override
  Widget build(BuildContext context) {
    final titles = _isArabic
        ? ['حسابي', 'السجل', 'الخريطة']
        : ['Profile', 'History', 'Map'];

    final pages = [
      DeliveryProfileScreen(
        isArabic: _isArabic,
        isDarkMode: _isDarkMode,
        onToggleLanguage: _toggleLanguage,
        onToggleTheme: _toggleTheme,
        deliveryName: _deliveryName,
      ),
      DeliveryHistoryScreen(
        isArabic: _isArabic,
        isDarkMode: _isDarkMode,
        onToggleLanguage: _toggleLanguage,
        onToggleTheme: _toggleTheme,
      ),
      DeliveryDashboardScreen(
        isArabic: _isArabic,
        isDarkMode: _isDarkMode,
        onToggleLanguage: _toggleLanguage,
        onToggleTheme: _toggleTheme,
      ),
    ];

    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(backgroundColor: _bg, elevation: 0, toolbarHeight: 0),
        body: IndexedStack(index: _currentIndex, children: pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: _surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: _surface,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: _accent,
              unselectedItemColor: _unselected,
              selectedFontSize: 12,
              unselectedFontSize: 11,
              selectedLabelStyle:
                  GoogleFonts.cairo(fontWeight: FontWeight.bold),
              unselectedLabelStyle: GoogleFonts.cairo(),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline_rounded, size: 24),
                  activeIcon: const Icon(Icons.person_rounded, size: 26),
                  label: titles[0],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.history_rounded, size: 24),
                  activeIcon: const Icon(Icons.history_rounded, size: 26),
                  label: titles[1],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.map_outlined, size: 24),
                  activeIcon: const Icon(Icons.map_rounded, size: 26),
                  label: titles[2],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
