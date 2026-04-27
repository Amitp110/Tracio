import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/profile/controller/profile_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:tracivo/widgets/snack_bar.dart';

class ChangePassword extends StatefulWidget {
  const ChangePassword({super.key});

  @override
  State<ChangePassword> createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  late ProfileController profileController;

  @override
  void initState() {
    profileController = Get.find<ProfileController>();
    super.initState();
  }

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
            onTap: () {
              profileController.resetChangePasswordForm();
              Get.back();
            },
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
          'Change Password',
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Obx(
        () => SafeArea(
          child: PopScope(
            canPop: true,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) return;
              profileController.resetChangePasswordForm();
            },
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
                          'Change Password',
                          fontSize: context.sp(20),
                          color: AppColors.blueDark_2,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(height: context.h * 0.01),
                        AppText(
                          'Update your password to keep your account secure.',
                          fontSize: context.sp(13),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w500,
                        ),
                        SizedBox(height: context.h * 0.02),
                        _buildFieldLabel(context, AppStrings.oldPassword),
                        SizedBox(height: context.h * 0.01),
                        _buildPasswordField(
                          context: context,
                          controller: profileController.oldPasswordController,
                          hintText: AppStrings.oldPasswordHint,
                          isVisible:
                              profileController.isOldPasswordVisible.value,
                          onToggle:
                              profileController.toggleOldPasswordVisibility,
                        ),
                        _buildOldPasswordErrorMessage(context),
                        SizedBox(height: context.h * 0.02),
                        _buildFieldLabel(context, AppStrings.newPassword),
                        SizedBox(height: context.h * 0.01),
                        _buildPasswordField(
                          context: context,
                          controller: profileController.newPasswordController,
                          hintText: AppStrings.newPasswordHint,
                          isVisible:
                              profileController.isNewPasswordVisible.value,
                          onToggle:
                              profileController.toggleNewPasswordVisibility,
                        ),
                        _buildNewPasswordErrorMessage(context),
                        SizedBox(height: context.h * 0.02),
                        _buildFieldLabel(context, AppStrings.confirmPassword),
                        SizedBox(height: context.h * 0.01),
                        _buildPasswordField(
                          context: context,
                          controller:
                              profileController.confirmPasswordController,
                          hintText: AppStrings.confirmPasswordHint,
                          isVisible:
                              profileController.isConfirmPasswordVisible.value,
                          onToggle:
                              profileController.toggleConfirmPasswordVisibility,
                        ),
                        _buildConfirmPasswordErrorMessage(context),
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
                  child: _buildUpdateButton(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconCard(BuildContext context) {
    return Container(
      height: context.h * 0.1,
      width: context.h * 0.1,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.08),
            blurRadius: 16,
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

  Widget _buildFieldLabel(BuildContext context, String title) {
    return AppText(
      title,
      fontSize: context.sp(12),
      color: AppColors.sub,
      fontWeight: FontWeight.w600,
    );
  }

  Widget _buildPasswordField({
    required BuildContext context,
    required TextEditingController controller,
    required String hintText,
    required bool isVisible,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: !isVisible,
      onChanged: (_) => profileController.validateChangePassword(),
      style: TextStyle(color: AppColors.text),
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          size: context.sp(18),
          color: AppColors.hint,
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: context.sp(13),
          color: AppColors.hint,
          fontWeight: FontWeight.w500,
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
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            isVisible ? Icons.visibility_off : Icons.visibility,
            size: context.sp(18),
            color: AppColors.hint,
          ),
        ),
      ),
    );
  }

  Widget _buildUpdateButton(BuildContext context) {
    final isValid =
        profileController.oldPasswordState.value == ValidationState.valid &&
        profileController.newPasswordState.value == ValidationState.valid &&
        profileController.confirmPasswordState.value == ValidationState.valid;

    return SizedBox(
      width: double.infinity,
      height: context.h * 0.065,
      child: ElevatedButton(
        onPressed: isValid && !profileController.isChangingPassword.value
            ? () async {
                if (!profileController.validateChangePassword()) return;
                final success = await profileController.chnagePassword();
                if (success) {
                  profileController.resetChangePasswordForm();
                  Get.back();
                  AppSnack.success('Updated', 'Password changed successfully.');
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          disabledBackgroundColor: const Color(0xFFCED6E0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: profileController.isChangingPassword.value
            ? SizedBox(
                height: context.sp(18),
                width: context.sp(18),
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: const AlwaysStoppedAnimation(AppColors.white),
                ),
              )
            : AppText(
                'Update Password',
                fontSize: context.sp(15),
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
      ),
    );
  }

  Widget _buildOldPasswordErrorMessage(BuildContext context) {
    if (profileController.oldPasswordState.value != ValidationState.invalid) {
      return const SizedBox.shrink();
    }
    final text = profileController.oldPasswordController.text.trim();
    final stored = profileController.storedPassword.value.trim();
    final message = text.isEmpty
        ? 'Please enter old password'
        : (stored.isNotEmpty && text != stored)
        ? 'Old password is incorrect'
        : 'Old password is invalid';
    return _buildErrorMessage(context, message);
  }

  Widget _buildNewPasswordErrorMessage(BuildContext context) {
    if (profileController.newPasswordState.value != ValidationState.invalid) {
      return const SizedBox.shrink();
    }
    final text = profileController.newPasswordController.text.trim();
    final message = text.isEmpty
        ? 'Please enter new password'
        : 'Password must be at least 5 characters';
    return _buildErrorMessage(context, message);
  }

  Widget _buildConfirmPasswordErrorMessage(BuildContext context) {
    if (profileController.confirmPasswordState.value !=
        ValidationState.invalid) {
      return const SizedBox.shrink();
    }
    final text = profileController.confirmPasswordController.text.trim();
    final newText = profileController.newPasswordController.text.trim();
    final message = text.isEmpty
        ? 'Please confirm new password'
        : text != newText
        ? 'Passwords do not match'
        : 'Invalid confirmation password';
    return _buildErrorMessage(context, message);
  }

  Widget _buildErrorMessage(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: AppText(
        message,
        fontSize: context.sp(11),
        color: AppColors.error,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
