import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/collection/controller/collection_controller.dart';
import 'package:tracivo/features/collection/model/todays_collection_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class TodaysCollectionScreen extends StatefulWidget {
  final bool isMonthly;

  const TodaysCollectionScreen({super.key, this.isMonthly = false});

  @override
  State<TodaysCollectionScreen> createState() => _TodaysCollectionScreenState();
}

class _TodaysCollectionScreenState extends State<TodaysCollectionScreen> {
  CollectionController get controller {
    if (Get.isRegistered<CollectionController>()) {
      return Get.find<CollectionController>();
    }
    return Get.put(CollectionController(), permanent: true);
  }

  @override
  void initState() {
    super.initState();
    if (widget.isMonthly) {
      controller.loadMonthlyCollections();
    } else {
      controller.loadCollections(date: DateTime.now());
    }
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
          'Collections',
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Obx(
          () => Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w * 0.025,
                  context.h * 0.02,
                  context.w * 0.025,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isMonthly) ...[
                      _buildMonthFilter(context),
                      SizedBox(height: context.h * 0.02),
                    ],
                    _buildSummaryCards(context),
                    SizedBox(height: context.h * 0.02),
                    Expanded(
                      child: !controller.isTodaysCollectionsLoading.value &&
                              controller.todaysCollections.isEmpty
                          ? SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              child: _buildEmptyState(context),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              itemCount: controller.todaysCollections.length,
                              itemBuilder: (context, index) {
                                final entry = controller.todaysCollections[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: context.h * 0.016,
                                  ),
                                  child: _buildCollectionCard(
                                    context: context,
                                    entry: entry,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              if (controller.isTodaysCollectionsLoading.value)
                const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthFilter(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.035,
        vertical: context.h * 0.008,
      ),
      decoration: BoxDecoration(
        color: AppColors.colorF0F4F8,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _monthNavButton(
            context,
            icon: Icons.chevron_left_rounded,
            onTap: controller.goToPreviousMonth,
            enabled: true,
          ),
          Expanded(
            child: Center(
              child: Obx(
                () => AppText(
                  _formatMonthLabel(controller.selectedMonth.value),
                  fontSize: context.sp(15),
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Obx(
            () => _monthNavButton(
              context,
              icon: Icons.chevron_right_rounded,
              onTap: controller.goToNextMonth,
              enabled: controller.canGoNextMonth,
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthNavButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.all(context.w * 0.01),
        child: Icon(
          icon,
          color: enabled ? AppColors.blue : AppColors.border,
          size: context.sp(25),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    final total = controller.todaysCollections.fold<double>(
      0,
      (sum, item) => sum + (double.tryParse(item.amount ?? '') ?? 0),
    );
    final totalLabel = controller.formatAmount(total).replaceFirst('Rs-', '₹');

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            context,
            label: 'Total Collected',
            value: totalLabel,
            valueColor: AppColors.blue,
          ),
        ),
        SizedBox(width: context.w * 0.026),
        Expanded(
          child: _summaryCard(
            context,
            label: 'Collections',
            value: controller.todaysCollections.length.toString(),
            valueColor: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
    BuildContext context, {
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.012,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            fontSize: context.sp(12),
            color: AppColors.hint,
            fontWeight: FontWeight.w600,
          ),
          SizedBox(height: context.h * 0.008),
          AppText(
            value,
            fontSize: context.sp(18),
            color: valueColor,
            fontWeight: FontWeight.w800,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.06,
        vertical: context.h * 0.03,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: context.sp(42),
            color: AppColors.hint,
          ),
          SizedBox(height: context.h * 0.012),
          AppText(
            'No collections found for this month',
            fontSize: context.sp(12),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionCard({
    required BuildContext context,
    required TodaysCollectionItem entry,
  }) {
    final amountLabel = controller
        .formatAmountText(entry.amount)
        .replaceFirst('Rs-', '₹');
    final timeLabel = controller
        .formatCollectionDateTime(entry.datetime)
        .replaceAll(',', ' ·');
    final paymentStyle = _paymentModeStyle(entry.paymode);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.w * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLedgerIcon(context),
              SizedBox(width: context.w * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      entry.businessName ?? '--',
                      fontSize: context.sp(14),
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(height: context.h * 0.001),
                    AppText(
                      timeLabel,
                      fontSize: context.sp(12),
                      color: AppColors.sub,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
              AppText(
                amountLabel,
                fontSize: context.sp(17),
                color: AppColors.blueDark_2,
                fontWeight: FontWeight.w800,
              ),
            ],
          ),
          SizedBox(height: context.h * 0.005),

          Divider(height: context.h * 0.02, color: AppColors.border),

          SizedBox(height: context.h * 0.002),
          _buildDetailRow(
            context,
            label: 'Payment Mode',
            trailing: _buildPaymentChip(context, paymentStyle),
          ),
          SizedBox(height: context.h * 0.002),

          if (entry.remark != null && entry.remark!.trim().isNotEmpty) ...[
            Divider(height: context.h * 0.02, color: AppColors.border),
            _buildDetailRow(
              context,
              label: 'Remark',
              trailing: AppText(
                entry.remark!,
                fontSize: context.sp(12),
                color: AppColors.sub,
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.right,
              ),
            ),
          ],
          Divider(height: context.h * 0.02, color: AppColors.border),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _openCollectionDetail(context, entry),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w * 0.01,
                  vertical: context.h * 0.004,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      'View Details',
                      fontSize: context.sp(12.5),
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
                    SizedBox(width: context.w * 0.01),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: context.sp(18),
                      color: AppColors.blue,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCollectionDetail(
    BuildContext context,
    TodaysCollectionItem entry,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final mediaQuery = MediaQuery.of(sheetContext);
        final topGap = context.h * 0.2;
        final usableHeight = mediaQuery.size.height - topGap;
        final amountLabel = controller
            .formatAmountText(entry.amount)
            .replaceFirst('Rs-', '₹');
        final timeLabel = controller
            .formatCollectionDateTime(entry.datetime)
            .replaceAll(',', ' ·');
        final paymentStyle = _paymentModeStyle(entry.paymode);

        return SafeArea(
          child: Container(
            height: usableHeight,
            width: double.infinity,
            margin: EdgeInsets.only(top: topGap),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLedgerIcon(context),
                            SizedBox(width: context.w * 0.03),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    entry.businessName ?? '--',
                                    fontSize: context.sp(16),
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  SizedBox(height: context.h * 0.003),
                                  AppText(
                                    timeLabel,
                                    fontSize: context.sp(12.5),
                                    color: AppColors.sub,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.h * 0.01),

                        Divider(
                          height: context.h * 0.02,
                          color: AppColors.border,
                        ),
                        SizedBox(height: context.h * 0.01),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w * 0.05,
                            vertical: context.h * 0.018,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomRight,
                              colors: [AppColors.blueDark_2, AppColors.blue_1],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              AppText(
                                'Total Amount',
                                fontSize: context.sp(13),
                                color: AppColors.white.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w600,
                              ),
                              const Spacer(),
                              AppText(
                                amountLabel,
                                fontSize: context.sp(25),
                                color: AppColors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: context.h * 0.02),
                        AppText(
                          'COLLECTION DETAILS',
                          fontSize: context.sp(11.5),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                        SizedBox(height: context.h * 0.015),
                        _buildDetailRow(
                          context,
                          label: 'Distributor',
                          trailing: AppText(
                            entry.businessName ?? '--',
                            fontSize: context.sp(14),
                            color: AppColors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(
                          height: context.h * 0.02,
                          color: AppColors.border,
                        ),
                        _buildDetailRow(
                          context,
                          label: 'Date & Time',
                          trailing: AppText(
                            timeLabel,
                            fontSize: context.sp(14),
                            color: AppColors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(
                          height: context.h * 0.02,
                          color: AppColors.border,
                        ),
                        _buildDetailRow(
                          context,
                          label: 'Payment Mode',
                          trailing: _buildPaymentChip(context, paymentStyle),
                        ),
                        Divider(
                          height: context.h * 0.02,
                          color: AppColors.border,
                        ),
                        _buildDetailRow(
                          context,
                          label: 'Amount',
                          trailing: AppText(
                            amountLabel,
                            fontSize: context.sp(14),
                            color: AppColors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (entry.remark != null &&
                            entry.remark!.trim().isNotEmpty) ...[
                          Divider(
                            height: context.h * 0.02,
                            color: AppColors.border,
                          ),
                          _buildDetailRow(
                            context,
                            label: 'Remark',
                            trailing: AppText(
                              entry.remark!,
                              fontSize: context.sp(14),
                              color: AppColors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                        if (entry.rejectRemark != null &&
                            entry.rejectRemark!.trim().isNotEmpty) ...[
                          Divider(
                            height: context.h * 0.02,
                            color: AppColors.border,
                          ),
                          _buildDetailRow(
                            context,
                            label: 'Reject Remark',
                            trailing: AppText(
                              entry.rejectRemark!,
                              fontSize: context.sp(14),
                              color: AppColors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                        if (entry.collectionImage != null &&
                            entry.collectionImage!.trim().isNotEmpty) ...[
                          SizedBox(height: context.h * 0.02),
                          AppText(
                            'ATTACHED PHOTO',
                            fontSize: context.sp(11.5),
                            color: AppColors.sub,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                          SizedBox(height: context.h * 0.012),
                          Container(
                            height: context.h * 0.12,
                            width: context.h * 0.12,
                            padding: EdgeInsets.all(context.w * 0.02),
                            decoration: BoxDecoration(
                              color: AppColors.blueLight,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                entry.collectionImage!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, _, __) => AppText(
                                  'No Image',
                                  fontSize: context.sp(11),
                                  color: AppColors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: context.h * 0.025),
                        SizedBox(
                          width: double.infinity,
                          height: context.h * 0.06,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.blueDark_2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: AppText(
                              'Close',
                              fontSize: context.sp(15),
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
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
      },
    );
  }

  Widget _buildLedgerIcon(BuildContext context) {
    return Container(
      height: context.h * 0.055,
      width: context.h * 0.055,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.home_outlined,
        color: AppColors.blue,
        size: context.sp(27),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required Widget trailing,
  }) {
    return Row(
      children: [
        AppText(
          label,
          fontSize: context.sp(13),
          color: AppColors.sub,
          fontWeight: FontWeight.w400,
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: trailing),
        ),
      ],
    );
  }

  Widget _buildPaymentChip(BuildContext context, _PaymentChipStyle style) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.03,
        vertical: context.h * 0.005,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Icon(style.icon, size: context.sp(14), color: style.text),
          SizedBox(width: context.w * 0.015),
          AppText(
            style.label,
            fontSize: context.sp(14),
            color: style.text,
            fontWeight: FontWeight.bold,
          ),
        ],
      ),
    );
  }

  _PaymentChipStyle _paymentModeStyle(String? mode) {
    final value = (mode ?? '').toLowerCase();
    if (value.contains('cheque')) {
      return _PaymentChipStyle(
        label: 'Cheque',
        icon: Icons.receipt_long_outlined,
        text: AppColors.purple,
        background: AppColors.blueLight,
      );
    }
    if (value.contains('bank')) {
      return _PaymentChipStyle(
        label: 'Bank Transfer',
        icon: Icons.account_balance_outlined,
        text: AppColors.blue,
        background: AppColors.blueLight,
      );
    }
    if (value.contains('upi') || value.contains('digital')) {
      return _PaymentChipStyle(
        label: 'UPI / QR',
        icon: Icons.qr_code_rounded,
        text: AppColors.orange,
        background: AppColors.blueLight,
      );
    }
    return _PaymentChipStyle(
      label: mode ?? '--',
      icon: Icons.account_balance_wallet_outlined,
      text: AppColors.sub,
      background: AppColors.blueLight,
    );
  }

  String _formatMonthLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _PaymentChipStyle {
  final String label;
  final IconData icon;
  final Color text;
  final Color background;

  const _PaymentChipStyle({
    required this.label,
    required this.icon,
    required this.text,
    required this.background,
  });
}
