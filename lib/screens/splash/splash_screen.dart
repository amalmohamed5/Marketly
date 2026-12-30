import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../../services/language_service.dart';
import '../../services/theme_service.dart';
import '../auth/login_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;
  late Animation<Offset> _titleSlide;
  late Animation<double> _titleFade;
  late Animation<double> _taglineFade;
  late Animation<double> _lineWidth;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _initializeApp();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );

    // Logo Animation
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeIn),
    );

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    // Title Animation
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.3, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    // Tagline Animation
    _taglineFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.55, 0.9, curve: Curves.easeIn),
    );

    // Decorative Line Animation
    _lineWidth = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  Future<void> _initializeApp() async {
    await LanguageService.instance.init();
    await ThemeService.instance.init();
    await CartService.instance.loadCart();
    await FavoritesService.instance.loadFavorites();

    final prefs = await SharedPreferences.getInstance();
    final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;

    _navigationTimer = Timer(const Duration(milliseconds: 2800), () {
      if (!mounted) return;

      Widget targetScreen;
      if (onboardingCompleted) {
        targetScreen = const LoginScreen();
      } else {
        targetScreen = const OnboardingScreen();
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetScreen),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDarkOlive,
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Logo
            FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: Container(
                  width: 105,
                  height: 105,
                  decoration: BoxDecoration(
                    color: AppColors.warmBeige,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 58,
                    color: AppColors.primaryDarkOlive,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Animated App Name
            FadeTransition(
              opacity: _titleFade,
              child: SlideTransition(
                position: _titleSlide,
                child: Text(
                  'Marketly',
                  style: GoogleFonts.crimsonPro(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: AppColors.warmBeige,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Animated Tagline
            FadeTransition(
              opacity: _taglineFade,
              child: Text(
                'Shop smart. Live better.',
                style: GoogleFonts.commissioner(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.2,
                  color: AppColors.warmBeige,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Animated Decorative Line
            SizeTransition(
              sizeFactor: _lineWidth,
              axis: Axis.horizontal,
              axisAlignment: 0,
              child: Container(
                width: 45,
                height: 3,
                decoration: BoxDecoration(
                  color: AppColors.warmBeige,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
