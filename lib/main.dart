// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'widgets/role_selection_screen.dart';
// import 'screens/custom_order/custom_order_provider.dart';
// import 'screens/hire_order/hire_order_provider.dart';
// import 'app_state.dart';
// import 'widgets/customer_login_screen.dart';

// void main() async {
//   // Ensure Flutter binding is initialized before calling async
//   WidgetsFlutterBinding.ensureInitialized();

//   // Load environment variables
//   await dotenv.load(fileName: ".env");

//   runApp(
//     MultiProvider(
//       providers: [
//         ChangeNotifierProvider(create: (_) => AppState()),
//         ChangeNotifierProvider(create: (_) => CustomOrderProvider()),
//         ChangeNotifierProvider(create: (_) => HireOrderProvider()),
//       ],
//       child: const CraftGoApp(),
//     ),
//   );
// }

// class CraftGoApp extends StatelessWidget {
//   const CraftGoApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'CraftGo',
//       theme: ThemeData(
//         scaffoldBackgroundColor: Colors.transparent,
//         useMaterial3: true,
//       ),
//       initialRoute: '/',
//       routes: {
//         '/': (context) => const OnboardingScreen(),
//       },
//     );
//   }
// }

// // ==============================================================
// // OnboardingScreen – uses AppState correctly
// // ==============================================================

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _shimmerController;

//   @override
//   void initState() {
//     super.initState();
//     _shimmerController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..repeat();
//   }

//   @override
//   void dispose() {
//     _shimmerController.dispose();
//     super.dispose();
//   }

//   // ── Helper methods that take appState as parameter ────────────────
//   Color primaryTextColor(AppState state) =>
//       state.isDarkMode ? const Color(0xFFEFE6D8) : const Color(0xFF1E3A32);

//   Color secondaryTextColor(AppState state) =>
//       state.isDarkMode ? const Color(0xFFA89888) : const Color(0xFF3D5C4A);

//   Color get accentColor => const Color(0xFFE9BCB7);

//   Color topButtonBackground(AppState state) => state.isDarkMode
//       ? const Color(0xFF1E1420).withValues(alpha: 0.9)
//       : Colors.white.withValues(alpha: 0.75);

//   Color topIconColor(AppState state) =>
//       state.isDarkMode ? const Color(0xFFEFE6D8) : const Color(0xFF1E3A32);

//   String backgroundImage(AppState state) => state.isDarkMode
//       ? 'assets/images/dark-mobile.png'
//       : 'assets/images/light-mobile.png';

//   Color loginButtonColor(AppState state) =>
//       state.isDarkMode ? accentColor : const Color(0xFF1E3A32);

//   List<Color> logoShimmerColors(AppState state) => state.isDarkMode
//       ? [
//           const Color(0xFFE9BCB7),
//           Colors.white,
//           const Color(0xFFD4A88A),
//           Colors.white,
//           const Color(0xFFE9BCB7)
//         ]
//       : [
//           const Color(0xFF1E3A32),
//           const Color(0xFF5C3D1E),
//           const Color(0xFF29524A),
//           const Color(0xFF5C3D1E),
//           const Color(0xFF1E3A32)
//         ];

//   String titleText(AppState state) =>
//       state.isArabic ? "فن حقيقي بأيد موثوقة" : "Real Craft, Trusted Hands";

//   String descriptionText(AppState state) => state.isArabic
//       ? "منصة تجمع الحرفيين المبدعين مع عشاق الفن اليدوي، لتجربة تسوق فريدة تجمع بين الأصالة والجودة."
//       : "A platform connecting creative artisans with handcraft lovers, for a unique shopping experience that blends authenticity and quality.";

//   String loginText(AppState state) =>
//       state.isArabic ? "تسجيل الدخول" : "Log In";

//   String signUpText(AppState state) =>
//       state.isArabic ? "إنشاء حساب" : "Sign Up";

//   String guestText(AppState state) =>
//       state.isArabic ? "تصفح كزائر" : "Browse as Guest";

//   void _navigateToLogin(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const CustomerLoginScreen(),
//       ),
//     );
//   }

//   void _navigateToSignUp(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const RoleSelectionScreen(),
//       ),
//     );
//   }

