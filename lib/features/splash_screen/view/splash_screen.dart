import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/bottombar/view/bottom_bar.dart';
import 'package:tracivo/features/login/view/login_screen.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();
    _ensureLocationPermission();
    _checkLoginSession();
  }

  Future<void> _ensureLocationPermission() async {
    final status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      await Permission.location.request();
    }

    final alwaysStatus = await Permission.locationAlways.status;
    if (!alwaysStatus.isGranted) {
      await Permission.locationAlways.request();
    }
  }

  Future<void> _checkLoginSession() async {
    // Splash visibility duration
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final isLoggedIn = UserDataManager().getLoginStatus();

    if (isLoggedIn) {
      Get.offAll(() => const BottomBar());
      return;
    }

    Get.offAll(() => const LoginScreen());
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          /// LOGO
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Image.asset(
                  AssetPath.splachImage,
                  width: context.widthPercent(80),
                  height: context.widthPercent(80),
                ),
              ),
            ),
          ),

          /// VERSION
          Positioned(
            bottom: context.heightPercent(3),
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Center(
                child: AppText(
                  '${AppStrings.version} ${AppStrings.appVersion}',
                  fontSize: context.sp(12),
                  letterSpacing: 0.5,
                  color: AppColors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
