import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/login/view/login_screen.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:get/get.dart';
import 'package:tracivo/widgets/app_text.dart';

class ExitDialog {
  static Future<bool> showExitDialog(
    BuildContext context, {
    bool isOnboarding = false,
  }) async {
    final title = isOnboarding ? "Exit Onboarding" : "Exit App";
    final message = isOnboarding
        ? "Your onboarding progress will be lost. Do you want to exit?"
        : "Do you really want to close the app?";

    final shouldExit = await Get.dialog<bool>(
      Dialog(
        backgroundColor: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: EdgeInsets.all(context.w * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: AppText(
                  title,
                  fontSize: context.sp(18),
                  color: AppColors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: context.h * 0.008),
              AppText(
                message,
                fontSize: context.sp(14),
                color: AppColors.sub,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(height: context.h * 0.012),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: context.h * 0.055,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.blue,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: AppText(
                          'Cancel',
                          fontSize: context.sp(13),
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: context.w * 0.03),
                  Expanded(
                    child: SizedBox(
                      height: context.h * 0.055,
                      child: ElevatedButton(
                        onPressed: () {
                          if (isOnboarding) {
                            UserDataManager().clearUserData();
                            Get.offAll(() => LoginScreen());
                          } else {
                            SystemNavigator.pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.red,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: AppText(
                          'Exit',
                          fontSize: context.sp(13),
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    return shouldExit ?? false;
  }
}
