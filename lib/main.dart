import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/core/services/app_connectivity_controller.dart';
import 'package:tracivo/features/login/repo/login_api_repo.dart';
import 'package:tracivo/features/splash_screen/view/splash_screen.dart';
import 'package:tracivo/services/location_background_service.dart';
import 'package:tracivo/widgets/no_internet_listener.dart';

import 'resource/resource.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await LocationBackgroundService.initialize();
    await _setupDependencies();

    runApp(const MyApp());
  }, (error, stackTrace) {});
}

Future<void> _setupDependencies() async {
  // Initialize TokenManager
  final userDataManager = UserDataManager();
  await userDataManager.init();

  // Setup DI
  Get.put(UserDataManager());
  Get.put(LoginApiRepository());
  Get.put(AppConnectivityController(), permanent: true);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      builder: (context, widget) {
        final mediaData = MediaQuery.of(context);

        final child = MediaQuery(
          data: mediaData.copyWith(textScaler: const TextScaler.linear(1.025)),
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.025)),
                  child: NoInternetListener(child: widget!),
                ),
              ),
            ],
          ),
        );

        if (Platform.isAndroid) {
          return SafeArea(top: false, child: child);
        }

        return child;
      },
    );
  }
}
