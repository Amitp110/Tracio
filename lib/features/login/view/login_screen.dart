import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/login/controller/login_controller.dart';
import 'package:tracivo/features/login/view/forgot_password.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:tracivo/widgets/exit_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late LoginController loginController;

  @override
  void initState() {
    loginController = Get.put(LoginController(), permanent: true);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          ExitDialog.showExitDialog(context, isOnboarding: false).then((exit) {
            if (exit) {
              SystemNavigator.pop();
            }
          });
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
              return SingleChildScrollView(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w * 0.06,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.h * 0.05),

                          Center(
                            child: Column(
                              children: [
                                Image.asset(
                                  AssetPath.icon,
                                  height: context.h * 0.1,
                                ),
                                SizedBox(height: context.h * 0.01),
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontSize: context.sp(24),
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.text,
                                    ),
                                    children: [
                                      const TextSpan(text: "Traci"),
                                      TextSpan(
                                        text: "vo",
                                        style: const TextStyle(
                                          color: AppColors.blue,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(height: context.h * 0.002),
                                AppText(
                                  "Field Sales Management Platform",
                                  fontSize: context.sp(14),
                                  color: AppColors.sub,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: context.h * 0.03),

                          AppText(
                            "Welcome back 👋",
                            fontSize: context.sp(22),
                            color: AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                          AppText(
                            "Sign in to your account",
                            fontSize: context.sp(14),
                            color: AppColors.sub,
                            fontWeight: FontWeight.w500,
                          ),

                          SizedBox(height: context.h * 0.02),

                          /// TextField for Username & Password and Login Button
                          _buildTextFieldCard(context),
                          SizedBox(height: context.h * 0.015),
                          _buildOrDivider(context),
                          SizedBox(height: context.h * 0.015),
                          _buildGoogleButton(context),
                          const Spacer(),

                          Center(child: _buildDevelopedBy(context)),
                          SizedBox(height: context.h * 0.03),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextFieldCard(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            AppStrings.mobileNumber,
            fontSize: context.sp(13),
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: context.h * 0.007),
          _buildMobileField(context),
          _buildErrorMessage(),
          AppText(
            AppStrings.password,
            fontSize: context.sp(13),
            color: AppColors.text,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: context.h * 0.007),
          _buildPasswordField(context),
          _buildPasswordErrorMessage(),
          _buildRememberRow(context),
          SizedBox(height: context.h * 0.013),
          _buildLoginButton(),
        ],
      ),
    );
  }

  Widget _buildMobileField(BuildContext context) {
    return TextFormField(
      controller: loginController.mobileNumberController,
      maxLength: 10,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => loginController.isValid(),
      style: TextStyle(color: AppColors.blue),
      decoration: InputDecoration(
        counterText: "",
        hintText: AppStrings.mobileNumberHint,
        hintStyle: TextStyle(color: AppColors.hint, fontSize: context.sp(14)),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.blue, width: 1.2),
        ),
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    return TextFormField(
      controller: loginController.passwordController,
      obscureText: !loginController.isPasswordVisible.value,
      textInputAction: TextInputAction.done,
      onChanged: (_) => loginController.isValid(),
      style: TextStyle(color: AppColors.blue),
      decoration: InputDecoration(
        hintText: AppStrings.passwordHint,
        hintStyle: TextStyle(color: AppColors.hint, fontSize: context.sp(14)),
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.blue, width: 1.2),
        ),
        suffixIcon: IconButton(
          onPressed: loginController.togglePasswordVisibility,
          icon: Icon(
            loginController.isPasswordVisible.value
                ? Icons.visibility_rounded
                : Icons.visibility_off_rounded,
            size: 20,
            color: AppColors.sub,
          ),
        ),
      ),
    );
  }

  Widget _buildLoginButton() {
    final isValid =
        loginController.mobileState.value == ValidationState.valid &&
        loginController.passwordState.value == ValidationState.valid;

    return SizedBox(
      width: double.infinity,
      height: context.h * 0.065,
      child: ElevatedButton(
        onPressed: isValid && !loginController.isLoading.value
            ? loginController.login
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.blue,
          disabledBackgroundColor: AppColors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          elevation: 0,
        ),
        child: loginController.isLoading.value
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.white),
              )
            : Text(
                AppStrings.titleLogin,
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    final state = loginController.mobileState.value;

    if (state != ValidationState.invalid) {
      return SizedBox(height: context.h * 0.02);
    }

    return Padding(
      padding: EdgeInsets.only(top: context.h * 0.01, bottom: context.h * 0.01),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          AppStrings.mobileNumberErrorMessage,
          style: TextStyle(color: AppColors.error, fontSize: context.sp(12)),
        ),
      ),
    );
  }

  Widget _buildPasswordErrorMessage() {
    final state = loginController.passwordState.value;

    if (state != ValidationState.invalid) {
      return SizedBox(height: context.h * 0.02);
    }

    return Padding(
      padding: EdgeInsets.only(top: context.h * 0.01, bottom: context.h * 0.01),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          AppStrings.passwordErrorMessage,
          style: TextStyle(color: AppColors.error, fontSize: context.sp(12)),
        ),
      ),
    );
  }

  Widget _buildRememberRow(BuildContext context) {
    return Obx(
      () => Row(
        children: [
          SizedBox(
            height: context.h * 0.024,
            width: context.h * 0.024,
            child: Checkbox(
              value: loginController.rememberMe.value,
              onChanged: (value) {
                loginController.rememberMe.value = value ?? false;
              },
              activeColor: AppColors.blue,
              checkColor: AppColors.white,
              side: const BorderSide(color: AppColors.blue),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          SizedBox(width: context.w * 0.02),
          AppText(
            "Remember me",
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w500,
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Get.to(() => const ForgotPassword());
            },
            child: AppText(
              "Forgot Password?",
              fontSize: context.sp(13),
              color: AppColors.blue,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrDivider(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.w * 0.03),
          child: AppText(
            "or",
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }

  Widget _buildGoogleButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: context.h * 0.06,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.blue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/google_logo.png", height: context.h * 0.028),
            SizedBox(width: context.w * 0.02),
            AppText(
              "Continue with Google Workspace",
              fontSize: context.sp(13),
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDevelopedBy(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: context.sp(12),
          color: AppColors.sub,
          fontWeight: FontWeight.w500,
        ),
        children: [
          TextSpan(text: "Designed & Developed By "),
          TextSpan(
            text: "ShivAp Solutions",
            style: TextStyle(
              color: AppColors.blue,
              fontSize: context.sp(13),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
