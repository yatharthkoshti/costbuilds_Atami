import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/database_service.dart';
import '../../core/models/user_profile.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _lightAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // Total duration is 2.3 seconds
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );

    // 0.00s to 0.25s: fade in (0% to 11% of 2.3s)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.11, curve: Curves.easeIn),
      ),
    );

    // 0.45s to 1.45s: light sweep (20% to 63% of 2.3s)
    _lightAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.20, 0.63, curve: Curves.linear),
      ),
    );

    _controller.forward();

    // The route transition starts around 1.80s, we handle this by waiting for the full 2.3s
    // Since the actual visual transition starts at 1.80, we can trigger the navigation slightly early,
    // or just trigger it at 1.80s. 1.80s is roughly 1800ms.
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) {
        _navigate();
      }
    });
  }
  
  Future<void> _navigate() async {
    if (!mounted) return;
    
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final db = ref.read(databaseServiceProvider);
      var profile = await db.getUserProfile();
      
      if (profile == null) {
        // Auto-create missing profile
        final newProfile = UserProfile()
          ..uid = currentUser.uid
          ..googleEmail = currentUser.email ?? ''
          ..displayName = currentUser.displayName ?? 'Explorer'
          ..phoneNumber = currentUser.phoneNumber // E.g., if signed in via Phone Auth
          ..createdAt = DateTime.now()
          ..updatedAt = DateTime.now()
          ..hasCompletedOnboarding = true;
          
        await db.saveUserProfile(newProfile);
      }
      
      if (mounted) context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Pure black background
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ShaderMask(
                shaderCallback: (bounds) {
                  // The moving light effect
                  // It uses a gradient that creates a bright white band (the highlight) over dim grey text
                  return LinearGradient(
                    colors: const [
                      Color(0xFF333333), // Dim grey (base)
                      Color(0xFFFFFFFF), // Bright white (highlight)
                      Color(0xFF333333), // Dim grey (base)
                    ],
                    stops: const [0.0, 0.5, 1.0],
                    begin: Alignment(_lightAnimation.value - 0.5, 0),
                    end: Alignment(_lightAnimation.value + 0.5, 0),
                  ).createShader(bounds);
                },
                child: Text(
                  'ATAMI',
                  style: GoogleFonts.anton(
                    color: Colors.white, // The base color is determined by the shader
                    fontSize: 64,
                    letterSpacing: 8,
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
