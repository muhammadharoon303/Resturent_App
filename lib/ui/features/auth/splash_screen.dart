import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/firebase_auth_service.dart';
import '../../core/theme.dart';
import '../customer/main_shell_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainAnimController;
  late AnimationController _pulseAnimController;

  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _pulseGlowAnim;
  late Animation<Offset> _slideTextAnim;

  @override
  void initState() {
    super.initState();

    // Main entrance animation
    _mainAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Continuous pulse glow ring animation
    _pulseAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _mainAnimController, curve: Curves.easeOutBack),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _mainAnimController, curve: const Interval(0.0, 0.65, curve: Curves.easeIn)),
    );

    _slideTextAnim = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _mainAnimController, curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic)),
    );

    _pulseGlowAnim = Tween<double>(begin: 4.0, end: 20.0).animate(
      CurvedAnimation(parent: _pulseAnimController, curve: Curves.easeInOut),
    );

    _mainAnimController.forward();

    // Navigate to Login/Main Shell after 3.2 seconds
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      final authService = context.read<FirebaseAuthService>();
      final currentUser = authService.currentUser;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (context, animation, secondaryAnimation) => currentUser != null ? const MainShellScreen() : const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _mainAnimController.dispose();
    _pulseAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark Slate Tech Theme
      body: Stack(
        children: [
          // Background Gradient Overlay
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.2),
                radius: 1.2,
                colors: [
                  Color(0xFF1E293B),
                  Color(0xFF0F172A),
                  Color(0xFF020617),
                ],
              ),
            ),
          ),

          // Main Animated Logo & Branding Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Real Image Logo with Animated Glow Ring
                  AnimatedBuilder(
                    animation: _pulseGlowAnim,
                    builder: (context, child) {
                      return ScaleTransition(
                        scale: _scaleAnim,
                        child: Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryPink.withValues(alpha: 0.6),
                                blurRadius: _pulseGlowAnim.value,
                                spreadRadius: _pulseGlowAnim.value / 3,
                              ),
                              BoxShadow(
                                color: AppColors.accentTeal.withValues(alpha: 0.4),
                                blurRadius: _pulseGlowAnim.value * 1.5,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(85),
                            child: Image.asset(
                              'assets/images/quickgo_logo.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.primaryPink,
                                  child: const Icon(Icons.flash_on, size: 80, color: Colors.white),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // QuickGo Animated Brand Name
                  SlideTransition(
                    position: _slideTextAnim,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Quick',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                            ),
                          ),
                          Text(
                            'Go',
                            style: TextStyle(
                              color: AppColors.primaryPink,
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
