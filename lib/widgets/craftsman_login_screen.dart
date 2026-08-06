import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/auth_service.dart';
import '../services/session_service.dart';
import '../widgets/craftsman_registration_screen.dart';

class CraftsmanLoginScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  final Map<String, dynamic> selectedCategory;
  final String heroTag;

  const CraftsmanLoginScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.selectedCategory,
    required this.heroTag,
  });

  @override
  State<CraftsmanLoginScreen> createState() => _CraftsmanLoginScreenState();
}

class _CraftsmanLoginScreenState extends State<CraftsmanLoginScreen> {
  late bool isArabic;
  late bool isDarkMode;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    isArabic = widget.isArabic;
    isDarkMode = widget.isDarkMode;
  }

  // Colors mapping
  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);

  Color get primaryTextColor => isDarkMode ? Colors.white : Colors.black87;

  Color get secondaryTextColor => isDarkMode ? Colors.white70 : Colors.black54;

  Color get inputFillColor =>
      isDarkMode ? const Color(0xFF1C2431) : Colors.white;

  Color get borderColor => isDarkMode ? Colors.white12 : Colors.black12;

  Color get topIconColor => isDarkMode ? Colors.white : Colors.black87;

  Color get topButtonBackground =>
      isDarkMode ? const Color(0xFF1C2431) : Colors.white;

  Color get chipBorderColor => isDarkMode ? Colors.white12 : Colors.black12;

  void toggleLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
    widget.onToggleLanguage();
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    widget.onToggleTheme();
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
                    _topBarButton(
                      icon: isArabic
                          ? Icons.arrow_forward_ios
                          : Icons.arrow_back_ios,
                      label: "",
                      onTap: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        _topBarButton(
                          icon: Icons.language,
                          label: isArabic ? "EN" : "عربي",
                          onTap: toggleLanguage,
                        ),
                        const SizedBox(width: 10),
                        _topBarButton(
                          icon: isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          label: "",
                          onTap: toggleTheme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 430),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 20),
                              // Header Icon — Hero shared element from category card
                              Hero(
                                tag: widget.heroTag,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFF7B500), Color(0xFFD89A00)],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFF7B500).withValues(alpha: 0.3),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    widget.selectedCategory['icon'] as IconData? ?? Icons.login,
                                    size: 40,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Title
                              Text(
                                isArabic ? "تسجيل الدخول" : "Login",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.arefRuqaa(
                                  color: primaryTextColor,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              // Dynamic category subtitle
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD4A017).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFFD4A017).withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Text(
                                  isArabic
                                    ? 'للانضمام كحرفي في مجال ${widget.selectedCategory['titleAr'] ?? ''}'
                                    : 'To join as a craftsman in ${widget.selectedCategory['titleEn'] ?? ''}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFFD4A017),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Fields
                              _buildTextField(
                                label: isArabic
                                    ? "البريد الإلكتروني أو رقم الهاتف"
                                    : "Email or Phone",
                                icon: Icons.person_outline,
                                controller: _emailController,
                              ),
                              const SizedBox(height: 20),
                              _buildTextField(
                                label: isArabic ? "كلمة المرور" : "Password",
                                icon: Icons.lock_outline,
                                isPassword: true,
                                controller: _passwordController,
                              ),
                              const SizedBox(height: 15),

                              // Forgot Password
                              Align(
                                alignment: isArabic
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    isArabic
                                        ? "نسيت كلمة المرور؟"
                                        : "Forgot Password?",
                                    style: const TextStyle(
                                      color: Color(0xFFD4A017),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Login Button
                              Container(
                                width: double.infinity,
                                height: 55,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF7B500),
                                      Color(0xFFD89A00),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFF7B500,
                                      ).withValues(alpha: 0.3),
                                      blurRadius: 15,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () async {
                                          if (!_formKey.currentState!.validate()) return;
                                          setState(() => isLoading = true);

                                          final email = _emailController.text.trim();
                                          final password = _passwordController.text;

                                          // Capture context-dependents before async gaps
                                          final nav = Navigator.of(context);
                                          final messenger = ScaffoldMessenger.of(context);
                                          final appState = context.read<AppState>();

                                          final result = await AuthService.login(email, password);

                                          setState(() => isLoading = false);

                                          if (!mounted) return;

                                          if (result != null) {
                                            final token = await SessionService.getToken() ?? '';
                                            if (!mounted) return;

                                            final roles = List<String>.from(result['roles'] ?? ['customer']);
                                            // 🔍 DEBUG: طباعة الـ roles الراجعة من الباك-إند
                                            debugPrint('🔍 [CraftsmanLogin] result keys: ${result.keys.toList()}');
                                            debugPrint('🔍 [CraftsmanLogin] roles from backend: $roles');
                                            debugPrint('🔍 [CraftsmanLogin] raw result[roles]: ${result['roles']}');
                                            final isVerified = result['isVerified'] == true;
                                            appState.setAuth(
                                              userId: result['id']?.toString() ?? '',
                                              userName: result['name'] ?? '',
                                              token: token,
                                              roles: roles,
                                              isVerified: isVerified,
                                            );

                                            // ── هذه شاشة حرفيين — نُفعّل دائماً role artisan ──
                                            if (roles.contains('artisan')) {
                                              appState.setActiveRole('artisan');
                                              nav.pushAndRemoveUntil(
                                                MaterialPageRoute(
                                                  builder: (_) => appState.getShellForActiveRole(),
                                                ),
                                                (route) => false,
                                              );
                                            } else {
                                              // الحساب غير مسجل كحرفي
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: Text(isArabic
                                                      ? 'هذا الحساب غير مسجل كحرفي. يرجى إنشاء حساب حرفي جديد.'
                                                      : 'This account is not registered as an artisan.'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          } else {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(isArabic
                                                    ? 'فشلت العملية، تأكد من البيانات'
                                                    : 'Failed. Check your credentials.'),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2.5,
                                          ),
                                        )
                                      : Text(
                                          isArabic ? "دخول" : "Login",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                      color: isDarkMode
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),

                              // ── Register link ──────────────────────
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isArabic ? 'ليس لديك حساب؟ ' : 'No account? ',
                                    style: TextStyle(
                                      color: secondaryTextColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => CraftsmanRegistrationScreen(
                                            selectedCategory: widget.selectedCategory,
                                            isArabic: isArabic,
                                            isDarkMode: isDarkMode,
                                            onToggleLanguage: widget.onToggleLanguage,
                                            onToggleTheme: widget.onToggleTheme,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      isArabic ? 'إنشاء حساب جديد' : 'Create New Account',
                                      style: const TextStyle(
                                        color: Color(0xFFD4A017),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextEditingController? controller,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: primaryTextColor),
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: secondaryTextColor),
        prefixIcon: Icon(icon, color: secondaryTextColor),
        filled: true,
        fillColor: inputFillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFD4A017), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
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
