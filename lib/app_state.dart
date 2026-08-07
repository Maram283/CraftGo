// lib/app_state.dart
import 'package:flutter/material.dart';
import 'core/main_shell.dart';
import 'core/admin_shell.dart';
import 'core/craftsman_shell.dart';
import 'core/exhibition_owner_shell.dart';
import 'services/session_service.dart';
import 'services/craftsman_service.dart';

class AppState extends ChangeNotifier {
  // ──────────────────────────────────────────────────────────────
  String? _userId;
  String? _userName;
  String? _token;
  bool _isLoggedIn = false;
  bool _isGuest = false;
  bool _isVerified = false; // Artisan account approval status

  // ── Multiple Roles & Active Role ────────────────────────────────
  List<String> _roles = [];
  String? _activeRole; // 'customer', 'artisan', 'exhibition_owner', 'admin'

  String? get userId => _userId;
  String? get userName => _userName;
  String? get token => _token;
  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => _isGuest;
  bool get isVerified => _isVerified;
  List<String> get roles => _roles;
  String? get activeRole => _activeRole;

  // For backward compatibility
  String? get userRole => _activeRole;

  // ── Theme & Language ────────────────────────────────────────────
  bool _isArabic = true;
  bool _isDarkMode = true;

  bool get isArabic => _isArabic;
  bool get isDarkMode => _isDarkMode;

  // ── Language Toggle ─────────────────────────────────────────────
  void toggleLanguage() {
    _isArabic = !_isArabic;
    _saveSettings();
    notifyListeners();
  }

  void setLanguage(bool isArabic) {
    _isArabic = isArabic;
    _saveSettings();
    notifyListeners();
  }

