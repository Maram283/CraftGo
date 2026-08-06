import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../screens/exhibitions/exhibition_owner_dashboard.dart';
import '../screens/exhibitions/my_exhibitions_screen.dart';
import '../app_state.dart';

class ExhibitionOwnerShell extends StatelessWidget {
  final String ownerName;

  const ExhibitionOwnerShell({
    super.key,
    required this.ownerName,
  });

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;

    return Consumer<AppState>(
      builder: (context, state, child) {
        return _ExhibitionOwnerShellContent(
          ownerName: ownerName,
          isArabic: state.isArabic,
          isDarkMode: state.isDarkMode,
        );
      },
    );
  }
}

class _ExhibitionOwnerShellContent extends StatefulWidget {
  final String ownerName;
  final bool isArabic;
  final bool isDarkMode;

  const _ExhibitionOwnerShellContent({
    required this.ownerName,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<_ExhibitionOwnerShellContent> createState() => _ExhibitionOwnerShellContentState();
}

class _ExhibitionOwnerShellContentState extends State<_ExhibitionOwnerShellContent> {
  int _currentIndex = 0;

  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.1);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              widget.isArabic ? Icons.arrow_back_ios : Icons.arrow_back_ios_new,
              color: text,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'CraftGo',
            style: GoogleFonts.playfairDisplay(
              color: accent,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.language, color: text),
              onPressed: () => appState.toggleLanguage(),
            ),
            IconButton(
              icon: Icon(
                  widget.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  color: text),
              onPressed: () => appState.toggleTheme(),
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            ExhibitionOwnerDashboard(
              ownerName: widget.ownerName,
            ),
            MyExhibitionsScreen(),
            _ComingSoonPage(
              title: t('الإشعارات', 'Notifications'),
              icon: Icons.notifications_active_outlined,
            ),
            _ExhibitionOwnerProfilePage(
              ownerName: widget.ownerName,
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: surface,
          selectedItemColor: accent,
          unselectedItemColor: dim,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.cairo(),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: t('الرئيسية', 'Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.museum_outlined),
              activeIcon: const Icon(Icons.museum),
              label: t('معارضي', 'Exhibitions'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.notifications_outlined),
              activeIcon: const Icon(Icons.notifications),
              label: t('الإشعارات', 'Notifications'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: t('حسابي', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExhibitionOwnerProfilePage extends StatelessWidget {
  final String ownerName;

  const _ExhibitionOwnerProfilePage({required this.ownerName});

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

    String t(String ar, String en) => isArabic ? ar : en;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFF6A1B9A).withValues(alpha: 0.2),
            child: Text(
              isArabic ? ownerName.substring(0, 1) : ownerName.substring(0, 1),
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6A1B9A)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ownerName,
            style: GoogleFonts.cairo(
                color: text, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            'razan@craftgo.com',
            style: GoogleFonts.cairo(color: dim, fontSize: 16),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(context, t('معارض', 'Exhibitions'), '3'),
                Container(width: 1, height: 40, color: border),
                _buildStat(context, t('حرفيين', 'Artisans'), '8'),
                Container(width: 1, height: 40, color: border),
                _buildStat(context, t('طلبات', 'Requests'), '15'),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildOptionTile(context, Icons.settings_outlined, t('الإعدادات', 'Settings')),
          _buildOptionTile(context, Icons.help_outline, t('المساعدة والدعم', 'Help & Support')),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(t('تسجيل الخروج', 'Logout'),
                style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    final appState = context.watch<AppState>();
    final text = appState.isDarkMode ? Colors.white : Colors.black87;
    final dim = appState.isDarkMode ? Colors.white70 : Colors.black54;
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.cairo(
                color: text, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.cairo(color: dim, fontSize: 13)),
      ],
    );
  }

  Widget _buildOptionTile(BuildContext context, IconData icon, String title) {
    final appState = context.watch<AppState>();
    final text = appState.isDarkMode ? Colors.white : Colors.black87;
    final dim = appState.isDarkMode ? Colors.white70 : Colors.black54;
    final border = appState.isDarkMode ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);
    final isArabic = appState.isArabic;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border),
        ),
        child: Icon(icon, color: accent, size: 20),
      ),
      title: Text(title,
          style: GoogleFonts.cairo(
              color: text, fontSize: 16, fontWeight: FontWeight.bold)),
      trailing: Icon(isArabic ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
          color: dim, size: 16),
    );
  }
}

class _ComingSoonPage extends StatelessWidget {
  final String title;
  final IconData icon;

  const _ComingSoonPage({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final text = appState.isDarkMode ? Colors.white : Colors.black87;
    final dim = appState.isDarkMode ? Colors.white70 : Colors.black54;
    final isArabic = appState.isArabic;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: const Color(0xFFD4A017).withValues(alpha: 0.5)),
          const SizedBox(height: 20),
          Text(
            title,
            style: GoogleFonts.cairo(
                color: text, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic ? 'هذه الميزة قيد التطوير' : 'This feature is coming soon',
            style: GoogleFonts.cairo(color: dim, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
