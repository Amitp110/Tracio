import 'package:flutter/material.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/home/models/attendance_entry.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class AttendanceTable extends StatelessWidget {
  final List<AttendanceEntry> rows;

  const AttendanceTable({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _TableHeaderCell(
                    "Day & Date",
                    textAlign: TextAlign.left,
                  ),
                ),
                Expanded(flex: 2, child: _TableHeaderCell("In Time")),
                Expanded(flex: 2, child: _TableHeaderCell("Out Time")),
                Expanded(flex: 2, child: _TableHeaderCell("Status")),
              ],
            ),
          ),
          if (rows.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: context.h * 0.02,
                horizontal: context.w * 0.03,
              ),
              child: AppText(
                AppStrings.noAttendanceData,
                fontSize: context.sp(12),
                color: AppColors.sub,
                fontWeight: FontWeight.w500,
                textAlign: TextAlign.center,
              ),
            ),
          ...rows.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == rows.length - 1;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(color: AppColors.border, width: 0.8),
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
                          color: AppColors.black,
                          fontWeight: FontWeight.w600,
                        ),
                        SizedBox(height: context.h * 0.003),
                        _TableValueCell(
                          value: _formatShortDate(item.date),
                          color: AppColors.sub,
                          textAlign: TextAlign.left,
                        ),
                      ],
                    ),
                  ),
                  Expanded(flex: 2, child: _TableValueCell(value: item.inTime)),
                  Expanded(
                    flex: 2,
                    child: _TableValueCell(value: item.outTime),
                  ),
                  Expanded(
                    flex: 2,
                    child: _TableStatusCell(status: item.status),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatShortDate(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == "--") return trimmed;
    final parts = trimmed.split(' ');
    if (parts.length <= 2) return trimmed;
    return '${parts[0]} ${parts[1]}';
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

class _TableValueCell extends StatelessWidget {
  final String value;
  final TextAlign textAlign;
  final Color? color;

  const _TableValueCell({
    required this.value,
    this.textAlign = TextAlign.center,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppText(
      value,
      fontSize: context.sp(12),
      color: color ?? AppColors.text,
      fontWeight: FontWeight.w500,
      textAlign: textAlign,
    );
  }
}

class _TableStatusCell extends StatelessWidget {
  final String status;

  const _TableStatusCell({required this.status});

  @override
  Widget build(BuildContext context) {
    Color textColor = AppColors.blue;
    Color bgColor = AppColors.blue.withValues(alpha: 0.12);

    if (status == "Present") {
      textColor = AppColors.green;
      bgColor = AppColors.green.withValues(alpha: 0.14);
    } else if (status == "Absent") {
      textColor = AppColors.error;
      bgColor = AppColors.error.withValues(alpha: 0.14);
    } else if (status == "Half Day") {
      textColor = AppColors.orange;
      bgColor = AppColors.orange.withValues(alpha: 0.14);
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.02,
        vertical: context.h * 0.004,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: AppText(
        status,
        fontSize: context.sp(11),
        color: textColor,
        fontWeight: FontWeight.w600,
        textAlign: TextAlign.center,
      ),
    );
  }
}