  // ── Theme Toggle ────────────────────────────────────────────────
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveSettings();
    notifyListeners();
  }

  void setTheme(bool isDarkMode) {
    _isDarkMode = isDarkMode;
    _saveSettings();
    notifyListeners();
  }

  void _saveSettings() {
    SessionService.saveSettings(isArabic: _isArabic, isDarkMode: _isDarkMode);
  }

  // ── Session ─────────────────────────────────────────────────────
  Future<void> loadSession() async {
    final settings = await SessionService.getSettings();
    _isArabic = settings['isArabic'] ?? true;
    _isDarkMode = settings['isDarkMode'] ?? true;

    final session = await SessionService.getSession();
    final token = session['token'] as String?;
    if (token != null && token.isNotEmpty) {
      _userId = session['userId'] as String?;
      _userName = session['name'] as String?;
      _token = token;
      final rawRoles = session['roles'];
      _roles = rawRoles is List
          ? rawRoles.map((role) => role.toString()).toList()
          : <String>[];
      _isVerified = session['isVerified'] == true;
      _isLoggedIn = true;
      _isGuest = false;
      if (_roles.isNotEmpty) {
        if (_activeRole == null || !_roles.contains(_activeRole)) {
          _activeRole = _roles.contains('artisan') ? 'artisan' : _roles.first;
        }
      } else {
        _activeRole = null;
      }
      notifyListeners();
      print('Session loaded. Roles: $_roles, isVerified: $_isVerified');
    } else {
      // No token found — ensure state is fully cleared
      _userId = null;
      _userName = null;
      _token = null;
      _roles = [];
      _activeRole = null;
      _isLoggedIn = false;
      _isGuest = false;
      _isVerified = false;
    }
  }

  // ── Auth Methods ─────────────────────────────────────────────────
  void setAuth({
    required String userId,
    required String userName,
    required String token,
    List<String> roles = const [],
    bool isVerified = false,
  }) {
    _userId = userId;
    _userName = userName;
    _token = token;
    _roles = List<String>.from(roles);
    _isVerified = isVerified == true;
    _isLoggedIn = true;
    _isGuest = false;
    if (_roles.isNotEmpty) {
      _activeRole = _roles.contains('artisan') ? 'artisan' : _roles.first;
    } else {
      _activeRole = null;
    }
    print('Auth set. Roles: $roles, isVerified: $isVerified');
    notifyListeners();
  }

  // Called by admin panel when they approve an artisan
  void setVerified(bool value) {
    _isVerified = value;
    notifyListeners();
  }

  void setGuest() {
    _userId = 'guest-${DateTime.now().millisecondsSinceEpoch}';
    _userName = 'Guest';
    _roles = ['customer'];
    _activeRole = 'customer';
    _token = null;
    _isLoggedIn = false;
    _isGuest = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await SessionService.clearSession();
    _userId = null;
    _userName = null;
    _token = null;
    _roles = [];
    _activeRole = null;
    _isLoggedIn = false;
    _isGuest = false;
    _isVerified = false;
    notifyListeners();
  }

  // ── Role Management ─────────────────────────────────────────────
  void setActiveRole(String role) {
    if (_roles.contains(role)) {
      _activeRole = role;
      notifyListeners();
    }
  }

  bool hasRole(String role) => _roles.contains(role);

  // ── Update User Info ────────────────────────────────────────────
  void updateUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  // ── Convenience Getters (based on active role) ───────────────────
  bool get isCustomer => _activeRole == 'customer' || _isGuest;
  bool get isArtisan => _activeRole == 'artisan';
  bool get isAdmin => _activeRole == 'admin';
  bool get isExhibitionOwner => _activeRole == 'exhibition_owner';

  // ── Helper to get the appropriate shell widget ───────────────────
  Widget getShellForActiveRole() {
    // Guest mode always uses MainShell
    if (_isGuest) {
      return MainShell(
        isGuest: true,
        userName: 'Guest',
      );
    }

    switch (_activeRole) {
      case 'customer':
        return MainShell(
          isGuest: false,
          userName: _userName ?? 'User',
        );
      case 'artisan':
        return CraftsmanShell(
          isArabic: _isArabic,
          isDarkMode: _isDarkMode,
          onToggleLanguage: toggleLanguage,
          onToggleTheme: toggleTheme,
          craftsmanName: _userName ?? 'Artisan',
          craftsmanCategoryAr: 'حرف يدوية',
          craftsmanCategoryEn: 'Handicrafts',
          craftsmanCity: '',
          craftsmanBio: '',
          craftsmanExperience: '',
          verificationStatus: _isVerified ? 'approved' : 'pending_review',
          isVerified: _isVerified,
          isPending: !_isVerified,
        );
      case 'exhibition_owner':
        return ExhibitionOwnerShell(
          ownerName: _userName ?? 'Owner',
        );
      case 'admin':
        return AdminShell(
          isArabic: _isArabic,
          isDarkMode: _isDarkMode,
          onToggleLanguage: toggleLanguage,
          onToggleTheme: toggleTheme,
        );
      default:
        return MainShell(
          isGuest: false,
          userName: _userName ?? 'User',
        );
    }
  }

  // ── Global in-memory exhibitions list ────────────────────────────
  List<Map<String, dynamic>> _exhibitions = [];
  List<Map<String, dynamic>> _starredArtisans = [];
  List<Map<String, dynamic>> get exhibitions => _exhibitions;

  void toggleStarredArtisan(Map<String, dynamic> artisan) {
    final artisanId = artisan['id']?.toString() ?? '';
    if (artisanId.isEmpty) return;
    final index = _starredArtisans.indexWhere((a) => a['id']?.toString() == artisanId);
    if (index != -1) {
      _starredArtisans.removeAt(index);
      CraftsmanService.removeFavoriteArtisan(artisanId);
    } else {
      _starredArtisans.add(Map<String, dynamic>.from(artisan));
      CraftsmanService.addFavoriteArtisan(artisanId);
    }
    notifyListeners();
  }

  bool isArtisanStarred(String artisanId) {
    return _starredArtisans.any((a) => a['id']?.toString() == artisanId);
  }
}
