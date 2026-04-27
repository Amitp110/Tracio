import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/bottombar/controller/bottom_bar_controller.dart';
import 'package:tracivo/features/bottombar/view/bottom_bar.dart';
import 'package:tracivo/features/login/repo/login_api_repo.dart';
import 'package:tracivo/features/login/view/login_screen.dart';
import 'package:tracivo/widgets/snack_bar.dart';

class LoginController extends GetxController {
  final loginService = LoginApiRepository();

  /// Login Related Variables
  final Rx<ValidationState> mobileState = ValidationState.initial.obs;
  final Rx<ValidationState> passwordState = ValidationState.initial.obs;
  final mobileNumberController = TextEditingController();
  final passwordController = TextEditingController();
  var isLoading = false.obs;

  final RxBool isPasswordVisible = false.obs;
  final RxBool rememberMe = false.obs;

  /// Forgot Password Related Variables
  final forgotMobileController = TextEditingController();
  final forgotPasswordController = TextEditingController();
  final forgotConfirmPasswordController = TextEditingController();
  final RxBool canSendForgotOtp = false.obs;
  final RxnString forgotPasswordError = RxnString();
  final RxnString forgotConfirmPasswordError = RxnString();

  final RxString forgotOtpValue = ''.obs;
  final RxBool canVerifyForgotOtp = false.obs;
  final RxInt forgotOtpRemainingSeconds = 120.obs;
  final RxString forgotGeneratedOtp = ''.obs;
  final RxString forgotEmail = ''.obs;
  var isOtpSendSuccessfully = false.obs;
  var isPasswordUpdatedSuccessfully = false.obs;
  Timer? _forgotOtpTimer;

  /// ********************************** LOGIN FUNCTIONS **********************************

  bool isValid() {
    final mobileText = mobileNumberController.text.trim();
    final passwordText = passwordController.text;

    if (mobileText.isEmpty) {
      mobileState.value = ValidationState.initial;
    } else if (mobileText.isValidPhone || mobileText.isValidEmail) {
      mobileState.value = ValidationState.valid;
    } else {
      mobileState.value = ValidationState.invalid;
    }

    if (passwordText.isEmpty) {
      passwordState.value = ValidationState.initial;
    } else if (passwordText.length > 4) {
      passwordState.value = ValidationState.valid;
    } else {
      passwordState.value = ValidationState.invalid;
    }

    return mobileState.value == ValidationState.valid &&
        passwordState.value == ValidationState.valid;
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    if (!isValid()) return;

    isLoading.value = true;

    try {
      final mobileNumber = mobileNumberController.text.trim();
      final password = passwordController.text.trim();

      final response = await loginService.loginUserAPI(
        number: mobileNumber,
        password: password,
        deviceId: "",
      );
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          final userId = (r['user_id'] ?? '').toString();
          final name = (r['name'] ?? '').toString();
          final contactAlt = r['contact_no_alt']?.toString();
          final email = r['email']?.toString();
          final profilePic = r['profile_pic']?.toString();
          final regDate = r['reg_date']?.toString();
          final reportingManager = r['reporting_manager']?.toString();

          if (userId.isEmpty || name.isEmpty) {
            AppSnack.error("Error", "Invalid user data received.");
            return;
          }

          await UserDataManager().saveLoginUserData(
            mobileNumberL: mobileNumber,
            passwordL: password,
            userIdL: userId,
            nameL: name,
            rememberMe: rememberMe.value,
            contactNoAltL: contactAlt,
            emailL: email,
            profilePhotoL: profilePic,
            regDateL: regDate,
            reportingManager: reportingManager,
          );

          if (Get.isRegistered<BottomBarController>()) {
            Get.find<BottomBarController>().resetToHome();
          }
          Get.offAll(() => const BottomBar());
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isLoading.value = false;
    }
  }

  /// ********************************** LOGIN FUNCTIONS **********************************

  /// ********************************** FORGOT PASSOWRD FUNCTIONS **********************************

  void onForgotMobileChanged(String value) {
    _updateForgotPasswordValidation();
  }

  void onForgotPasswordChanged() {
    _updateForgotPasswordValidation();
  }

  void _updateForgotPasswordValidation() {
    final password = forgotPasswordController.text.trim();
    final confirm = forgotConfirmPasswordController.text.trim();

    forgotPasswordError.value =
        password.isNotEmpty && password.length < 4
        ? 'password should be 4 char'
        : null;

    forgotConfirmPasswordError.value =
        confirm.isNotEmpty && password != confirm
        ? 'confirm password not matching with password'
        : null;

    final digits = forgotMobileController.text.replaceAll(RegExp(r'\D'), '');
    canSendForgotOtp.value =
        digits.length == 10 &&
        forgotPasswordError.value == null &&
        forgotConfirmPasswordError.value == null &&
        password.isNotEmpty &&
        confirm.isNotEmpty;
  }

  Future<bool> requestForgotOtp() async {
    if (!canSendForgotOtp.value) return false;
    return sendOTP();
  }

  void updateForgotOtpValue(String value) {
    forgotOtpValue.value = value;
    canVerifyForgotOtp.value = value.length == 6;
  }

  void startForgotOtpTimer() {
    forgotOtpRemainingSeconds.value = 120;
    _forgotOtpTimer?.cancel();
    _forgotOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (forgotOtpRemainingSeconds.value <= 0) {
        timer.cancel();
        return;
      }
      forgotOtpRemainingSeconds.value--;
    });
  }

  Future<bool> sendOTP() async {
    isOtpSendSuccessfully.value = true;

    try {
      final mobileNumber = forgotMobileController.text.trim();
      final otp = _generateOtp();
      forgotGeneratedOtp.value = otp;

      final response = await loginService.sendOTP(
        number: mobileNumber,
        otp: otp,
      );
      return response.fold(
        (l) {
          AppSnack.error("Error", l);
          return false;
        },
        (r) {
          final email = (r['email'] ?? '').toString();
          forgotEmail.value = email;
          return true;
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
      return false;
    } finally {
      isOtpSendSuccessfully.value = false;
    }
  }

  Future<bool> resetPassword() async {
    isPasswordUpdatedSuccessfully.value = true;

    try {
      final mobileNumber = forgotMobileController.text.trim();
      final newPassword = forgotPasswordController.text.trim();
      final otp = forgotOtpValue.value.trim();

      final response = await loginService.resetPassword(
        number: mobileNumber,
        otp: otp,
        newPassword: newPassword,
      );
      return response.fold(
        (l) {
          AppSnack.error("Error", l);
          return false;
        },
        (r) {
          return true;
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
      return false;
    } finally {
      isPasswordUpdatedSuccessfully.value = false;
    }
  }

  Future<void> verifyForgotOtpAndReset() async {
    final entered = forgotOtpValue.value.trim();
    if (entered.length != 6) return;
    if (entered != forgotGeneratedOtp.value.trim()) {
      AppSnack.error("Error", "Invalid OTP. Please try again.");
      return;
    }
    final success = await resetPassword();
    if (success) {
      AppSnack.success("Success", "Password updated successfully.");
      Get.offAll(() => const LoginScreen());
    }
  }

  String _generateOtp() {
    final value = 100000 + (DateTime.now().microsecondsSinceEpoch % 900000);
    return value.toString().padLeft(6, '0');
  }

  @override
  void onClose() {
    _forgotOtpTimer?.cancel();
    super.onClose();
  }
}
