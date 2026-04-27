import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/expense/controller/expense_controller.dart';
import 'package:tracivo/features/expense/model/expense_entry.dart';
import 'package:tracivo/features/expense/view/expense_detail.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class TodaysExpenseScreen extends StatefulWidget {
  final bool isMonthly;

  const TodaysExpenseScreen({super.key, this.isMonthly = false});

  @override
  State<TodaysExpenseScreen> createState() => _TodaysExpenseScreenState();
}

class _TodaysExpenseScreenState extends State<TodaysExpenseScreen> {
  ExpenseController get controller {
    if (Get.isRegistered<ExpenseController>()) {
      return Get.find<ExpenseController>();
    }
    return Get.put(ExpenseController(), permanent: true);
  }

  @override
  void initState() {
    super.initState();
    if (widget.isMonthly) {
      controller.selectedStatus.value = 'All';
      controller.selectedMonth.value = controller.monthLabelFromDate(
        DateTime.now(),
      );
      controller.loadMonthlyExpenseData();
    } else {
      controller.loadTodaysExpenses();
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
          widget.isMonthly ? 'My Expenses' : "Today's Expenses",
          fontSize: context.sp(17),
          color: AppColors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final isLoading = widget.isMonthly
              ? controller.isMonthlyExpensesLoading.value
              : controller.isTodaysExpensesLoading.value;
          final hasLoadedCurrentState = widget.isMonthly
              ? controller.monthlyExpenses.containsKey(
                  controller.selectedMonth.value,
                )
              : controller.todaysExpenses.isNotEmpty;

          if (isLoading && !hasLoadedCurrentState) {
            return const Center(child: CircularProgressIndicator());
          }

          return Stack(
            children: [
              _buildBody(context),
              if (controller.isDeletingExpense.value)
                Container(
                  color: Colors.black.withValues(alpha: 0.25),
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final filteredExpenses = _filteredExpenses;

    return Padding(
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
            _buildStatusFilters(context),
            SizedBox(height: context.h * 0.02),
          ],
          _buildSummaryCards(context, filteredExpenses),
          SizedBox(height: context.h * 0.02),
          Expanded(
            child: filteredExpenses.isEmpty
                ? SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: context.h * 0.02),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: AppText(
                        widget.isMonthly
                            ? 'No expenses found for this month.'
                            : 'No expenses found for today.',
                        fontSize: context.sp(13),
                        color: AppColors.sub,
                        fontWeight: FontWeight.w500,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(bottom: context.h * 0.02),
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final entry = filteredExpenses[index];
                      return Padding(
                        padding: EdgeInsets.only(bottom: context.h * 0.014),
                        child: _buildExpenseCard(context: context, entry: entry),
                      );
                    },
                  ),
          ),
        ],
      ),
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
            onTap: controller.goToPreviousMonth,
            isDisabled: !controller.canGoToPreviousMonth,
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
            onTap: controller.goToNextMonth,
            isDisabled: !controller.canGoToNextMonth,
          ),
        ],
      ),
    );
  }

  Widget _monthNavButton(
    BuildContext context, {
    required IconData icon,
    VoidCallback? onTap,
    bool isDisabled = false,
  }) {
    return Container(
      height: context.h * 0.045,
      width: context.h * 0.045,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Icon(
          icon,
          color: isDisabled ? AppColors.border : AppColors.blue,
          size: context.sp(22),
        ),
      ),
    );
  }

  Widget _buildExpenseCard({
    required BuildContext context,
    required ExpenseEntry entry,
  }) {
    final colors = _statusColors(entry.status);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(context.w * 0.04),
            child: Row(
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
                        fontSize: context.sp(15),
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                      SizedBox(height: context.h * 0.004),
                      AppText(
                        '${controller.formatExpenseDate(entry.dateTime)} · ${controller.formatExpenseTime(entry.dateTime)}',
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
          Divider(height: 1, color: AppColors.border),
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.w * 0.04,
              context.h * 0.012,
              context.w * 0.04,
              context.h * 0.012,
            ),
            child: Column(
              children: [
                _buildValueRow(
                  context: context,
                  label: 'Amount',
                  value: controller.formatCurrency(entry.amount),
                  valueColor: AppColors.text,
                ),
                if (entry.transportMode != null &&
                    entry.transportMode!.trim().isNotEmpty) ...[
                  SizedBox(height: context.h * 0.01),
                  _buildValueRow(
                    context: context,
                    label: 'Transport',
                    value: entry.transportMode!,
                    valueColor: AppColors.text,
                  ),
                ],
                if (entry.remark != null &&
                    entry.remark!.trim().isNotEmpty) ...[
                  SizedBox(height: context.h * 0.01),
                  _buildValueRow(
                    context: context,
                    label: 'Remark',
                    value: entry.remark!,
                    valueColor: AppColors.sub,
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.w * 0.04,
              context.h * 0.012,
              context.w * 0.04,
              context.h * 0.012,
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w * 0.03,
                    vertical: context.h * 0.006,
                  ),
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 6,
                        width: 6,
                        decoration: BoxDecoration(
                          color: colors.text,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: context.w * 0.02),
                      AppText(
                        entry.status,
                        fontSize: context.sp(12),
                        color: colors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => _openExpenseDetail(entry),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      AppText(
                        'View Details',
                        fontSize: context.sp(12),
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openExpenseDetail(ExpenseEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExpenseDetailSheet(entry: entry, controller: controller),
    );
  }

  _ExpenseStatusColors _statusColors(String status) {
    switch (status) {
      case 'All':
        return _ExpenseStatusColors(
          background: AppColors.blueLight,
          border: AppColors.blue,
          text: AppColors.blue,
        );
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

  List<ExpenseEntry> get _filteredExpenses {
    final entries = widget.isMonthly
        ? controller.filteredExpenses
        : controller.todaysExpenses;
    if (!widget.isMonthly) {
      return entries;
    }
    if (controller.selectedStatus.value == 'All') {
      return entries;
    }
    return entries
        .where((entry) => entry.status == controller.selectedStatus.value)
        .toList();
  }

  Widget _buildStatusFilters(BuildContext context) {
    return Row(
      children: controller.statusFilters
          .map(
            (status) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: status == controller.statusFilters.last
                      ? 0
                      : context.w * 0.008,
                ),
                child: _buildStatusChip(
                  context: context,
                  status: status,
                  isSelected: controller.selectedStatus.value == status,
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildStatusChip({
    required BuildContext context,
    required String status,
    required bool isSelected,
  }) {
    final colors = _statusColors(status);

    return InkWell(
      onTap: () => controller.selectStatus(status),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.01,
          vertical: context.h * 0.01,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colors.background : AppColors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? colors.border : AppColors.border,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: AppText(
              status,
              fontSize: context.sp(12),
              color: isSelected ? colors.text : AppColors.sub,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, List<ExpenseEntry> expenses) {
    final totalAmount = expenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final pendingCount = expenses.where((e) => e.status == 'Pending').length;
    final paidCount = expenses.where((e) => e.status == 'Paid').length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            context: context,
            label: 'Total',
            value: controller.formatCurrency(totalAmount),
            valueColor: AppColors.blue,
          ),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: _buildSummaryCard(
            context: context,
            label: 'Pending',
            value: pendingCount.toString(),
            valueColor: AppColors.orange,
          ),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: _buildSummaryCard(
            context: context,
            label: 'Paid',
            value: paidCount.toString(),
            valueColor: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required BuildContext context,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.02,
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
            color: AppColors.sub,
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

  Widget _buildValueRow({
    required BuildContext context,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        SizedBox(
          width: context.w * 0.22,
          child: AppText(
            label,
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: AppText(
              value,
              fontSize: context.sp(13),
              color: valueColor ?? AppColors.text,
              fontWeight: FontWeight.w700,
              textAlign: TextAlign.right,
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
