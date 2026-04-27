import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/login/controller/login_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key, this.mobile, this.email});

  final String? mobile;
  final String? email;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  LoginController get controller {
    if (Get.isRegistered<LoginController>()) {
      return Get.find<LoginController>();
    }
    return Get.put(LoginController(), permanent: true);
  }

  @override
  void initState() {
    super.initState();
    for (final c in _otpControllers) {
      c.addListener(_refreshOtpState);
    }
    for (final f in _otpFocusNodes) {
      f.addListener(_refreshOtpState);
    }
    controller.startForgotOtpTimer();
  }

  void _refreshOtpState() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.removeListener(_refreshOtpState);
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.removeListener(_refreshOtpState);
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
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
          'Verify OTP',
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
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
                      'Enter OTP',
                      fontSize: context.sp(22),
                      color: AppColors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    SizedBox(height: context.h * 0.01),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: context.sp(13),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(
                            text: 'OTP sent to your registered email\n',
                          ),
                          TextSpan(
                            text: _emailText(),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                              fontSize: context.sp(13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: context.h * 0.02),
                    _buildInfoBox(context),
                    SizedBox(height: context.h * 0.03),

                    _buildOtpRow(context),
                    SizedBox(height: context.h * 0.03),

                    _buildVerifyButton(context),
                    SizedBox(height: context.h * 0.01),

                    Center(
                      child: Obx(
                        () => AppText(
                          "Time Remaining ${controller.forgotOtpRemainingSeconds.value} sec",
                          fontSize: context.sp(12.5),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
        color: AppColors.greenLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.phone_in_talk_outlined,
        color: AppColors.green,
        size: context.sp(32),
      ),
    );
  }

  Widget _buildInfoBox(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.w * 0.04),
      decoration: BoxDecoration(
        color: AppColors.blueE8F2FB,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.blue_1),
          SizedBox(width: context.w * 0.03),
          Expanded(
            child: AppText(
              'Enter the 6-digit OTP sent to your registered mobile. '
              'Valid for 2 minutes. Do not share with anyone.',
              fontSize: context.sp(12.5),
              color: AppColors.blue_1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (index) => _buildOtpBox(context, index)),
    );
  }

  Widget _buildOtpBox(BuildContext context, int index) {
    return SizedBox(
      width: context.w * 0.13,
      height: context.w * 0.19,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _otpFocusNodes[index],
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 1,
        expands: true,
        minLines: null,
        maxLines: null,
        style: TextStyle(
          fontSize: context.sp(25),
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor:
              _otpFocusNodes[index].hasFocus ||
                  _otpControllers[index].text.isNotEmpty
              ? AppColors.blueLight
              : AppColors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.border, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AppColors.blue, width: 2),
          ),
        ),
        onChanged: (value) {
          final otp = _otpControllers.map((c) => c.text).join();
          controller.updateForgotOtpValue(otp);
          if (value.isNotEmpty && index < _otpFocusNodes.length - 1) {
            _otpFocusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _otpFocusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }

  Widget _buildVerifyButton(BuildContext context) {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: context.h * 0.065,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: controller.canVerifyForgotOtp.value
                ? AppColors.blue
                : const Color(0xFFCED6E0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          onPressed:
              controller.canVerifyForgotOtp.value &&
                  !controller.isPasswordUpdatedSuccessfully.value
              ? controller.verifyForgotOtpAndReset
              : null,
          child: controller.isPasswordUpdatedSuccessfully.value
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
                      'Verify OTP',
                      fontSize: context.sp(15),
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(width: context.w * 0.02),
                    Icon(
                      Icons.check_rounded,
                      color: AppColors.white,
                      size: context.sp(18),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String _emailText() {
    final email = widget.email?.trim();
    if (email != null && email.isNotEmpty) return email;
    if (controller.forgotEmail.value.trim().isNotEmpty) {
      return controller.forgotEmail.value.trim();
    }
    return '---';
  }
}
