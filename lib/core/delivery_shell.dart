import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../screens/delivery/delivery_dashboard_screen.dart';
import '../screens/delivery/delivery_orders_screen.dart';
import '../screens/delivery/delivery_earnings_screen.dart';
import '../screens/delivery/delivery_notifications_screen.dart';
import '../screens/delivery/delivery_profile_screen.dart';
import '../app_state.dart';

class DeliveryShell extends StatefulWidget {
  const DeliveryShell({super.key});

  @override
  State<DeliveryShell> createState() => _DeliveryShellState();
}

class _DeliveryShellState extends State<DeliveryShell> {
  int _currentIndex = 0;

  // ظ¤ظ¤ Theme getters (using AppState) ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  Color get bg => context.watch<AppState>().isDarkMode
      ? const Color(0xFF0D1420)
      : const Color(0xFFF5F6F8);
  Color get surface => context.watch<AppState>().isDarkMode
      ? const Color(0xFF1C2431)
      : Colors.white;
  Color get text =>
      context.watch<AppState>().isDarkMode ? Colors.white : Colors.black87;
  Color get dim =>
      context.watch<AppState>().isDarkMode ? Colors.white70 : Colors.black54;
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) =>
      context.watch<AppState>().isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;

    final titles = [
      t('╪د┘╪▒╪خ┘è╪│┘è╪ر', 'Home'),
      t('╪د┘╪╖┘╪ذ╪د╪ز', 'Orders'),
      t('╪د┘╪ث╪▒╪ذ╪د╪ص', 'Earnings'),
      t('╪د┘╪ح╪┤╪╣╪د╪▒╪د╪ز', 'Notifications'),
      t('╪ص╪│╪د╪ذ┘è', 'Profile'),
    ];

    final pages = [
      DeliveryDashboardScreen(
        isArabic: isArabic,
        isDarkMode: isDarkMode,
        onToggleLanguage: appState.toggleLanguage,
        onToggleTheme: appState.toggleTheme,
      ),
      const DeliveryOrdersScreen(),
      const DeliveryEarningsScreen(),
      const DeliveryNotificationsScreen(),
      DeliveryProfileScreen(
        isArabic: isArabic,
        isDarkMode: isDarkMode,
        onToggleLanguage: appState.toggleLanguage,
        onToggleTheme: appState.toggleTheme,
        deliveryName: appState.userName ?? '┘à┘╪»┘ê╪ذ',
      ),
    ];

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          toolbarHeight: 0,
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 15,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: surface,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: accent,
              unselectedItemColor: dim,
              selectedFontSize: 12,
              unselectedFontSize: 11,
              selectedLabelStyle:
                  GoogleFonts.cairo(fontWeight: FontWeight.bold),
              unselectedLabelStyle: GoogleFonts.cairo(),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_outlined, size: 24),
                  activeIcon: const Icon(Icons.home, size: 26),
                  label: titles[0],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.receipt_long_outlined, size: 24),
                  activeIcon: const Icon(Icons.receipt_long, size: 26),
                  label: titles[1],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.account_balance_wallet_outlined,
                      size: 24),
                  activeIcon:
                      const Icon(Icons.account_balance_wallet, size: 26),
                  label: titles[2],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.notifications_outlined, size: 24),
                  activeIcon: const Icon(Icons.notifications, size: 26),
                  label: titles[3],
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline_rounded, size: 24),
                  activeIcon: const Icon(Icons.person_rounded, size: 26),
                  label: titles[4],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../screens/delivery/delivery_dashboard_screen.dart';
// import '../screens/delivery/delivery_history_screen.dart';
// import '../screens/delivery/delivery_profile_screen.dart';
// import 'package:craftgo/services/session_service.dart';

// class DeliveryShell extends StatefulWidget {
//   const DeliveryShell({super.key});

//   @override
//   State<DeliveryShell> createState() => _DeliveryShellState();
// }

// class _DeliveryShellState extends State<DeliveryShell> {
//   int _currentIndex = 2; // Start on map tab
//   bool _isArabic = true;
//   bool _isDarkMode = true;
//   String _deliveryName = '┘à┘╪»┘ê╪ذ';

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     final name = await SessionService.getName();
//     if (mounted) setState(() => _deliveryName = name ?? '┘à┘╪»┘ê╪ذ');
//   }

//   void _toggleLanguage() => setState(() => _isArabic = !_isArabic);
//   void _toggleTheme() => setState(() => _isDarkMode = !_isDarkMode);

//   Color get _bg =>
//       _isDarkMode ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
//   Color get _surface => _isDarkMode ? const Color(0xFF141414) : Colors.white;
//   Color get _accent => const Color(0xFFE8B84B);
//   Color get _unselected => _isDarkMode ? Colors.white38 : Colors.black38;

//   @override
//   Widget build(BuildContext context) {
//     final titles = _isArabic
//         ? ['╪ص╪│╪د╪ذ┘è', '╪د┘╪│╪ش┘', '╪د┘╪«╪▒┘è╪╖╪ر']
//         : ['Profile', 'History', 'Map'];

//     final pages = [
//       DeliveryProfileScreen(
//         isArabic: _isArabic,
//         isDarkMode: _isDarkMode,
//         onToggleLanguage: _toggleLanguage,
//         onToggleTheme: _toggleTheme,
//         deliveryName: _deliveryName,
//       ),
//       DeliveryHistoryScreen(
//         isArabic: _isArabic,
//         isDarkMode: _isDarkMode,
//         onToggleLanguage: _toggleLanguage,
//         onToggleTheme: _toggleTheme,
//       ),
//       DeliveryDashboardScreen(
//         isArabic: _isArabic,
//         isDarkMode: _isDarkMode,
//         onToggleLanguage: _toggleLanguage,
//         onToggleTheme: _toggleTheme,
//       ),
//     ];

//     return Directionality(
//       textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
//       child: Scaffold(
//         backgroundColor: _bg,
//         appBar: AppBar(backgroundColor: _bg, elevation: 0, toolbarHeight: 0),
//         body: IndexedStack(index: _currentIndex, children: pages),
//         bottomNavigationBar: Container(
//           decoration: BoxDecoration(
//             color: _surface,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.2),
//                 blurRadius: 20,
//                 offset: const Offset(0, -4),
//               ),
//             ],
//           ),
//           child: Theme(
//             data: Theme.of(context).copyWith(
//               splashColor: Colors.transparent,
//               highlightColor: Colors.transparent,
//             ),
//             child: BottomNavigationBar(
//               currentIndex: _currentIndex,
//               onTap: (i) => setState(() => _currentIndex = i),
//               backgroundColor: _surface,
//               type: BottomNavigationBarType.fixed,
//               selectedItemColor: _accent,
//               unselectedItemColor: _unselected,
//               selectedFontSize: 12,
//               unselectedFontSize: 11,
//               selectedLabelStyle:
//                   GoogleFonts.cairo(fontWeight: FontWeight.bold),
//               unselectedLabelStyle: GoogleFonts.cairo(),
//               items: [
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.person_outline_rounded, size: 24),
//                   activeIcon: const Icon(Icons.person_rounded, size: 26),
//                   label: titles[0],
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.history_rounded, size: 24),
//                   activeIcon: const Icon(Icons.history_rounded, size: 26),
//                   label: titles[1],
//                 ),
//                 BottomNavigationBarItem(
//                   icon: const Icon(Icons.map_outlined, size: 24),
//                   activeIcon: const Icon(Icons.map_rounded, size: 26),
//                   label: titles[2],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
