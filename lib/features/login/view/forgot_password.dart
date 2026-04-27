import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/login/controller/login_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:tracivo/features/login/view/verify_otp.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  LoginController get controller {
    if (Get.isRegistered<LoginController>()) {
      return Get.find<LoginController>();
    }
    return Get.put(LoginController(), permanent: true);
  }

  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: AppColors.blueDark_2,
        leading: Padding(
          padding: EdgeInsets.all(context.w * 0.02),
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.blueDark_2, width: 0.1),
              ),
              child: Icon(
                Icons.chevron_left_rounded,
                color: AppColors.white,
                size: context.sp(22),
              ),
            ),
          ),
        ),
        title: AppText(
          AppStrings.forgotPassword,
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.w * 0.06,
                  context.h * 0.03,
                  context.w * 0.06,
                  context.h * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIconCard(context),
                    SizedBox(height: context.h * 0.025),
                    AppText(
                      'Forgot Password?',
                      fontSize: context.sp(20),
                      color: AppColors.blueDark_2,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: context.h * 0.01),
                    AppText(
                      'Enter your registered mobile number. We\'ll\nsend you an OTP to reset your password.',
                      fontSize: context.sp(13),
                      color: AppColors.sub,
                      fontWeight: FontWeight.w500,
                    ),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'Mobile Number',
                      fontSize: context.sp(13),
                      color: AppColors.sub,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: context.h * 0.01),
                    _buildInputField(context),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'New Password',
                      fontSize: context.sp(13),
                      color: AppColors.sub,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: context.h * 0.01),
                    _buildPasswordField(
                      context,
                      controller: controller.forgotPasswordController,
                      hintText: 'Enter new password',
                      isVisible: _isNewPasswordVisible,
                      onToggle: () => setState(
                        () => _isNewPasswordVisible = !_isNewPasswordVisible,
                      ),
                      onChanged: (_) => controller.onForgotPasswordChanged(),
                    ),
                    Obx(
                      () => controller.forgotPasswordError.value == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: EdgeInsets.only(
                                top: context.h * 0.008,
                                left: context.w * 0.01,
                              ),
                              child: AppText(
                                controller.forgotPasswordError.value!,
                                fontSize: context.sp(11),
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'Confirm New Password',
                      fontSize: context.sp(13),
                      color: AppColors.sub,
                      fontWeight: FontWeight.w600,
                    ),
                    SizedBox(height: context.h * 0.01),
                    _buildPasswordField(
                      context,
                      controller: controller.forgotConfirmPasswordController,
                      hintText: 'Confirm new password',
                      isVisible: _isConfirmPasswordVisible,
                      onToggle: () => setState(
                        () => _isConfirmPasswordVisible =
                            !_isConfirmPasswordVisible,
                      ),
                      onChanged: (_) => controller.onForgotPasswordChanged(),
                    ),
                    Obx(
                      () => controller.forgotConfirmPasswordError.value == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: EdgeInsets.only(
                                top: context.h * 0.008,
                                left: context.w * 0.01,
                              ),
                              child: AppText(
                                controller.forgotConfirmPasswordError.value!,
                                fontSize: context.sp(11),
                                color: AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w * 0.06,
                0,
                context.w * 0.06,
                context.h * 0.02,
              ),
              child: _buildSendOtpButton(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconCard(BuildContext context) {
    return Container(
      height: context.h * 0.09,
      width: context.h * 0.09,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.lock_outline_rounded,
        color: AppColors.blue,
        size: context.sp(32),
      ),
    );
  }

  Widget _buildInputField(BuildContext context) {
    return TextField(
      controller: controller.forgotMobileController,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      maxLength: 10,
      onChanged: controller.onForgotMobileChanged,
      decoration: InputDecoration(
        hintText: 'Enter 10-digit mobile number',
        hintStyle: TextStyle(
          fontSize: context.sp(13),
          color: AppColors.hint,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          Icons.phone_iphone_rounded,
          color: AppColors.hint,
          size: context.sp(18),
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.016,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.blue, width: 1.2),
        ),
        counterText: '',
      ),
    );
  }

  Widget _buildPasswordField(
    BuildContext context, {
    required TextEditingController controller,
    required String hintText,
    required bool isVisible,
    required VoidCallback onToggle,
    required ValueChanged<String> onChanged,
  }) {
    return TextField(
      controller: controller,
      obscureText: !isVisible,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: context.sp(13),
          color: AppColors.hint,
          fontWeight: FontWeight.w500,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            isVisible ? Icons.visibility_off : Icons.visibility,
            color: AppColors.hint,
            size: context.sp(18),
          ),
        ),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.016,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.blue, width: 1.2),
        ),
      ),
    );
  }

  Widget _buildSendOtpButton(BuildContext context) {
    return Obx(
      () => controller.canSendForgotOtp.value ||
              controller.isOtpSendSuccessfully.value
          ? SizedBox(
              width: double.infinity,
              height: context.h * 0.065,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: !controller.isOtpSendSuccessfully.value
                    ? () async {
                        final success = await controller.requestForgotOtp();
                        if (!success) return;
                        controller.startForgotOtpTimer();
                        Get.to(
                          () => VerifyOtpScreen(
                            mobile: controller.forgotMobileController.text
                                .trim(),
                            email: controller.forgotEmail.value,
                          ),
                        );
                      }
                    : null,
                child: controller.isOtpSendSuccessfully.value
                    ? SizedBox(
                        height: context.sp(18),
                        width: context.sp(18),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation(AppColors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText(
                            'Send OTP',
                            fontSize: context.sp(15),
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(width: context.w * 0.02),
                          Icon(
                            Icons.send_rounded,
                            color: AppColors.white,
                            size: context.sp(18),
                          ),
                        ],
                      ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
