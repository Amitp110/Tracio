import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tracivo/core/services/app_connectivity_controller.dart';
import 'package:tracivo/widgets/app_text.dart';

class NoInternetListener extends StatefulWidget {
  final Widget child;
  const NoInternetListener({super.key, required this.child});

  @override
  State<NoInternetListener> createState() => _NoInternetListenerState();
}

class _NoInternetListenerState extends State<NoInternetListener> {
  late final AppConnectivityController _controller;
  late final Worker _onlineWorker;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<AppConnectivityController>();
    _onlineWorker = ever(_controller.isOnline, (online) {
      if (online == true) {
        _runAfterBuild(_closeDialogIfVisible);
      } else {
        _runAfterBuild(_showNoInternetDialog);
      }
    });
  }

  @override
  void dispose() {
    _onlineWorker.dispose();
    super.dispose();
  }

  void _showNoInternetDialog() {
    if (_controller.isNoInternetDialogVisible.value) return;
    _controller.isNoInternetDialogVisible.value = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: AppText(
            'No Internet',
            fontSize: context.sp(16),
            color: AppColors.blue,
            fontWeight: FontWeight.w700,
          ),
          content: AppText(
            'Please check your connection.',
            fontSize: context.sp(13),
            color: AppColors.blue,
            fontWeight: FontWeight.w500,
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.blue,
                      side: BorderSide(color: AppColors.blue),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: AppText(
                      'Cancel',
                      fontSize: context.sp(13),
                      color: AppColors.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (Platform.isAndroid) {
                        try {
                          const panelIntent = AndroidIntent(
                            action:
                                'android.settings.PANEL_INTERNET_CONNECTIVITY',
                          );
                          await panelIntent.launch();
                        } catch (_) {
                          try {
                            const wifiIntent = AndroidIntent(
                              action: 'android.settings.WIFI_SETTINGS',
                            );
                            await wifiIntent.launch();
                          } catch (_) {
                            await openAppSettings();
                          }
                        }
                      } else {
                        await openAppSettings();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: AppText(
                      'Go to settings',
                      fontSize: context.sp(13),
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      barrierDismissible: false,
      useSafeArea: true,
    ).whenComplete(() {
      _controller.isNoInternetDialogVisible.value = false;
    });
  }

  void _closeDialogIfVisible() {
    if (!_controller.isNoInternetDialogVisible.value) return;
    if (Get.isDialogOpen ?? false) {
      Get.back();
    }
  }

  void _runAfterBuild(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      action();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
