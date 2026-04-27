import 'dart:io';

import 'package:flutter/material.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/expense/controller/expense_controller.dart';
import 'package:tracivo/features/expense/model/expense_entry.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class ExpenseDetailSheet extends StatelessWidget {
  final ExpenseEntry entry;
  final ExpenseController controller;

  const ExpenseDetailSheet({
    super.key,
    required this.entry,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = controller.formatExpenseDate(entry.dateTime);
    final timeText = controller.formatExpenseTime(entry.dateTime);
    final amountText = controller.formatCurrency(entry.amount);
    final statusColors = _statusColors(entry.status);
    final transport = entry.transportMode?.trim() ?? '';
    final hasTransport = transport.isNotEmpty;
    final hasDistance = entry.startKm != null && entry.endKm != null;
    final distanceText = hasDistance
        ? '${(entry.endKm! - entry.startKm!).toStringAsFixed(0)} km'
        : '--';
    final remark = entry.remark?.trim() ?? '';
    final hasRemark = remark.isNotEmpty;
    final photos = entry.imagePaths;
    final photoCount = photos.isEmpty ? 1 : photos.length;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: context.h * 0.012),
            Container(
              width: context.w * 0.12,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.w * 0.06,
                  context.h * 0.02,
                  context.w * 0.06,
                  context.h * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildExpenseTypeIcon(context, entry.expenseType),
                        SizedBox(width: context.w * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                entry.expenseType,
                                fontSize: context.sp(16),
                                color: AppColors.text,
                                fontWeight: FontWeight.w700,
                              ),
                              SizedBox(height: context.h * 0.004),
                              AppText(
                                '$dateText at $timeText',
                                fontSize: context.sp(12),
                                color: AppColors.sub,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.h * 0.02),
                    _buildAmountCard(context, amountText),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'EXPENSE DETAILS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    _detailRow(context, 'Category', entry.expenseType),
                    _divider(context),
                    if (hasTransport) ...[
                      _detailRow(context, 'Transport', transport),
                      _divider(context),
                    ],
                    if (hasDistance) ...[
                      _detailRow(context, 'Distance', distanceText),
                      _divider(context),
                    ],
                    _detailRow(context, 'Date & Time', '$dateText, $timeText'),
                    _divider(context),
                    _detailRow(
                      context,
                      'Status',
                      entry.status,
                      valueWidget: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.w * 0.03,
                          vertical: context.h * 0.004,
                        ),
                        decoration: BoxDecoration(
                          color: statusColors.background,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: statusColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: statusColors.text,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: context.w * 0.015),
                            AppText(
                              entry.status,
                              fontSize: context.sp(12),
                              color: statusColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasRemark) ...[
                      _divider(context),
                      _detailRow(context, 'Remark', remark),
                    ],
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'ATTACHED PHOTOS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    Wrap(
                      spacing: context.w * 0.03,
                      runSpacing: context.h * 0.02,
                      children: List.generate(photoCount, (index) {
                        final path = photos.isNotEmpty ? photos[index] : null;
                        return _buildPhotoTile(
                          context,
                          label: 'Photo ${index + 1}',
                          path: path,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w * 0.06,
                context.h * 0.01,
                context.w * 0.06,
                context.h * 0.02,
              ),
              child: SizedBox(
                width: double.infinity,
                height: context.h * 0.065,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blueDark_2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: AppText(
                    'Close',
                    fontSize: context.sp(15),
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountCard(BuildContext context, String amountText) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.06,
        vertical: context.h * 0.02,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F2D52), Color(0xFF1E5AA0)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: AppText(
              'Total Amount',
              fontSize: context.sp(13),
              color: AppColors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
          AppText(
            amountText,
            fontSize: context.sp(22),
            color: AppColors.white,
            fontWeight: FontWeight.w800,
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    Widget? valueWidget,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppText(
            label,
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child:
                valueWidget ??
                AppText(
                  value,
                  fontSize: context.sp(13),
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                  textAlign: TextAlign.right,
                ),
          ),
        ),
      ],
    );
  }

  Widget _divider(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.h * 0.012),
      child: Divider(height: 1, color: AppColors.border),
    );
  }

  Widget _buildPhotoTile(
    BuildContext context, {
    required String label,
    String? path,
  }) {
    return Container(
      width: context.w * 0.22,
      height: context.w * 0.22,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: path == null
            ? _photoPlaceholder(context, label)
            : _photoImage(context, label, path),
      ),
    );
  }

  Widget _photoPlaceholder(BuildContext context, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.photo_camera_outlined, color: AppColors.hint),
        SizedBox(height: context.h * 0.006),
        AppText(
          label,
          fontSize: context.sp(10),
          color: AppColors.hint,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget _photoImage(BuildContext context, String label, String path) {
    final isNetwork = path.startsWith('http');
    return Stack(
      fit: StackFit.expand,
      children: [
        isNetwork
            ? Image.network(path, fit: BoxFit.cover)
            : Image.file(File(path), fit: BoxFit.cover),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: context.h * 0.004),
            color: AppColors.black.withValues(alpha: 0.4),
            child: AppText(
              label,
              fontSize: context.sp(10),
              color: AppColors.white,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpenseTypeIcon(BuildContext context, String type) {
    final normalized = type.toLowerCase();
    IconData icon = Icons.receipt_long_outlined;
    Color bg = AppColors.blueLight;
    if (normalized.contains('travel')) {
      icon = Icons.directions_car_rounded;
      bg = AppColors.blueLight;
    } else if (normalized.contains('food') || normalized.contains('meal')) {
      icon = Icons.restaurant_rounded;
      bg = AppColors.greenLight;
    } else if (normalized.contains('accommodation') ||
        normalized.contains('stay')) {
      icon = Icons.hotel_rounded;
      bg = const Color(0xFFEFE7FF);
    } else if (normalized.contains('medical')) {
      icon = Icons.medication_rounded;
      bg = const Color(0xFFFDE8E8);
    } else if (normalized.contains('stationary')) {
      icon = Icons.edit_rounded;
      bg = const Color(0xFFFFF1DA);
    } else if (normalized.contains('communication')) {
      icon = Icons.phone_iphone_rounded;
      bg = AppColors.blueLight;
    } else if (normalized.contains('entertainment')) {
      icon = Icons.celebration_rounded;
      bg = const Color(0xFFE8F7EA);
    } else if (normalized.contains('other')) {
      icon = Icons.assignment_rounded;
      bg = AppColors.blueLight;
    }

    return Container(
      height: context.h * 0.055,
      width: context.h * 0.055,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppColors.sub),
    );
  }

  _ExpenseStatusColors _statusColors(String status) {
    switch (status) {
      case 'Pending':
        return _ExpenseStatusColors(
          background: const Color(0xFFFFF3D6),
          border: const Color(0xFFF2C97C),
          text: AppColors.orange,
        );
      case 'Unpaid':
        return const _ExpenseStatusColors(
          background: Color(0xFFFFF3D6),
          border: Color(0xFFF2C97C),
          text: AppColors.orange,
        );
      case 'Paid':
        return _ExpenseStatusColors(
          background: AppColors.greenLight,
          border: AppColors.green,
          text: AppColors.green,
        );
      case 'Rejected':
        return const _ExpenseStatusColors(
          background: Color(0xFFFDE8E8),
          border: Color(0xFFE79797),
          text: AppColors.error,
        );
      default:
        return const _ExpenseStatusColors(
          background: AppColors.blueLight,
          border: AppColors.border,
          text: AppColors.sub,
        );
    }
  }
}

class _ExpenseStatusColors {
  final Color background;
  final Color border;
  final Color text;

  const _ExpenseStatusColors({
    required this.background,
    required this.border,
    required this.text,
  });
}
