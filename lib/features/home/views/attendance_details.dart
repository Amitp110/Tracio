import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/home/controller/attendance_details_controller.dart';
import 'package:tracivo/features/home/models/attendance_entry.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class AttendanceDetailsScreen extends StatefulWidget {
  const AttendanceDetailsScreen({super.key});

  @override
  State<AttendanceDetailsScreen> createState() =>
      _AttendanceDetailsScreenState();
}

class _AttendanceDetailsScreenState extends State<AttendanceDetailsScreen> {
  AttendanceDetailsController get controller {
    if (Get.isRegistered<AttendanceDetailsController>()) {
      return Get.find<AttendanceDetailsController>();
    }
    return Get.put(AttendanceDetailsController());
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
          AppStrings.attendanceDetails,
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Obx(
          () => controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    context.w * 0.025,
                    context.h * 0.02,
                    context.w * 0.025,
                    context.h * 0.02,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMonthFilter(context),
                      SizedBox(height: context.h * 0.02),
                      _sectionTitle(context, 'MONTHLY OVERVIEW'),
                      SizedBox(height: context.h * 0.012),
                      _buildMonthlyOverviewCard(context),
                      SizedBox(height: context.h * 0.02),
                      _sectionTitle(context, 'ATTENDANCE RECORDS'),
                      SizedBox(height: context.h * 0.012),
                      _buildAttendanceTable(context),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return AppText(
      title,
      fontSize: context.sp(12),
      color: AppColors.hint,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );
  }

  Widget _buildMonthFilter(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.035,
        vertical: context.h * 0.012,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _monthNavButton(
            context,
            icon: Icons.chevron_left_rounded,
            isEnabled: controller.canGoToPreviousMonth,
            onTap: controller.goToPreviousMonth,
          ),
          Expanded(
            child: Center(
              child: AppText(
                controller.selectedMonth.value,
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _monthNavButton(
            context,
            icon: Icons.chevron_right_rounded,
            isEnabled: controller.canGoToNextMonth,
            onTap: controller.goToNextMonth,
          ),
        ],
      ),
    );
  }

  Widget _monthNavButton(
    BuildContext context, {
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isEnabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: context.h * 0.045,
        width: context.h * 0.045,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          color: isEnabled ? AppColors.blue : AppColors.hint,
          size: context.sp(22),
        ),
      ),
    );
  }

  Widget _buildMonthlyOverviewCard(BuildContext context) {
    final halfDays = controller.currentRows
        .where((e) => e.status.toLowerCase() == 'half day')
        .length;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.w * 0.02,
              vertical: context.h * 0.012,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _overviewItem(
                    context,
                    icon: Icons.calendar_month_outlined,
                    iconBg: AppColors.blueLight,
                    iconColor: AppColors.blue,
                    value: controller.totalWorkingDays.toString(),
                    label: 'Working Days',
                    valueColor: AppColors.blue,
                  ),
                ),
                _verticalDivider(context),
                Expanded(
                  child: _overviewItem(
                    context,
                    icon: Icons.check_circle_outline_rounded,
                    iconBg: AppColors.greenLight,
                    iconColor: AppColors.green,
                    value: controller.daysPresent.toString(),
                    label: 'Days Present',
                    valueColor: AppColors.green,
                  ),
                ),
                _verticalDivider(context),
                Expanded(
                  child: _overviewItem(
                    context,
                    icon: Icons.cancel_outlined,
                    iconBg: const Color(0xFFFDE8E8),
                    iconColor: AppColors.error,
                    value: controller.daysAbsent.toString(),
                    label: 'Days Absent',
                    valueColor: AppColors.error,
                  ),
                ),
                _verticalDivider(context),
                Expanded(
                  child: _overviewItem(
                    context,
                    icon: Icons.error_outline_rounded,
                    iconBg: const Color(0xFFFFF3D6),
                    iconColor: AppColors.orange,
                    value: halfDays.toString(),
                    label: 'Half Days',
                    valueColor: AppColors.orange,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.w * 0.04,
              vertical: context.h * 0.02,
            ),
            decoration: BoxDecoration(
              // color: AppColors.navy,
              gradient: const LinearGradient(
                colors: [AppColors.blueDark_2, AppColors.blue_1],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Total Working Hours',
                        fontSize: context.sp(12),
                        color: AppColors.white.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w600,
                      ),
                      SizedBox(height: context.h * 0.006),
                      AppText(
                        controller.totalWorkingHours,
                        fontSize: context.sp(20),
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ],
                  ),
                ),
                Container(
                  height: context.h * 0.05,
                  width: context.h * 0.05,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.access_time_rounded,
                    color: AppColors.white,
                    size: context.sp(20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider(BuildContext context) {
    return Container(
      width: 1,
      height: context.h * 0.07,
      color: AppColors.border,
    );
  }

  Widget _overviewItem(
    BuildContext context, {
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Container(
          height: context.h * 0.045,
          width: context.h * 0.045,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor, size: context.sp(20)),
        ),
        SizedBox(height: context.h * 0.008),
        AppText(
          value,
          fontSize: context.sp(16),
          color: valueColor,
          fontWeight: FontWeight.w700,
        ),
        SizedBox(height: context.h * 0.004),
        AppText(
          label,
          fontSize: context.sp(11),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAttendanceTable(BuildContext context) {
    final rows = controller.currentRows;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.w * 0.04,
              vertical: context.h * 0.012,
            ),
            decoration: BoxDecoration(
              color: AppColors.blueDark_2,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _TableHeaderCell(
                    'Day & Date',
                    textAlign: TextAlign.left,
                  ),
                ),
                Expanded(flex: 2, child: _TableHeaderCell('In Time')),
                Expanded(flex: 2, child: _TableHeaderCell('Out Time')),
                Expanded(flex: 2, child: _TableHeaderCell('Status')),
              ],
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: context.h * 0.03,
                horizontal: context.w * 0.08,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: context.sp(40),
                    color: AppColors.hint,
                  ),
                  SizedBox(height: context.h * 0.012),
                  AppText(
                    'No attendance records\nfor this month',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w600,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...rows.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == rows.length - 1;
              final isActive = _displayStatus(item.status) == 'Active';

              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w * 0.04,
                  vertical: context.h * 0.014,
                ),
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFFFFF5ED) : AppColors.white,
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color: AppColors.border,
                            width: 0.8,
                          ),
                        ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            item.day,
                            fontSize: context.sp(12),
                            color: isActive ? AppColors.orange : AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                          SizedBox(height: context.h * 0.004),
                          AppText(
                            item.date,
                            fontSize: context.sp(11),
                            color: AppColors.sub,
                            fontWeight: FontWeight.w400,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: AppText(
                        item.inTime,
                        fontSize: context.sp(12),
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: AppText(
                        item.outTime,
                        fontSize: context.sp(12),
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(flex: 2, child: _statusChip(context, item)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, AttendanceEntry entry) {
    final status = _displayStatus(entry.status);
    Color textColor = AppColors.blue;
    Color bgColor = AppColors.blueLight;
    Color dotColor = AppColors.blue;

    if (status == 'Present') {
      textColor = AppColors.green;
      bgColor = AppColors.greenLight;
      dotColor = AppColors.green;
    } else if (status == 'Absent') {
      textColor = AppColors.red;
      bgColor = const Color(0xFFFDE8E8);
      dotColor = AppColors.red;
    } else if (status == 'Half Day') {
      textColor = AppColors.orange;
      bgColor = const Color(0xFFFFF3D6);
      dotColor = AppColors.orange;
    } else if (status == 'Active') {
      textColor = AppColors.blue;
      bgColor = AppColors.blueLight;
      dotColor = AppColors.green;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.02,
        vertical: context.h * 0.004,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (status == 'Active')
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          if (status == 'Active') SizedBox(width: context.w * 0.012),
          Flexible(
            child: AppText(
              status,
              fontSize: context.sp(11),
              color: textColor,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  String _displayStatus(String status) {
    if (status.toLowerCase() == 'in') return 'Active';
    return status;
  }
}

class _TableHeaderCell extends StatelessWidget {
  final String value;
  final TextAlign textAlign;

  const _TableHeaderCell(this.value, {this.textAlign = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    return AppText(
      value,
      fontSize: context.sp(12),
      color: AppColors.white,
      fontWeight: FontWeight.w700,
      textAlign: textAlign,
    );
  }
}
