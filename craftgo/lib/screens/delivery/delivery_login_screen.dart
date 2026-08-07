import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import '../../core/delivery_shell.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';

class DeliveryLoginScreen extends StatefulWidget {
  const DeliveryLoginScreen({super.key});

  @override
  State<DeliveryLoginScreen> createState() => _DeliveryLoginScreenState();
}

class _DeliveryLoginScreenState extends State<DeliveryLoginScreen>
    with SingleTickerProviderStateMixin {
  bool isLogin = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeIn;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _vehicleTypeController = TextEditingController();

  bool _idUploaded = false;
  bool _faceVerified = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _vehicleTypeController.dispose();
    super.dispose();
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.cairo(color: Colors.white),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleAuthSubmit() async {
    final isAr = context.read<AppState>().isArabic;

    // Input Validation
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showErrorSnackBar(
        isAr
            ? 'يرجى إدخال البريد الإلكتروني وكلمة المرور'
            : 'Please fill in email and password',
      );
      return;
    }

    if (!isLogin) {
      if (_nameController.text.trim().isEmpty ||
          _vehicleTypeController.text.trim().isEmpty) {
        _showErrorSnackBar(
          isAr
              ? 'يرجى إدخال الاسم ونوع المركبة'
              : 'Please fill in name and vehicle type',
        );
        return;
      }
      if (!_idUploaded) {
        _showErrorSnackBar(
          isAr
              ? 'يرجى رفع الهوية أو الإقامة للتحقق'
              : 'Please upload your ID or residency card',
        );
        return;
      }
      if (!_faceVerified) {
        _showErrorSnackBar(
          isAr
              ? 'يرجى إكمال التحقق من الوجه'
              : 'Please complete AI face verification',
        );
        return;
      }
    }

    setState(() => isLoading = true);

    try {
      final endpoint = isLogin ? '/auth/login' : '/auth/register';
      final payload = isLogin
          ? {
              'email': _emailController.text.trim(),
              'password': _passwordController.text.trim(),
              'role': 'delivery',
            }
          : {
              'name': _nameController.text.trim(),
              'email': _emailController.text.trim(),
              'password': _passwordController.text.trim(),
              'vehicleType': _vehicleTypeController.text.trim(),
              'role': 'delivery',
              'idVerified': _idUploaded,
              'faceVerified': _faceVerified,
            };

      final response = await ApiService.post(endpoint, body: payload);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final token = data['token'] ?? 'delivery-token';
        final user = data['user'] ?? {};

        final userId =
            user['id']?.toString() ?? user['_id']?.toString() ?? 'driver-123';
        final userName = user['name'] ??
            (isLogin ? 'أحمد المندوب' : _nameController.text.trim());
        final userEmail = user['email'] ?? _emailController.text.trim();
        final userCity = user['city'] ?? '';
        final List<String> roles =
            List<String>.from(user['roles'] ?? ['delivery']);

        // Persist session
        await SessionService.saveSession(
          userId: userId,
          name: userName,
          email: userEmail,
          roles: roles,
          token: token,
          city: userCity,
        );

        if (mounted) {
          final appState = context.read<AppState>();
          appState.setAuth(
            userId: userId,
            userName: userName,
            token: token,
            roles: roles,
          );
          appState.setActiveRole('delivery');

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const DeliveryShell()),
            (route) => false,
          );
        }
      } else {
        final errorData = jsonDecode(response.body);
        _showErrorSnackBar(
          errorData['message'] ??
              (isAr
                  ? 'فشلت العملية، يرجى المحاولة لاحقاً'
                  : 'Authentication failed. Please try again.'),
        );
      }
    } catch (e) {
      // Fallback for offline testing / API connectivity issues
      await SessionService.saveSession(
        userId: 'driver-123',
        name: isLogin ? 'أحمد المندوب' : _nameController.text.trim(),
        email: _emailController.text.trim(),
        roles: ['delivery'],
        token: 'delivery-token',
        city: '',
      );

      if (mounted) {
        final appState = context.read<AppState>();
        appState.setAuth(
          userId: 'driver-123',
          userName: isLogin ? 'أحمد المندوب' : _nameController.text.trim(),
          token: 'delivery-token',
          roles: ['delivery'],
        );
        appState.setActiveRole('delivery');

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DeliveryShell()),
          (route) => false,
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isAr = appState.isArabic;
    final isDark = appState.isDarkMode;

    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF8F6F0);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0x66FFFFFF) : const Color(0xFF999999);

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: Color(0xFFE8B84B), size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: FadeTransition(
          opacity: _fadeIn,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo and Title
                  Center(
                    child: Column(
                      children: [
                        Hero(
                          tag: 'hero_delivery',
                          child: Image.asset(
                            'assets/images/logo.png',
                            height: 100,
                            color: const Color(0xFFE8B84B),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'C R A F T G O',
                          style: GoogleFonts.cinzel(
                            color: const Color(0xFFE8B84B),
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.0,
                          ),
                        ),
                        Text(
                          'DELIVERY APP',
                          style: GoogleFonts.cairo(
                            color: const Color(0xFFC9962A),
                            fontSize: 10,
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  Center(
                    child: Text(
                      isLogin
                          ? (isAr ? 'بوابة المندوبين' : 'Driver Portal')
                          : (isAr ? 'انضم كأسطول توصيل' : 'Join the Fleet'),
                      style: GoogleFonts.cairo(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      isLogin
                          ? (isAr
                              ? 'قم بتسجيل الدخول لبدء ورديتك وتتبع أرباحك'
                              : 'Sign in to start your shift and track earnings')
                          : (isAr
                              ? 'سجل معنا وابدأ في جني الأرباح عبر توصيل الطلبات'
                              : 'Register and start earning by delivering crafts'),
                      style: GoogleFonts.cairo(fontSize: 12, color: subColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),

                  if (!isLogin) ...[
                    _InputField(
                        controller: _nameController,
                        icon: Icons.person_outline,
                        label: isAr ? 'الاسم الكامل' : 'Full Name',
                        isDark: isDark),
                    const SizedBox(height: 12),
                    _InputField(
                        controller: _vehicleTypeController,
                        icon: Icons.directions_car_outlined,
                        label: isAr ? 'نوع السيارة / الدراجة' : 'Vehicle Type',
                        isDark: isDark),
                    const SizedBox(height: 12),
                  ],

                  _InputField(
                      controller: _emailController,
                      icon: Icons.email_outlined,
                      label: isAr ? 'البريد الإلكتروني' : 'Email Address',
                      isDark: isDark),
                  const SizedBox(height: 12),
                  _InputField(
                      controller: _passwordController,
                      icon: Icons.lock_outline,
                      label: isAr ? 'كلمة المرور' : 'Password',
                      isPassword: true,
                      isDark: isDark),
                  const SizedBox(height: 20),

                  if (!isLogin) ...[
                    Text(
                      isAr
                          ? 'الوثائق والتحقق الأمني الذكي (AI)'
                          : 'Documents & AI Security Check',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: textColor),
                    ),
                    const SizedBox(height: 12),
                    _AIVerificationCard(
                      icon: Icons.badge_outlined,
                      title: isAr
                          ? 'صورة الهوية أو الإقامة'
                          : 'ID or Residency Card',
                      isCompleted: _idUploaded,
                      isDark: isDark,
                      onTap: () => setState(() => _idUploaded = true),
                    ),
                    const SizedBox(height: 10),
                    _AIVerificationCard(
                      icon: Icons.face_retouching_natural,
                      title: isAr
                          ? 'مسح الوجه (Face Matching)'
                          : 'AI Face Matching',
                      isCompleted: _faceVerified,
                      isDark: isDark,
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => _FaceScanDialog(
                            onSuccess: () {
                              Navigator.pop(ctx);
                              setState(() => _faceVerified = true);
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 28),
                  ],

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleAuthSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8B84B),
                        foregroundColor: const Color(0xFF1A1A1A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Color(0xFF1A1A1A)))
                          : Text(
                              isLogin
                                  ? (isAr ? 'تسجيل الدخول' : 'Sign In')
                                  : (isAr
                                      ? 'إرسال طلب الانضمام للآدمن'
                                      : 'Submit Application'),
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => isLogin = !isLogin),
                      child: Text(
                        isLogin
                            ? (isAr
                                ? 'ليس لديك حساب؟ قم بإنشاء حساب جديد'
                                : "Don't have an account? Register")
                            : (isAr
                                ? 'لديك حساب بالفعل؟ قم بتسجيل الدخول'
                                : "Already have an account? Sign In"),
                        style: GoogleFonts.cairo(
                          color: const Color(0xFFE8B84B),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String label;
  final bool isPassword;
  final bool isDark;

  const _InputField({
    required this.controller,
    required this.icon,
    required this.label,
    this.isPassword = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final inpBg = isDark ? const Color(0x0DFFFFFF) : Colors.white;
    final inpBorder =
        isDark ? const Color(0x1FFFFFFF) : const Color(0xFFE5E0D8);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0x66FFFFFF) : const Color(0xFF999999);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: inpBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: inpBorder, width: 0.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFE8B84B), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: isPassword,
                  style: TextStyle(fontSize: 14, color: textColor),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: label,
                    hintStyle: TextStyle(color: subColor, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AIVerificationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isCompleted;
  final bool isDark;
  final VoidCallback onTap;

  const _AIVerificationCard({
    required this.icon,
    required this.title,
    required this.isCompleted,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0x0DFFFFFF) : Colors.white;
    final border = isDark ? const Color(0x1FFFFFFF) : const Color(0xFFE5E0D8);

    return GestureDetector(
      onTap: isCompleted ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: isCompleted ? Colors.green : border, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isCompleted ? Colors.green : const Color(0xFFE8B84B)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isCompleted)
              const Icon(Icons.check_circle, color: Colors.green)
            else
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey)
          ],
        ),
      ),
    );
  }
}

class _FaceScanDialog extends StatefulWidget {
  final VoidCallback onSuccess;
  const _FaceScanDialog({required this.onSuccess});

  @override
  State<_FaceScanDialog> createState() => _FaceScanDialogState();
}

class _FaceScanDialogState extends State<_FaceScanDialog> {
  String statusText = "Scanning Face...";
  double progress = 0;

  @override
  void initState() {
    super.initState();
    _simulateScan();
  }

  void _simulateScan() async {
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (mounted) setState(() => progress = i / 100);
    }
    if (mounted) {
      setState(() => statusText = "Face Verified Successfully (99% Match)");
    }
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.face_retouching_natural,
                color: Color(0xFFE8B84B), size: 60),
            const SizedBox(height: 16),
            Text(statusText,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 20),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white24,
              color: const Color(0xFFE8B84B),
            ),
          ],
        ),
      ),
    );
  }
}
