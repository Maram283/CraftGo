import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../screens/exhibitions/exhibition_owner_dashboard.dart';
import '../screens/exhibitions/my_exhibitions_screen.dart';
import '../screens/exhibitions/craftsmen_browse_screen.dart';
import '../screens/exhibitions/community_exhibitions_screen.dart';
import '../app_state.dart';
import '../main.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class ExhibitionOwnerShell extends StatelessWidget {
  final String ownerName;

  const ExhibitionOwnerShell({
    super.key,
    required this.ownerName,
  });

  @override
  Widget build(BuildContext context) {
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
  State<_ExhibitionOwnerShellContent> createState() =>
      _ExhibitionOwnerShellContentState();
}

class _ExhibitionOwnerShellContentState
    extends State<_ExhibitionOwnerShellContent> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    // Dynamic name from AppState to keep Dashboard in sync across edits
    final String currentOwnerName = (appState.userName?.isNotEmpty ?? false)
        ? appState.userName!
        : widget.ownerName;

    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          automaticallyImplyLeading: false,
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
              ownerName: currentOwnerName, // Dynamically synced name
            ),
            const MyExhibitionsScreen(),
            CraftsmenBrowseScreen(
              exhibitions: appState.exhibitions,
            ),
            const CommunityExhibitionsScreen(),
            _ExhibitionOwnerProfilePage(
              initialOwnerName: currentOwnerName,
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
              label: t('â•ھط¯â”کآ„â•ھâ–’â•ھط®â”کأ¨â•ھâ”‚â”کأ¨â•ھط±', 'Home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.museum_outlined),
              activeIcon: const Icon(Icons.museum),
              label: t('â”کأ â•ھâ•£â•ھط¯â•ھâ–’â•ھâ•¢â”کأ¨', 'Exhibitions'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_outline),
              activeIcon: const Icon(Icons.people),
              label: t('â•ھط¯â”کآ„â•ھطµâ•ھâ–’â”کآپâ”کأ¨â”کأ¨â”کآ†', 'Artisans'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.explore_outlined),
              activeIcon: const Icon(Icons.explore),
              label: t('â•ھط¯â”کآ„â”کأ â•ھط´â•ھط²â”کأ â•ھâ•£', 'Community'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: t('â•ھطµâ•ھâ”‚â•ھط¯â•ھط°â”کأ¨', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

// ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ Profile Page ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
class _ExhibitionOwnerProfilePage extends StatefulWidget {
  final String initialOwnerName;

  const _ExhibitionOwnerProfilePage({required this.initialOwnerName});

  @override
  State<_ExhibitionOwnerProfilePage> createState() =>
      _ExhibitionOwnerProfilePageState();
}

class _ExhibitionOwnerProfilePageState
    extends State<_ExhibitionOwnerProfilePage> {
  String _name = '';
  String _email = '';
  String _phone = '';
  String _city = '';
  String _profileImage = '';
  bool _isLoading = true;
  String _error = '';

  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final user = await AuthService.getProfile();
      if (!mounted) return;
      if (user != null) {
        setState(() {
          _name = user['name'] ?? widget.initialOwnerName;
          _email = user['email'] ?? '';
          _phone = user['phone'] ?? '';
          _city = user['city'] ?? '';
          _profileImage = user['profileImage'] ?? '';
          _isLoading = false;
        });
        if (_name.isNotEmpty) {
          context.read<AppState>().updateUserName(_name);
        }
      } else {
        setState(() {
          _error = 'Failed to load profile';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String t(String ar, String en, [AppState? state]) =>
      (state?.isArabic ?? context.read<AppState>().isArabic) ? ar : en;

  // ط¸آ¤آ€ط¸آ¤آ€ Edit Profile Dialog ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
  void _showEditProfileDialog(BuildContext context, AppState appState) {
    final nameCtrl = TextEditingController(text: _name);
    final emailCtrl = TextEditingController(text: _email);
    final phoneCtrl = TextEditingController(text: _phone);
    final cityCtrl = TextEditingController(text: _city);
    final formKey = GlobalKey<FormState>();

    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final accent = const Color(0xFFD4A017);

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection:
            appState.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.edit, color: accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('â•ھط²â•ھâ•£â•ھآ»â”کأ¨â”کآ„ â•ھط¯â”کآ„â”کأ â”کآ„â”کآپ â•ھط¯â”کآ„â•ھâ”¤â•ھآ«â•ھâ•،â”کأ¨', 'Edit Profile', appState),
                  style: GoogleFonts.cairo(
                      color: text, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText: t('â•ھط¯â”کآ„â•ھط¯â•ھâ”‚â”کأ  â•ھط¯â”کآ„â”کأ¢â•ھط¯â”کأ â”کآ„', 'Full Name', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.person, color: accent),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? t('â”کأ¨â•ھâ–’â•ھط´â”کأ« â•ھط­â•ھآ»â•ھآ«â•ھط¯â”کآ„ â•ھط¯â”کآ„â•ھط¯â•ھâ”‚â”کأ ', 'Name is required', appState)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText:
                          t('â•ھط¯â”کآ„â•ھط°â•ھâ–’â”کأ¨â•ھآ» â•ھط¯â”کآ„â•ھط­â”کآ„â”کأ¢â•ھط²â•ھâ–’â”کأھâ”کآ†â”کأ¨', 'Email Address', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.email, color: accent),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return t('â”کأ¨â•ھâ–’â•ھط´â”کأ« â•ھط­â•ھآ»â•ھآ«â•ھط¯â”کآ„ â•ھط¯â”کآ„â•ھط°â•ھâ–’â”کأ¨â•ھآ» â•ھط¯â”کآ„â•ھط­â”کآ„â”کأ¢â•ھط²â•ھâ–’â”کأھâ”کآ†â”کأ¨',
                            'Email is required', appState);
                      }
                      if (!val.contains('@') || !val.contains('.')) {
                        return t('â•ھط°â•ھâ–’â”کأ¨â•ھآ» â•ھط­â”کآ„â”کأ¢â•ھط²â•ھâ–’â”کأھâ”کآ†â”کأ¨ â•ھâ•‘â”کأ¨â•ھâ–’ â•ھâ•،â•ھط¯â”کآ„â•ھطµ',
                            'Invalid email format', appState);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText: t('â•ھâ–’â”کأ©â”کأ  â•ھط¯â”کآ„â”کأ§â•ھط¯â•ھط²â”کآپ', 'Phone Number', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.phone, color: accent),
                    ),
                    validator: (val) => (val == null || val.trim().length < 8)
                        ? t('â•ھâ–’â”کأ©â”کأ  â”کأ§â•ھط¯â•ھط²â”کآپ â•ھâ•‘â”کأ¨â•ھâ–’ â•ھâ•،â•ھط¯â”کآ„â•ھطµ', 'Invalid phone number',
                            appState)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: cityCtrl,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText: t('â•ھط¯â”کآ„â”کأ â•ھآ»â”کأ¨â”کآ†â•ھط±', 'City', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.location_city, color: accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('â•ھط­â”کآ„â•ھâ•‘â•ھط¯â•ھط©', 'Cancel', appState),
                  style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() ?? false) {
                  final payload = {
                    'name': nameCtrl.text.trim(),
                    'email': emailCtrl.text.trim(),
                    'phone': phoneCtrl.text.trim(),
                    'city': cityCtrl.text.trim(),
                  };
                  try {
                    final response =
                        await ApiService.put('/auth/profile', body: payload);
                    if (!mounted) return;
                    if (response.statusCode == 200) {
                      final data = jsonDecode(response.body);
                      final updatedUser = data['user'];
                      setState(() {
                        _name = updatedUser['name'] ?? _name;
                        _email = updatedUser['email'] ?? _email;
                        _phone = updatedUser['phone'] ?? _phone;
                        _city = updatedUser['city'] ?? _city;
                      });
                      appState.updateUserName(_name);
                      Navigator.pop(ctx);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('â•ھط²â”کأ  â•ھط²â•ھطµâ•ھآ»â”کأ¨â•ھط³ â•ھط¯â”کآ„â”کأ â”کآ„â”کآپ â•ھط¯â”کآ„â•ھâ”¤â•ھآ«â•ھâ•،â”کأ¨ â•ھط°â”کآ†â•ھط´â•ھط¯â•ھطµ',
                              'Profile updated successfully', appState)),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else {
                      throw Exception('Failed to update');
                    }
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text(t('â”کآپâ•ھâ”¤â”کآ„ â•ھط¯â”کآ„â•ھط²â•ھطµâ•ھآ»â”کأ¨â•ھط³', 'Update failed', appState)),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              child: Text(
                t('â•ھطµâ”کآپâ•ھâ••', 'Save', appState),
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ط¸آ¤آ€ط¸آ¤آ€ Change Password Dialog ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
  void _showChangePasswordDialog(BuildContext context, AppState appState) {
    final currentPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final accent = const Color(0xFFD4A017);

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection:
            appState.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.lock, color: accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('â•ھط²â•ھâ•‘â”کأ¨â”کأ¨â•ھâ–’ â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’', 'Change Password', appState),
                  style: GoogleFonts.cairo(
                      color: text, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPassCtrl,
                    obscureText: true,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText: t(
                          'â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھط¯â”کآ„â•ھطµâ•ھط¯â”کآ„â”کأ¨â•ھط±', 'Current Password', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.lock_outline, color: accent),
                    ),
                    validator: (val) => (val == null || val.isEmpty)
                        ? t('â”کأ¨â•ھâ–’â•ھط´â”کأ« â•ھط­â•ھآ»â•ھآ«â•ھط¯â”کآ„ â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھط¯â”کآ„â•ھطµâ•ھط¯â”کآ„â”کأ¨â•ھط±',
                            'Enter current password', appState)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: newPassCtrl,
                    obscureText: true,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText:
                          t('â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھط¯â”کآ„â•ھط´â•ھآ»â”کأ¨â•ھآ»â•ھط±', 'New Password', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon: Icon(Icons.lock_reset, color: accent),
                    ),
                    validator: (val) => (val == null || val.length < 6)
                        ? t('â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â”کأ¨â•ھط´â•ھط° â•ھط«â”کآ† â•ھط²â”کأ¢â”کأھâ”کآ† 6 â•ھط«â•ھطµâ•ھâ–’â”کآپ â•ھâ•£â”کآ„â”کأ« â•ھط¯â”کآ„â•ھط«â”کأ©â”کآ„',
                            'Password must be at least 6 chars', appState)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: confirmPassCtrl,
                    obscureText: true,
                    style: TextStyle(color: text),
                    decoration: InputDecoration(
                      labelText: t('â•ھط²â•ھط«â”کأ¢â”کأ¨â•ھآ» â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھط¯â”کآ„â•ھط´â•ھآ»â”کأ¨â•ھآ»â•ھط±',
                          'Confirm New Password', appState),
                      labelStyle: TextStyle(color: dim),
                      prefixIcon:
                          Icon(Icons.check_circle_outline, color: accent),
                    ),
                    validator: (val) {
                      if (val != newPassCtrl.text) {
                        return t('â”کأ¢â”کآ„â”کأ â•ھط¯â•ھط² â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھâ•‘â”کأ¨â•ھâ–’ â”کأ â•ھط²â•ھâ•–â•ھط¯â•ھط°â”کأ©â•ھط±',
                            'Passwords do not match', appState);
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('â•ھط­â”کآ„â•ھâ•‘â•ھط¯â•ھط©', 'Cancel', appState),
                  style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(t('â•ھط²â”کأ  â•ھط²â•ھâ•‘â”کأ¨â”کأ¨â•ھâ–’ â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’ â•ھط°â”کآ†â•ھط´â•ھط¯â•ھطµ',
                          'Password changed successfully', appState)),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              child: Text(
                t('â•ھط²â•ھط«â”کأ¢â”کأ¨â•ھآ»', 'Confirm', appState),
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ط¸آ¤آ€ط¸آ¤آ€ Notification Preferences Dialog ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
  void _showNotificationPreferencesDialog(
      BuildContext context, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final accent = const Color(0xFFD4A017);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Directionality(
          textDirection:
              appState.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: AlertDialog(
            backgroundColor: surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Icon(Icons.notifications_active, color: accent, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t('â•ھط²â”کآپâ•ھâ•¢â”کأ¨â”کآ„â•ھط¯â•ھط² â•ھط¯â”کآ„â•ھط­â•ھâ”¤â•ھâ•£â•ھط¯â•ھâ–’â•ھط¯â•ھط²', 'Notification Preferences',
                        appState),
                    style: GoogleFonts.cairo(
                        color: text, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: Text(
                      t('â•ھط¯â”کآ„â•ھط­â•ھâ”¤â•ھâ•£â•ھط¯â•ھâ–’â•ھط¯â•ھط² â•ھط¯â”کآ„â”کآ„â•ھطµâ•ھâ••â”کأ¨â•ھط±', 'Push Notifications', appState),
                      style: TextStyle(color: text)),
                  subtitle: Text(
                      t('â•ھط²â”کآ†â•ھط°â”کأ¨â”کأ§â•ھط¯â•ھط² â”کآپâ”کأھâ•ھâ–’â”کأ¨â•ھط± â•ھâ•£â”کآ†â•ھآ» â”کأھâ•ھâ•،â”کأھâ”کآ„ â•ھâ•–â”کآ„â•ھط°â•ھط¯â•ھط² â•ھط´â•ھآ»â”کأ¨â•ھآ»â•ھط±',
                          'Instant alerts for new requests', appState),
                      style: TextStyle(color: dim, fontSize: 12)),
                  value: _pushNotifications,
                  activeTrackColor: accent,
                  onChanged: (val) {
                    setState(() => _pushNotifications = val);
                    setDialogState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text(
                      t('â•ھط­â•ھâ”¤â•ھâ•£â•ھط¯â•ھâ–’â•ھط¯â•ھط² â•ھط¯â”کآ„â•ھط°â•ھâ–’â”کأ¨â•ھآ»', 'Email Notifications', appState),
                      style: TextStyle(color: text)),
                  subtitle: Text(
                      t('â”کأ â”کآ„â•ھآ«â•ھâ•، â•ھط«â•ھâ”‚â•ھط°â”کأھâ•ھâ•£â”کأ¨ â•ھط°â•ھط¯â”کآ„â”کآ†â•ھâ”¤â•ھط¯â•ھâ•– â”کأھâ•ھط¯â”کآ„â•ھط²â”کأ©â•ھط¯â•ھâ–’â”کأ¨â•ھâ–’',
                          'Weekly digest of activity and reports', appState),
                      style: TextStyle(color: dim, fontSize: 12)),
                  value: _emailNotifications,
                  activeTrackColor: accent,
                  onChanged: (val) {
                    setState(() => _emailNotifications = val);
                    setDialogState(() {});
                  },
                ),
                SwitchListTile(
                  title: Text(t('â•ھâ–’â•ھâ”‚â•ھط¯â•ھط®â”کآ„ â”کآ†â•ھâ•،â”کأ¨â•ھط± SMS', 'SMS Alerts', appState),
                      style: TextStyle(color: text)),
                  subtitle: Text(
                      t('â•ھâ–’â•ھâ”‚â•ھط¯â•ھط®â”کآ„ â”کآ†â•ھâ•،â”کأ¨â•ھط± â”کآ„â”کآ„â•ھطµâ•ھط¯â”کآ„â•ھط¯â•ھط² â•ھط¯â”کآ„â•ھâ•£â•ھط¯â•ھط´â”کآ„â•ھط±',
                          'SMS messages for urgent events', appState),
                      style: TextStyle(color: dim, fontSize: 12)),
                  value: _smsNotifications,
                  activeTrackColor: accent,
                  onChanged: (val) {
                    setState(() => _smsNotifications = val);
                    setDialogState(() {});
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(t('â•ھط­â•ھâ•‘â”کآ„â•ھط¯â”کأ©', 'Close', appState),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ط¸آ¤آ€ط¸آ¤آ€ Privacy Policy Dialog ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
  void _showPrivacyPolicyDialog(BuildContext context, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final accent = const Color(0xFFD4A017);

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection:
            appState.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.privacy_tip_outlined, color: accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('â•ھâ”‚â”کأ¨â•ھط¯â•ھâ”‚â•ھط± â•ھط¯â”کآ„â•ھآ«â•ھâ•،â”کأھâ•ھâ•،â”کأ¨â•ھط±', 'Privacy Policy', appState),
                  style: GoogleFonts.cairo(
                      color: text, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t('â•ھâ”‚â”کأ¨â•ھط¯â•ھâ”‚â•ھط± â•ھط¯â”کآ„â•ھآ«â•ھâ•،â”کأھâ•ھâ•،â”کأ¨â•ھط± â”کآ„â”کأ â”کآ†â•ھâ•،â•ھط± CraftGo', 'CraftGo Privacy Policy'),
                  style: GoogleFonts.cairo(
                      color: accent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  t(
                    'â”کآ†â•ھطµâ”کآ† â”کآ†â”کآ„â•ھط²â•ھâ–“â”کأ  â•ھط°â•ھطµâ”کأ â•ھط¯â”کأ¨â•ھط± â•ھط°â”کأ¨â•ھط¯â”کآ†â•ھط¯â•ھط²â”کأ¢ â”کأھâ•ھâ”‚â•ھط´â”کآ„â”کأ¢ â•ھط¯â”کآ„â•ھط²â•ھط´â•ھط¯â•ھâ–’â”کأ¨. â”کأ¨â•ھط²â”کأ  â•ھط¯â•ھâ”‚â•ھط²â•ھآ«â•ھآ»â•ھط¯â”کأ  â•ھط°â”کأ¨â•ھط¯â”کآ†â•ھط¯â•ھط² â•ھط¯â”کآ„â”کأ â•ھâ•£â•ھط¯â•ھâ–’â•ھâ•¢ â”کأھâ•ھط¯â”کآ„â•ھط²â”کأھâ•ھط¯â•ھâ•،â”کآ„ â•ھطµâ•ھâ•،â•ھâ–’â”کأ¨â•ھط¯â”کأ¯ â”کآ„â•ھط²â”کأ â”کأ¢â”کأ¨â”کآ† â•ھط¯â”کآ„â•ھطµâ•ھâ–’â”کآپâ”کأ¨â”کأ¨â”کآ† â”کأھâ•ھط¯â”کآ„â•ھâ–“â”کأھâ•ھط¯â•ھâ–’ â”کأ â”کآ† â•ھط¯â”کآ„â•ھط²â”کآپâ•ھط¯â•ھâ•£â”کآ„ â”کأ â•ھâ•£ â”کأ â•ھâ•£â•ھط¯â•ھâ–’â•ھâ•¢â”کأ¢ â•ھط°â•ھâ”‚â”کآ„â•ھط¯â”کأ â•ھط± â”کأھâ•ھط«â”کأ â•ھط¯â”کآ†.',
                    'We are committed to protecting your data and commercial registration. Exhibition data and communication are used strictly to enable artisans and visitors to safely interact with your exhibitions.',
                    appState,
                  ),
                  style: TextStyle(color: dim, height: 1.5),
                ),
                const SizedBox(height: 12),
                Text(
                  t('â•ھطµâ”کأ â•ھط¯â”کأ¨â•ھط± â•ھط¯â”کآ„â•ھط°â”کأ¨â•ھط¯â”کآ†â•ھط¯â•ھط² â”کأھâ•ھط¯â”کآ„â•ھط²â•ھâ–’â•ھط¯â•ھآ«â”کأ¨â•ھâ•،', 'Data Protection & Licenses'),
                  style: GoogleFonts.cairo(
                      color: text, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  t(
                    'â”کأ¨â•ھط²â”کأ  â•ھط²â•ھâ”¤â”کآپâ”کأ¨â•ھâ–’ â•ھط´â”کأ â”کأ¨â•ھâ•£ â•ھط¯â”کآ„â•ھط²â•ھâ–’â•ھط¯â•ھآ«â”کأ¨â•ھâ•، â”کأھâ•ھط¯â”کآ„â•ھâ”‚â•ھط´â”کآ„â•ھط¯â•ھط² â”کآپâ”کأ¨ â•ھآ«â”کأھâ•ھط¯â•ھآ»â”کأ  â•ھطھâ”کأ â”کآ†â•ھط± â”کأھâ”کآپâ”کأ© â•ھط«â•ھâ•£â”کآ„â”کأ« â”کأ â•ھâ•£â•ھط¯â”کأ¨â”کأ¨â•ھâ–’ â•ھط¯â”کآ„â•ھط«â”کأ â•ھط¯â”کآ† â•ھط¯â”کآ„â”کأ â•ھط²â•ھط°â•ھâ•£â•ھط±.',
                    'All licenses and records are encrypted on secure servers following standard security practices.',
                    appState,
                  ),
                  style: TextStyle(color: dim, height: 1.5),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: accent),
              child: Text(
                t('â”کأ â”کأھâ•ھط¯â”کآپâ”کأ©', 'I Agree', appState),
                style: const TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ط¸آ¤آ€ط¸آ¤آ€ Logout Confirm Dialog ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€ط¸آ¤آ€
  void _confirmLogout(BuildContext context, AppState appState) {
    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection:
            appState.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            t('â•ھط²â•ھط«â”کأ¢â”کأ¨â•ھآ» â•ھط²â•ھâ”‚â•ھط´â”کأ¨â”کآ„ â•ھط¯â”کآ„â•ھآ«â•ھâ–’â”کأھâ•ھط´', 'Confirm Logout', appState),
            style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
          ),
          content: Text(
            t('â”کأ§â”کآ„ â•ھط«â”کآ†â•ھط² â”کأ â•ھط²â•ھط«â”کأ¢â•ھآ» â”کأ â”کآ† â•ھط²â•ھâ”‚â•ھط´â”کأ¨â”کآ„ â•ھط¯â”کآ„â•ھآ«â•ھâ–’â”کأھâ•ھط´â•ھط§',
                'Are you sure you want to log out?', appState),
            style: TextStyle(color: dim),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t('â•ھط­â”کآ„â•ھâ•‘â•ھط¯â•ھط©', 'Cancel', appState),
                  style: const TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await appState.logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/onboarding',
                  (route) => false,
                );
              },
              child: Text(t('â•ھط²â•ھâ”‚â•ھط´â”کأ¨â”کآ„ â•ھط¯â”کآ„â•ھآ«â•ھâ–’â”کأھâ•ھط´', 'Logout', appState),
                  style: const TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final border = isDarkMode
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);

    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: accent));
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(_error, style: TextStyle(color: text)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProfile,
              child: Text(t('â•ھط­â•ھâ•£â•ھط¯â•ھآ»â•ھط± â•ھط¯â”کآ„â”کأ â•ھطµâ•ھط¯â”کأھâ”کآ„â•ھط±', 'Retry', appState)),
            ),
          ],
        ),
      );
    }

    final exhibitionCount = appState.exhibitions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 10),

          // Avatar & Header
          CircleAvatar(
            radius: 46,
            backgroundColor: accent.withValues(alpha: 0.2),
            backgroundImage:
                _profileImage.isNotEmpty ? NetworkImage(_profileImage) : null,
            child: _profileImage.isEmpty
                ? Text(
                    _name.isNotEmpty ? _name[0] : 'R',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: accent),
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            _name,
            style: GoogleFonts.cairo(
                color: text, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            _email,
            style: GoogleFonts.cairo(color: dim, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            _phone.isNotEmpty
                ? _phone
                : t('â”کآ„â”کأ  â”کأ¨â•ھطµâ•ھآ»â•ھآ»', 'Not specified', appState),
            style: GoogleFonts.cairo(color: dim, fontSize: 13),
          ),
          const SizedBox(height: 10),

          // Registration Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified, size: 16, color: accent),
                const SizedBox(width: 6),
                Text(
                  '${t('â•ھط¯â”کآ„â•ھâ”‚â•ھط´â”کآ„ â•ھط¯â”کآ„â•ھط²â•ھط´â•ھط¯â•ھâ–’â”کأ¨ / â•ھط¯â”کآ„â•ھط²â•ھâ–’â•ھآ«â”کأ¨â•ھâ•،:', 'Reg / License:', appState)} CR-9048123-JO',
                  style: GoogleFonts.cairo(
                      color: text, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Edit Button
          ElevatedButton.icon(
            onPressed: () => _showEditProfileDialog(context, appState),
            icon: const Icon(Icons.edit, size: 16, color: Colors.black),
            label: Text(
              t('â•ھط²â•ھâ•£â•ھآ»â”کأ¨â”کآ„ â•ھط¯â”کآ„â”کأ â”کآ„â”کآپ â•ھط¯â”کآ„â•ھâ”¤â•ھآ«â•ھâ•،â”کأ¨', 'Edit Profile', appState),
              style: GoogleFonts.cairo(
                  color: Colors.black, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
          ),
          const SizedBox(height: 28),

          // Stats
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
                _buildStat(t('â”کأ â•ھâ•£â•ھط¯â•ھâ–’â•ھâ•¢', 'Exhibitions', appState),
                    '$exhibitionCount', text, dim),
                Container(width: 1, height: 40, color: border),
                _buildStat(t('â•ھطµâ•ھâ–’â”کآپâ”کأ¨â”کأ¨â”کآ†', 'Artisans', appState), '18', text, dim),
                Container(width: 1, height: 40, color: border),
                _buildStat(t('â•ھâ•–â”کآ„â•ھط°â•ھط¯â•ھط²', 'Requests', appState), '15', text, dim),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Settings Options
          Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                _buildOptionTile(
                  icon: Icons.lock_outline,
                  title: t('â•ھط²â•ھâ•‘â”کأ¨â”کأ¨â•ھâ–’ â”کأ¢â”کآ„â”کأ â•ھط± â•ھط¯â”کآ„â”کأ â•ھâ–’â”کأھâ•ھâ–’', 'Change Password', appState),
                  onTap: () => _showChangePasswordDialog(context, appState),
                  text: text,
                  dim: dim,
                  accent: accent,
                  border: border,
                  isArabic: isArabic,
                ),
                Divider(color: border, height: 1),
                _buildOptionTile(
                  icon: Icons.notifications_outlined,
                  title: t('â•ھط²â”کآپâ•ھâ•¢â”کأ¨â”کآ„â•ھط¯â•ھط² â•ھط¯â”کآ„â•ھط­â•ھâ”¤â•ھâ•£â•ھط¯â•ھâ–’â•ھط¯â•ھط²', 'Notification Preferences',
                      appState),
                  onTap: () =>
                      _showNotificationPreferencesDialog(context, appState),
                  text: text,
                  dim: dim,
                  accent: accent,
                  border: border,
                  isArabic: isArabic,
                ),
                Divider(color: border, height: 1),
                _buildOptionTile(
                  icon: Icons.privacy_tip_outlined,
                  title: t('â•ھâ”‚â”کأ¨â•ھط¯â•ھâ”‚â•ھط± â•ھط¯â”کآ„â•ھآ«â•ھâ•،â”کأھâ•ھâ•،â”کأ¨â•ھط±', 'Privacy Policy', appState),
                  onTap: () => _showPrivacyPolicyDialog(context, appState),
                  text: text,
                  dim: dim,
                  accent: accent,
                  border: border,
                  isArabic: isArabic,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout Button
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context, appState),
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            label: Text(
              t('â•ھط²â•ھâ”‚â•ھط´â”کأ¨â”کآ„ â•ھط¯â”کآ„â•ھآ«â•ھâ–’â”کأھâ•ھط´', 'Logout', appState),
              style:
                  GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(vertical: 14),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, Color text, Color dim) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.cairo(
                color: text, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.cairo(color: dim, fontSize: 13)),
      ],
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color text,
    required Color dim,
    required Color accent,
    required Color border,
    required bool isArabic,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: accent, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.cairo(
            color: text, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      trailing: Icon(
        isArabic ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
        color: dim,
        size: 16,
      ),
    );
  }
}