//   void _navigateAsGuest(BuildContext context) {
//     final appState = context.read<AppState>();
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(appState.isArabic
//             ? "جاري الدخول كزائر..."
//             : "Entering as guest..."),
//         backgroundColor: accentColor,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ── Read appState once at the start of build ──────────────────────
//     final appState = context.watch<AppState>();
//     final isArabic = appState.isArabic;
//     final isDarkMode = appState.isDarkMode;
//     final direction = isArabic ? TextDirection.rtl : TextDirection.ltr;

//     // ── Compute all values using appState ─────────────────────────────
//     final primaryText = primaryTextColor(appState);
//     final secondaryText = secondaryTextColor(appState);
//     final bgImage = backgroundImage(appState);
//     final loginBtnColor = loginButtonColor(appState);
//     final shimmerColors = logoShimmerColors(appState);
//     final title = titleText(appState);
//     final description = descriptionText(appState);
//     final loginLabel = loginText(appState);
//     final signUpLabel = signUpText(appState);
//     final guestLabel = guestText(appState);
//     final topBg = topButtonBackground(appState);
//     final topIcon = topIconColor(appState);
//     final topBorder = isDarkMode
//         ? Colors.white.withValues(alpha: 0.15)
//         : Colors.black.withValues(alpha: 0.18);

//     return Directionality(
//       textDirection: direction,
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         body: Container(
//           decoration: BoxDecoration(
//             image: DecorationImage(
//               image: AssetImage(bgImage),
//               fit: BoxFit.cover,
//             ),
//           ),
//           child: SafeArea(
//             child: Center(
//               child: Container(
//                 constraints: const BoxConstraints(maxWidth: 430),
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 child: SingleChildScrollView(
//                   physics: const BouncingScrollPhysics(),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       // ── Top Bar ──────────────────────────────────────
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _topBarButton(
//                             icon: Icons.language,
//                             label: isArabic ? "EN" : "عربي",
//                             bg: topBg,
//                             iconColor: topIcon,
//                             borderColor: topBorder,
//                             onTap: () => appState.toggleLanguage(),
//                           ),
//                           const SizedBox(width: 10),
//                           _topBarButton(
//                             icon: isDarkMode
//                                 ? Icons.light_mode_outlined
//                                 : Icons.dark_mode_outlined,
//                             label: "",
//                             bg: topBg,
//                             iconColor: topIcon,
//                             borderColor: topBorder,
//                             onTap: () => appState.toggleTheme(),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),

//                       // ── Logo ──────────────────────────────────────────
//                       AnimatedBuilder(
//                         animation: _shimmerController,
//                         builder: (context, child) {
//                           final dx = _shimmerController.value;
//                           return ShaderMask(
//                             blendMode: BlendMode.srcIn,
//                             shaderCallback: (bounds) {
//                               return LinearGradient(
//                                 colors: shimmerColors,
//                                 stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
//                                 begin: Alignment(-1.0 + dx * 3, -0.3),
//                                 end: Alignment(1.0 + dx * 3, 0.3),
//                                 tileMode: TileMode.clamp,
//                               ).createShader(bounds);
//                             },
//                             child: Image.asset(
//                               'assets/images/logo.png',
//                               height: 120,
//                             ),
//                           );
//                         },
//                       ),
//                       const SizedBox(height: 16),

//                       // ── Title ──────────────────────────────────────────
//                       Text(
//                         title,
//                         textDirection:
//                             isArabic ? TextDirection.rtl : TextDirection.ltr,
//                         textAlign: TextAlign.center,
//                         style: GoogleFonts.elMessiri(
//                           color: primaryText,
//                           fontSize: 26,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       const SizedBox(height: 8),

//                       // ── Description ────────────────────────────────────
//                       Text(
//                         description,
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           color: secondaryText,
//                           fontSize: 13,
//                           height: 1.5,
//                         ),
//                       ),
//                       const SizedBox(height: 20),

//                       // ── Decorative images ─────────────────────────────
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _smallGlassCard(
//                             context,
//                             'assets/images/plate.jpg',
//                             60,
//                             80,
//                             isDarkMode,
//                           ),
//                           const SizedBox(width: 8),
//                           _smallGlassCard(
//                             context,
//                             'assets/images/pottery.jpg',
//                             70,
//                             90,
//                             isDarkMode,
//                           ),
//                           const SizedBox(width: 8),
//                           _smallGlassCard(
//                             context,
//                             'assets/images/jewelry.jpg',
//                             60,
//                             80,
//                             isDarkMode,
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),

//                       // ── Buttons ────────────────────────────────────────
//                       SizedBox(
//                         width: double.infinity,
//                         height: 48,
//                         child: OutlinedButton(
//                           style: OutlinedButton.styleFrom(
//                             side: BorderSide(color: loginBtnColor, width: 2),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(24),
//                             ),
//                           ),
//                           onPressed: () => _navigateToLogin(context),
//                           child: Text(
//                             loginLabel,
//                             style: TextStyle(
//                               color: loginBtnColor,
//                               fontSize: 15,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 10),

//                       SizedBox(
//                         width: double.infinity,
//                         height: 48,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: accentColor,
//                             foregroundColor: Colors.black,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(24),
//                             ),
//                             elevation: 0,
//                           ),
//                           onPressed: () => _navigateToSignUp(context),
//                           child: Text(
//                             signUpLabel,
//                             style: const TextStyle(
//                               fontSize: 15,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       TextButton(
//                         onPressed: () => _navigateAsGuest(context),
//                         child: Text(
//                           guestLabel,
//                           style: TextStyle(
//                             color: secondaryText,
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Helper widgets ────────────────────────────────────────────────────

//   Widget _topBarButton({
//     required IconData icon,
//     required String label,
//     required Color bg,
//     required Color iconColor,
//     required Color borderColor,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       borderRadius: BorderRadius.circular(20),
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//         decoration: BoxDecoration(
//           color: bg,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: borderColor),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 16, color: iconColor),
//             if (label.isNotEmpty) ...[
//               const SizedBox(width: 4),
//               Text(
//                 label,
//                 style: TextStyle(
//                   color: iconColor,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _smallGlassCard(
//     BuildContext context,
//     String imagePath,
//     double width,
//     double height,
//     bool isDarkMode,
//   ) {
//     return Container(
//       width: width,
//       height: height,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: isDarkMode
//               ? Colors.white.withValues(alpha: 0.25)
//               : Colors.white.withValues(alpha: 0.9),
//           width: 1.5,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.06),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(12),
//         child: Image.asset(imagePath, fit: BoxFit.cover),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'widgets/role_selection_screen.dart';
import 'screens/custom_order/custom_order_provider.dart';
import 'screens/hire_order/hire_order_provider.dart';
import 'app_state.dart';
import 'widgets/customer_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  final appState = AppState();
  await appState.loadSession();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider(create: (_) => CustomOrderProvider()),
        ChangeNotifierProvider(create: (_) => HireOrderProvider()),
      ],
      child: const CraftGoApp(),
    ),
  );
}

