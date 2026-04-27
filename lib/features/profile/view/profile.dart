import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/profile/controller/profile_controller.dart';
import 'package:tracivo/features/order/view/todays_order.dart';
import 'package:tracivo/features/visit/view/todays_visit.dart';
import 'package:tracivo/features/expense/view/todays_expense.dart';
import 'package:tracivo/features/collection/view/todays_collection.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileController get profileController {
    if (Get.isRegistered<ProfileController>()) {
      return Get.find<ProfileController>();
    }
    return Get.put(ProfileController(), permanent: true);
  }

  @override
  void initState() {
    super.initState();

    final userId = UserDataManager.userId ?? '';
    log("userId ---> $userId");

    profileController.fetchProfileData();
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
          'My Profile',
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (profileController.isLoadingProfile.value) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.blue),
            );
          }
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(context),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.w * 0.025,
                    context.h * 0.02,
                    context.w * 0.025,
                    context.h * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('PERSONAL DETAILS'),
                      SizedBox(height: context.h * 0.012),
                      _buildProfileDetails(context),
                      SizedBox(height: context.h * 0.025),
                      _buildSectionTitle("THIS MONTH'S ACTIVITY"),
                      SizedBox(height: context.h * 0.012),
                      _buildActivityGrid(context),
                      SizedBox(height: context.h * 0.025),
                      _buildSectionTitle('ACCOUNT'),
                      SizedBox(height: context.h * 0.012),
                      _buildAccountCard(context),
                      SizedBox(height: context.h * 0.015),
                      _buildLogoutCard(context),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.w * 0.06,
        context.h * 0.02,
        context.w * 0.06,
        context.h * 0.03,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blueDark_2, AppColors.blue1A4A8A],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: InkWell(
              onTap: () => _openPhotoSheet(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: context.h * 0.05,
                width: context.h * 0.05,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.white,
                  size: context.sp(20),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => _openPhotoSheet(context),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        height: context.h * 0.12,
                        width: context.h * 0.12,
                        decoration: BoxDecoration(
                          color: AppColors.blueLight,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: AppColors.blue, width: 5),
                          image: DecorationImage(
                            image: profileController.resolveProfileImage(),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Transform.translate(
                          offset: Offset(context.w * 0.01, context.h * 0.006),
                          child: Container(
                            height: context.h * 0.045,
                            width: context.h * 0.045,
                            decoration: BoxDecoration(
                              color: AppColors.blue_1,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.blueDark,
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: AppColors.white,
                              size: context.sp(18),
                            ),
                          ),
                        ),
                      ),
                      if (profileController.isUpdatingPhoto.value)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: const Center(
                              child: SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: context.h * 0.02),
                AppText(
                  _displayValue(
                    profileController.name.value,
                    fallback: 'Sales Person',
                  ),
                  fontSize: context.sp(20),
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: context.h * 0.008),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w * 0.06,
                    vertical: context.h * 0.008,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: AppText(
                    'Field Sales Executive',
                    fontSize: context.sp(13),
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPhotoSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: EdgeInsets.fromLTRB(
              context.w * 0.06,
              context.h * 0.015,
              context.w * 0.06,
              context.h * 0.03,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: 4,
                    width: context.w * 0.12,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                SizedBox(height: context.h * 0.02),
                AppText(
                  'Update Profile Photo',
                  fontSize: context.sp(16),
                  color: AppColors.black,
                  fontWeight: FontWeight.w800,
                ),
                SizedBox(height: context.h * 0.006),
                AppText(
                  'Choose a photo from your gallery or take a new one',
                  fontSize: context.sp(12.5),
                  color: AppColors.sub,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: context.h * 0.02),
                _buildPhotoOptionTile(
                  context: context,
                  icon: Icons.photo_library_outlined,
                  title: 'Choose from Gallery',
                  subtitle: 'Pick any photo from your device',
                  iconBg: AppColors.blueLight,
                  iconColor: AppColors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    profileController.selectPhotoFromGallery();
                  },
                ),
                SizedBox(height: context.h * 0.015),
                _buildPhotoOptionTile(
                  context: context,
                  icon: Icons.photo_camera_outlined,
                  title: 'Take a Photo',
                  subtitle: 'Open camera and click a new photo',
                  iconBg: AppColors.greenLight,
                  iconColor: AppColors.green,
                  onTap: () {
                    Navigator.pop(context);
                    profileController.selectPhotoFromCamera();
                  },
                ),
                SizedBox(height: context.h * 0.015),
                SizedBox(
                  width: double.infinity,
                  height: context.h * 0.06,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: AppText(
                      'Cancel',
                      fontSize: context.sp(15),
                      color: AppColors.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhotoOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.016,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.055,
              width: context.h * 0.055,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: context.sp(22)),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    fontSize: context.sp(14),
                    color: AppColors.black,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.004),
                  AppText(
                    subtitle,
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetails(BuildContext context) {
    final items = <_ProfileDetail>[
      _ProfileDetail(
        label: 'Full Name',
        value: _displayValue(profileController.name.value),
        icon: Icons.person_outline_rounded,
        iconBg: AppColors.blueLight,
        iconColor: AppColors.blue,
      ),
      _ProfileDetail(
        label: 'Mobile Number',
        value: _displayValue(profileController.mobileNumber.value),
        icon: Icons.phone_iphone_rounded,
        iconBg: AppColors.blueLight,
        iconColor: AppColors.blue,
      ),
      _ProfileDetail(
        label: 'Email Address',
        value: _displayValue(profileController.email.value),
        icon: Icons.email_outlined,
        iconBg: AppColors.blueLight,
        iconColor: AppColors.blue,
      ),

      _ProfileDetail(
        label: 'Reporting Manager',
        value: _displayValue(profileController.reportingManager.value),
        icon: Icons.email_outlined,
        iconBg: AppColors.blueLight,
        iconColor: AppColors.blue,
      ),

      _ProfileDetail(
        label: 'Territory',
        value: _displayValue(profileController.reportingManager.value),
        icon: Icons.location_on_outlined,
        iconBg: AppColors.blueLight,
        iconColor: AppColors.blue,
      ),
      _ProfileDetail(
        label: 'Date of Birth',
        value: _displayValue(profileController.regDate.value),
        icon: Icons.calendar_month_outlined,
        iconBg: AppColors.greenLight,
        iconColor: AppColors.green,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: items
            .asMap()
            .entries
            .map(
              (entry) => Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w * 0.04,
                      vertical: context.h * 0.014,
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: context.h * 0.05,
                          width: context.h * 0.05,
                          decoration: BoxDecoration(
                            color: entry.value.iconBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            entry.value.icon,
                            color: entry.value.iconColor,
                            size: context.sp(20),
                          ),
                        ),
                        SizedBox(width: context.w * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                entry.value.label,
                                fontSize: context.sp(12),
                                color: AppColors.sub,
                                fontWeight: FontWeight.w600,
                              ),
                              SizedBox(height: context.h * 0.004),
                              AppText(
                                entry.value.value,
                                fontSize: context.sp(14),
                                color: AppColors.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.key != items.length - 1) ...[
                    const Divider(height: 1, color: AppColors.border),
                  ],
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildActivityGrid(BuildContext context) {
    final summaryLabel = profileController.summaryMonthLabel;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActivityCard(
                context,
                icon: Icons.location_on_outlined,
                iconBg: const Color(0xFFEDE7FF),
                iconColor: const Color(0xFF6E45FF),
                value: profileController.totalVisits.value.toString(),
                label: 'Month Visits',
                subtitle: summaryLabel,
                onTap: () =>
                    Get.to(() => const TodaysVisitScreen(isMonthly: true)),
              ),
            ),
            SizedBox(width: context.w * 0.04),
            Expanded(
              child: _buildActivityCard(
                context,
                icon: Icons.inventory_2_outlined,
                iconBg: AppColors.blueLight,
                iconColor: AppColors.blue,
                value: profileController.totalOrders.value.toString(),
                label: 'Month Orders',
                subtitle: summaryLabel,
                onTap: () =>
                    Get.to(() => const TodaysOrderScreen(isMonthly: true)),
              ),
            ),
          ],
        ),
        SizedBox(height: context.h * 0.02),
        Row(
          children: [
            Expanded(
              child: _buildActivityCard(
                context,
                icon: Icons.credit_card_outlined,
                iconBg: AppColors.greenLight,
                iconColor: AppColors.green,
                value: profileController.totalCollectionAmount.value.toString(),
                label: 'Month Collections',
                subtitle:
                    '${profileController.formatCurrency(profileController.totalCollectionAmount.value)} collected',
                onTap: () =>
                    Get.to(() => const TodaysCollectionScreen(isMonthly: true)),
              ),
            ),
            SizedBox(width: context.w * 0.04),
            Expanded(
              child: _buildActivityCard(
                context,
                icon: Icons.receipt_long_outlined,
                iconBg: const Color(0xFFFFF1DA),
                iconColor: AppColors.orange,
                value: profileController.totalExpenseAmount.value.toString(),
                label: 'Month Expenses',
                subtitle:
                    '${profileController.formatCurrency(profileController.totalExpenseAmount.value)} spent',
                onTap: () =>
                    Get.to(() => const TodaysExpenseScreen(isMonthly: true)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActivityCard(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.02,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: context.h * 0.05,
                  width: context.h * 0.05,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: context.sp(20)),
                ),
                const Spacer(),
                Row(
                  children: [
                    AppText(
                      'View',
                      fontSize: context.sp(12.5),
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(width: context.w * 0.01),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 12,
                      color: AppColors.blue,
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: context.h * 0.02),
            AppText(
              value,
              fontSize: context.sp(22),
              color: iconColor,
              fontWeight: FontWeight.w800,
            ),
            SizedBox(height: context.h * 0.006),
            AppText(
              label,
              fontSize: context.sp(13),
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
            SizedBox(height: context.h * 0.004),
            AppText(
              subtitle,
              fontSize: context.sp(12),
              color: AppColors.sub,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildAccountTile(
            context,
            icon: Icons.lock_outline_rounded,
            iconBg: AppColors.blueLight,
            iconColor: AppColors.blue,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: profileController.changePassword,
          ),
          const Divider(height: 1, color: AppColors.border),
          _buildAccountTile(
            context,
            icon: Icons.info_outline_rounded,
            iconBg: const Color(0xFFEDE7FF),
            iconColor: const Color(0xFF6E45FF),
            title: 'App Version',
            subtitle: 'v1.0.0 · Build 2026.03',
            onTap: () {},
            showArrow: false,
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return InkWell(
      onTap: profileController.logout,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.018,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.05,
              width: context.h * 0.05,
              decoration: BoxDecoration(
                color: AppColors.redLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.logout_rounded,
                color: AppColors.red,
                size: context.sp(20),
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    'Logout',
                    fontSize: context.sp(14),
                    color: AppColors.red,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.004),
                  AppText(
                    'Sign out of your account',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.red,
              size: context.sp(16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTile(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.016,
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.05,
              width: context.h * 0.05,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: context.sp(20)),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    fontSize: context.sp(14),
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.004),
                  AppText(
                    subtitle,
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.sub,
                size: context.sp(16),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return AppText(
      title,
      fontSize: context.sp(13),
      color: AppColors.blue,
      fontWeight: FontWeight.bold,
      letterSpacing: 1,
    );
  }
}

class _ProfileDetail {
  final String label;
  final String value;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _ProfileDetail({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });
}

String _displayValue(String? value, {String fallback = '-'}) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? fallback : trimmed;
}