class CraftGoApp extends StatelessWidget {
  const CraftGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We’ll use a Consumer to listen to AppState changes
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'CraftGo',
          theme: ThemeData(
            scaffoldBackgroundColor: appState.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8),
            useMaterial3: true,
          ),
          // 🚀 Dynamically decide the initial route
          home: appState.isLoggedIn
              ? appState.getShellForActiveRole()
              : const OnboardingScreen(),
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/login': (context) => const CustomerLoginScreen(),
            '/roleSelection': (context) => const RoleSelectionScreen(),
          },
        );
      },
    );
  }
}

// ==============================================================
// OnboardingScreen – Gold/Navy Theme with 5-Image Collage
// ==============================================================

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  // ── Gold/Navy Theme Colors ──────────────────────────────────────
  static const Color goldBright = Color(0xFFFFD700);
  static const Color goldBrightLight = Color(0xFFFFEC8B);
  static const Color goldDark = Color(0xFFB8860B);
  static const Color navy = Color(0xFF0D1B33);
  static const Color navyLight = Color(0xFF1B3A66);

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  // ── Theme-aware getters ────────────────────────────────────────
  Color backgroundColor(AppState state) =>
      state.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);

  Color primaryTextColor(AppState state) =>
      state.isDarkMode ? Colors.white : Colors.black87;

  Color secondaryTextColor(AppState state) =>
      state.isDarkMode ? Colors.white70 : Colors.black54;

  Color topButtonBackground(AppState state) =>
      state.isDarkMode ? const Color(0xFF1C2431) : Colors.white;

  Color topIconColor(AppState state) =>
      state.isDarkMode ? Colors.white : Colors.black87;

  Color chipBorderColor(AppState state) =>
      state.isDarkMode ? Colors.white12 : Colors.black12;

  Color cardBorderColor(AppState state) =>
      state.isDarkMode ? Colors.white24 : Colors.black26;

  // Login button: outlined with navy in light mode, gold in dark mode
  Color loginButtonColor(AppState state) =>
      state.isDarkMode ? goldBright : navy;

  // Sign-up button gradient: gold gradient in dark mode, navy gradient in light mode
  List<Color> signUpGradient(AppState state) =>
      state.isDarkMode ? [goldBrightLight, goldBright] : [navyLight, navy];

  Color signUpTextColor_(AppState state) =>
      state.isDarkMode ? Colors.black : Colors.white;

  // Logo shimmer: gold tones for dark mode, navy/gold for light mode
  List<Color> logoShimmerColors(AppState state) => state.isDarkMode
      ? [goldBright, goldBrightLight, Colors.white, goldBrightLight, goldBright]
      : [goldDark, goldBright, Colors.white, goldBright, goldDark];

  // Feature chips accent color: gold in dark mode, navy in light mode
  Color chipIconColor(AppState state) => state.isDarkMode ? goldBright : navy;

  String titleText(AppState state) =>
      state.isArabic ? "فن حقيقي بأيد موثوقة" : "Real Craft, Trusted Hands";

  String descriptionText(AppState state) => state.isArabic
      ? "منصة تجمع الحرفيين المبدعين مع عشاق الفن اليدوي، لتجربة تسوق فريدة تجمع بين الأصالة والجودة."
      : "A platform connecting creative artisans with handcraft lovers, for a unique shopping experience that blends authenticity and quality.";

  String loginText(AppState state) =>
      state.isArabic ? "تسجيل الدخول" : "Log In";

  String signUpText(AppState state) =>
      state.isArabic ? "ابدأ رحلتك" : "Start Your Journey";

  String guestText(AppState state) =>
      state.isArabic ? "تصفح كزائر" : "Browse as Guest";

  void _navigateToLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CustomerLoginScreen(),
      ),
    );
  }

  void _navigateToSignUp(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
    );
  }

  void _navigateAsGuest(BuildContext context) {
    final appState = context.read<AppState>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(appState.isArabic
            ? "جاري الدخول كزائر..."
            : "Entering as guest..."),
        backgroundColor: goldBright,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ── Read appState ────────────────────────────────────────────
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final direction = isArabic ? TextDirection.rtl : TextDirection.ltr;

    // ── Compute all colors and text BEFORE using them ──────────
    final bg = backgroundColor(appState);
    final primaryText = primaryTextColor(appState);
    final secondaryText = secondaryTextColor(appState);
    final loginBtnColor = loginButtonColor(appState);
    final shimmerColors = logoShimmerColors(appState);
    final chipIcon = chipIconColor(appState);
    final topBg = topButtonBackground(appState);
    final topIcon = topIconColor(appState);
    final chipBorder = chipBorderColor(appState);
    final cardBorder = cardBorderColor(appState);
    final title = titleText(appState);
    final description = descriptionText(appState);
    final loginLabel = loginText(appState);
    final signUpLabel = signUpText(appState);
    final guestLabel = guestText(appState);
    final signUpGrad = signUpGradient(appState);
    final signUpTextColor = signUpTextColor_(appState);
    final topBorder = isDarkMode
        ? Colors.white.withValues(alpha: 0.15)
        : Colors.black.withValues(alpha: 0.18);

    return Directionality(
      textDirection: direction,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 430),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ── Top Bar ──────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _topBarButton(
                          icon: Icons.language,
                          label: isArabic ? "EN" : "عربي",
                          bg: topBg,
                          iconColor: topIcon,
                          borderColor: topBorder,
                          onTap: () => appState.toggleLanguage(),
                        ),
                        const SizedBox(width: 10),
                        _topBarButton(
                          icon: isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          label: "",
                          bg: topBg,
                          iconColor: topIcon,
                          borderColor: topBorder,
                          onTap: () => appState.toggleTheme(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // ── Logo ──────────────────────────────────────────
                    AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, child) {
                        final dx = _shimmerController.value;
                        return ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              colors: shimmerColors,
                              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
                              begin: Alignment(-1.0 + dx * 3, -0.3),
                              end: Alignment(1.0 + dx * 3, 0.3),
                              tileMode: TileMode.clamp,
                            ).createShader(bounds);
                          },
                          child: Image.asset(
                            'assets/images/logo.png',
                            height: 120,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // ── Title ──────────────────────────────────────────
                    Text(
                      title,
                      textDirection:
                          isArabic ? TextDirection.rtl : TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.elMessiri(
                        color: isDarkMode ? goldBright : goldDark,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Description ────────────────────────────────────
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── 5‑Image Collage ──────────────────────────────
                    Semantics(
                      label: isArabic
                          ? 'معرض أعمال الحرفيين من فخار ومجوهرات وسلال وغيرها'
                          : 'Showcase of craftsmen works including pottery, jewelry, and baskets',
                      child: SizedBox(
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 0,
                              top: 65,
                              child: _glassCard(
                                'assets/images/plate.jpg',
                                width: 95,
                                height: 120,
                                borderColor: cardBorder,
                              ),
                            ),
                            Positioned(
                              left: 55,
                              top: 35,
                              child: _glassCard(
                                'assets/images/pottery.jpg',
                                width: 105,
                                height: 135,
                                borderColor: cardBorder,
                              ),
                            ),
                            Positioned(
                              left: 125,
                              top: 0,
                              child: _glassCard(
                                'assets/images/jewelry.jpg',
                                width: 130,
                                height: 180,
                                borderColor: cardBorder,
                              ),
                            ),
                            Positioned(
                              right: 55,
                              top: 35,
                              child: _glassCard(
                                'assets/images/basket.jpg',
                                width: 105,
                                height: 135,
                                borderColor: cardBorder,
                              ),
                            ),
                            Positioned(
                              right: 0,
                              top: 65,
                              child: _glassCard(
                                'assets/images/crochet.jpg',
                                width: 95,
                                height: 120,
                                borderColor: cardBorder,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Feature Chips ──────────────────────────────────
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _featureChip(
                          icon: Icons.lightbulb_outline,
                          text: isArabic
                              ? "طلبات ذكية بالـ AI"
                              : "AI Smart Orders",
                          chipBg: topBg,
                          borderColor: chipBorder,
                          textColor: primaryText,
                          iconColor: chipIcon,
                        ),
                        _featureChip(
                          icon: Icons.balance,
                          text: isArabic ? "عروض تنافسية" : "Competitive Bids",
                          chipBg: topBg,
                          borderColor: chipBorder,
                          textColor: primaryText,
                          iconColor: chipIcon,
                        ),
                        _featureChip(
                          icon: Icons.shield_outlined,
                          text: isArabic ? "ضمان دفع آمن" : "Secure Escrow",
                          chipBg: topBg,
                          borderColor: chipBorder,
                          textColor: primaryText,
                          iconColor: chipIcon,
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // ── Start Journey Button (Gradient) ──────────────
                    AnimatedStartButton(
                      text: signUpLabel,
                      gradient: signUpGrad,
                      glowColor: isDarkMode ? goldBright : navy,
                      textColor: signUpTextColor,
                      onPressed: () => _navigateToSignUp(context),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────

  Widget _topBarButton({
    required IconData icon,
    required String label,
    required Color bg,
    required Color iconColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _glassCard(
    String imagePath, {
    required double width,
    required double height,
    required Color borderColor,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Image.asset(imagePath, fit: BoxFit.cover),
      ),
    );
  }

  Widget _featureChip({
    required IconData icon,
    required String text,
    required Color chipBg,
    required Color borderColor,
    required Color textColor,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: chipBg,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: textColor, fontSize: 12)),
        ],
      ),
    );
  }
}

// ── Custom Animated Start Button ─────────────────────────────────────────────
class AnimatedStartButton extends StatefulWidget {
  final String text;
  final List<Color> gradient;
  final Color glowColor;
  final Color textColor;
  final VoidCallback onPressed;

  const AnimatedStartButton({
    super.key,
    required this.text,
    required this.gradient,
    required this.glowColor,
    required this.textColor,
    required this.onPressed,
  });

  @override
  State<AnimatedStartButton> createState() => _AnimatedStartButtonState();
}

class _AnimatedStartButtonState extends State<AnimatedStartButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final glowVal = _glowAnimation.value;
            return Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: widget.gradient),
                boxShadow: [
                  BoxShadow(
                    color: widget.glowColor.withValues(alpha: 0.2 + (glowVal * 0.25)),
                    blurRadius: 10 + (glowVal * 10),
                    spreadRadius: 1 + (glowVal * 2),
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTapDown: (_) => setState(() => _isPressed = true),
                  onTapUp: (_) => setState(() => _isPressed = false),
                  onTapCancel: () => setState(() => _isPressed = false),
                  onTap: widget.onPressed,
                  splashColor: Colors.white.withValues(alpha: 0.2),
                  highlightColor: Colors.white.withValues(alpha: 0.1),
                  child: Center(
                    child: Text(
                      widget.text,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: widget.textColor,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

