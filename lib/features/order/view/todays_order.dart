import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/order/controller/order_controller.dart';
import 'package:tracivo/features/order/model/todays_order_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class TodaysOrderScreen extends StatefulWidget {
  final bool isMonthly;

  const TodaysOrderScreen({super.key, this.isMonthly = false});

  @override
  State<TodaysOrderScreen> createState() => _TodaysOrderScreenState();
}

class _TodaysOrderScreenState extends State<TodaysOrderScreen> {
  OrderController get controller {
    if (Get.isRegistered<OrderController>()) {
      return Get.find<OrderController>();
    }
    return Get.put(OrderController(), permanent: true);
  }

  final List<String> _filters = const [
    'All',
    'Pending',
    'Confirmed',
    'Delivered',
    'Cancelled',
  ];
  int _selectedFilter = 0;
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    _loadData();
  }

  void _loadData() {
    if (widget.isMonthly) {
      controller.loadOrders(
        month: _selectedMonth.month,
        year: _selectedMonth.year,
      );
    } else {
      controller.loadOrders(date: DateTime.now());
    }
  }

  List<TodaysOrderItem> get _visibleOrders {
    if (_selectedFilter == 0) return controller.todaysOrders;

    final selectedStatus = _filters[_selectedFilter].toLowerCase();
    return controller.todaysOrders.where((item) {
      final status = (item.orderStatus ?? '').trim().toLowerCase();
      return status == selectedStatus;
    }).toList();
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
          'My Orders',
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
                      SizedBox(height: context.h * 0.018),
                      _buildFilterChips(context),
                      SizedBox(height: context.h * 0.02),
                    ],
                    _buildSummaryCard(context),
                    SizedBox(height: context.h * 0.02),
                    Expanded(
                      child: !controller.isTodaysOrdersLoading.value &&
                              _visibleOrders.isEmpty
                          ? SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              child: _buildEmptyState(context),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              itemCount: _visibleOrders.length,
                              itemBuilder: (context, index) {
                                final entry = _visibleOrders[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: context.h * 0.016,
                                  ),
                                  child: _buildOrderCard(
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
              if (controller.isTodaysOrdersLoading.value)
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
            onTap: _goToPreviousMonth,
          ),
          Expanded(
            child: Center(
              child: AppText(
                _currentMonthLabel(),
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _monthNavButton(
            context,
            icon: Icons.chevron_right_rounded,
            onTap: _goToNextMonth,
            isDisabled: !_canGoToNextMonth,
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

  Widget _buildFilterChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_filters.length, (index) {
          final isSelected = index == _selectedFilter;
          return Padding(
            padding: EdgeInsets.only(right: context.w * 0.02),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = index),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w * 0.04,
                  vertical: context.h * 0.008,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.blueLight : AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isSelected ? AppColors.blue : AppColors.border,
                  ),
                ),
                child: AppText(
                  _filters[index],
                  fontSize: context.sp(12.5),
                  color: isSelected ? AppColors.blue : AppColors.sub,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    final totalValue = _visibleOrders.fold<double>(
      0,
      (sum, item) => sum + _parseAmount(item.totalAmount),
    );
    final totalLabel = _money(totalValue, digits: 0);

    final pendingCount = _countStatus('pending', _visibleOrders);
    final confirmedCount = _countStatus('confirmed', _visibleOrders);
    final deliveredCount = _countStatus('delivered', _visibleOrders);
    final cancelledCount = _countStatus('cancelled', _visibleOrders);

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
              horizontal: context.w * 0.04,
              vertical: context.h * 0.018,
            ),
            child: Row(
              children: [
                AppText(
                  'Total Order Value',
                  fontSize: context.sp(13),
                  color: AppColors.sub,
                  fontWeight: FontWeight.w600,
                ),
                const Spacer(),
                AppText(
                  totalLabel,
                  fontSize: context.sp(16),
                  color: AppColors.blueDark_2,
                  fontWeight: FontWeight.w800,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          Row(
            children: [
              _summaryStat(context, 'Pending', pendingCount, AppColors.orange),
              _summaryDivider(context),
              _summaryStat(
                context,
                'Confirmed',
                confirmedCount,
                AppColors.blue,
              ),
              _summaryDivider(context),
              _summaryStat(
                context,
                'Delivered',
                deliveredCount,
                AppColors.green,
              ),
              _summaryDivider(context),
              _summaryStat(
                context,
                'Cancelled',
                cancelledCount,
                AppColors.error,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryStat(
    BuildContext context,
    String label,
    int value,
    Color color,
  ) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.h * 0.014),
        child: Column(
          children: [
            AppText(
              value.toString(),
              fontSize: context.sp(16),
              color: color,
              fontWeight: FontWeight.w800,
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
        ),
      ),
    );
  }

  Widget _summaryDivider(BuildContext context) {
    return Container(
      width: 1,
      height: context.h * 0.07,
      color: AppColors.border,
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
            _selectedFilter == 0
                ? 'No orders found for this month'
                : 'No ${_filters[_selectedFilter].toLowerCase()} orders found',
            fontSize: context.sp(12),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard({
    required BuildContext context,
    required TodaysOrderItem entry,
  }) {
    final amountLabel = controller.formatOrderAmount(entry.totalAmount);
    final timeLabel = controller
        .formatOrderDateTime(entry)
        .replaceAll(',', ' ·');
    final statusStyle = _statusStyle(entry.orderStatus);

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
                    SizedBox(height: context.h * 0.004),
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
                fontSize: context.sp(16),
                color: AppColors.blueDark_2,
                fontWeight: FontWeight.w800,
              ),
            ],
          ),
          SizedBox(height: context.h * 0.016),
          _buildDetailRow(
            context,
            label: 'Order ID',
            trailing: AppText(
              entry.id ?? '--',
              fontSize: context.sp(12),
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ),
          Divider(height: context.h * 0.02, color: AppColors.border),
          _buildDetailRow(
            context,
            label: 'Items',
            trailing: AppText(
              '${entry.items.length} products',
              fontSize: context.sp(12),
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          Divider(height: context.h * 0.02, color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusChip(context, statusStyle),
              GestureDetector(
                onTap: () => _openOrderDetail(entry),
                child: Row(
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
            ],
          ),
        ],
      ),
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
        size: context.sp(20),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required Widget trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          label,
          fontSize: context.sp(12.5),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
        // const Spacer(),
        Flexible(child: trailing),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, _StatusStyle style) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.03,
        vertical: context.h * 0.005,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: style.text,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: context.w * 0.015),
          AppText(
            style.label,
            fontSize: context.sp(12),
            color: style.text,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  void _openOrderDetail(TodaysOrderItem entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderDetailSheet(entry: entry, controller: controller),
    );
  }

  int _countStatus(String status, List<TodaysOrderItem> orders) {
    final query = status.toLowerCase();
    return orders
        .where((item) => (item.orderStatus ?? '').toLowerCase() == query)
        .length;
  }

  String _currentMonthLabel() {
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
    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  bool get _canGoToNextMonth {
    final now = DateTime.now();
    return _selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month);
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    _loadData();
  }

  void _goToNextMonth() {
    if (!_canGoToNextMonth) return;
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    _loadData();
  }
}

class _OrderDetailSheet extends StatelessWidget {
  final TodaysOrderItem entry;
  final OrderController controller;

  const _OrderDetailSheet({required this.entry, required this.controller});

  @override
  Widget build(BuildContext context) {
    final dateLabel = controller.formatOrderDateTime(entry);
    final totalAmount = _parseAmount(entry.totalAmount);
    final subTotal = _parseAmount(entry.subTotal);
    final gst =
        _parseAmount(entry.totalSgst) +
        _parseAmount(entry.totalCgst) +
        _parseAmount(entry.totalIgst);
    final statusStyle = _statusStyle(entry.orderStatus);

    return Container(
      constraints: BoxConstraints(maxHeight: context.h * 0.92),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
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
            Expanded(
              child: Padding(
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
                              SizedBox(height: context.h * 0.004),
                              AppText(
                                dateLabel,
                                fontSize: context.sp(12),
                                color: AppColors.sub,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.h * 0.017),
                    _buildOrderValueCard(context, totalAmount),
                    SizedBox(height: context.h * 0.017),
                    AppText(
                      'ORDER DETAILS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    _detailRow(context, 'Order ID', entry.id ?? '--'),
                    _divider(context),
                    _detailRow(
                      context,
                      'Sub Total',
                      _money(subTotal, digits: 2),
                    ),
                    _divider(context),
                    _detailRow(
                      context,
                      'Total GST',
                      _money(gst, digits: 2),
                      valueColor: AppColors.orange,
                    ),
                    _divider(context),
                    _detailRow(
                      context,
                      'Status',
                      statusStyle.label,
                      trailing: _buildStatusChip(context, statusStyle),
                    ),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'ORDER ITEMS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    Expanded(child: _buildOrderItemsTable(context, entry)),
                    SizedBox(height: context.h * 0.016),
                    _buildGrandTotalRow(context, totalAmount),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.w * 0.06,
                context.h * 0.01,
                context.w * 0.06,
                context.h * 0.015,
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

  Widget _buildOrderValueCard(BuildContext context, double totalAmount) {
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
              'Order Value (incl. GST)',
              fontSize: context.sp(13),
              color: AppColors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
          AppText(
            _money(totalAmount, digits: 2),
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
    Widget? trailing,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AppText(
            label,
            fontSize: context.sp(12.5),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child:
                trailing ??
                AppText(
                  value,
                  fontSize: context.sp(12.5),
                  color: valueColor ?? AppColors.text,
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

  Widget _buildOrderItemsTable(BuildContext context, TodaysOrderItem entry) {
    if (entry.items.isEmpty) {
      return Container(
        width: double.infinity,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.06,
          vertical: context.h * 0.02,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: AppText(
          'No items available',
          fontSize: context.sp(12),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      );
    }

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
                  flex: 4,
                  child: _TableHeaderCell('Product', textAlign: TextAlign.left),
                ),
                Expanded(flex: 2, child: _TableHeaderCell('Qty')),
                Expanded(flex: 2, child: _TableHeaderCell('Price')),
                Expanded(flex: 2, child: _TableHeaderCell('Total')),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: entry.items.length,
              itemBuilder: (context, index) {
                final item = entry.items[index];
                final isLast = index == entry.items.length - 1;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.w * 0.04,
                    vertical: context.h * 0.012,
                  ),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(
                              color: AppColors.border,
                              width: 0.8,
                            ),
                          ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              (item.productName ?? '--').toUpperCase(),
                              fontSize: context.sp(12),
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                            ),
                            SizedBox(height: context.h * 0.003),
                            AppText(
                              '${item.packSize ?? '--'} · GST ${item.gstRate ?? '--'}%',
                              fontSize: context.sp(10.5),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: AppText(
                          item.qty ?? '--',
                          fontSize: context.sp(12),
                          color: AppColors.text,
                          fontWeight: FontWeight.w600,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: AppText(
                          _money(_parseAmount(item.price), digits: 0),
                          fontSize: context.sp(12),
                          color: AppColors.sub,
                          fontWeight: FontWeight.w600,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: AppText(
                          _money(_parseAmount(item.totalAmount), digits: 0),
                          fontSize: context.sp(12),
                          color: AppColors.blue,
                          fontWeight: FontWeight.w700,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrandTotalRow(BuildContext context, double totalAmount) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.014,
      ),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          AppText(
            'Grand Total (incl. GST)',
            fontSize: context.sp(12.5),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
          const Spacer(),
          AppText(
            _money(totalAmount, digits: 2),
            fontSize: context.sp(14),
            color: AppColors.blueDark_2,
            fontWeight: FontWeight.w800,
          ),
        ],
      ),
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
        size: context.sp(20),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, _StatusStyle style) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.03,
        vertical: context.h * 0.005,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: style.text,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: context.w * 0.015),
          AppText(
            style.label,
            fontSize: context.sp(12),
            color: style.text,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

double _parseAmount(String? value) {
  return double.tryParse(value ?? '') ?? 0;
}

String _money(double value, {int digits = 2}) {
  return '₹${value.toStringAsFixed(digits)}';
}

_StatusStyle _statusStyle(String? status) {
  final label = status?.trim().isNotEmpty == true ? status!.trim() : '--';
  final normalized = label.toLowerCase();
  if (normalized.contains('pending')) {
    return const _StatusStyle(
      label: 'Pending',
      text: AppColors.orange,
      background: Color(0xFFFFF3D6),
      border: Color(0xFFF2C97C),
    );
  }
  if (normalized.contains('confirmed')) {
    return const _StatusStyle(
      label: 'Confirmed',
      text: AppColors.blue,
      background: AppColors.blueLight,
      border: AppColors.blue,
    );
  }
  if (normalized.contains('delivered')) {
    return const _StatusStyle(
      label: 'Delivered',
      text: AppColors.green,
      background: AppColors.greenLight,
      border: AppColors.green,
    );
  }
  if (normalized.contains('cancel')) {
    return const _StatusStyle(
      label: 'Cancelled',
      text: AppColors.error,
      background: Color(0xFFFDE8E8),
      border: Color(0xFFF5B8B8),
    );
  }
  return _StatusStyle(
    label: label,
    text: AppColors.sub,
    background: AppColors.blueLight,
    border: AppColors.border,
  );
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

class _StatusStyle {
  final String label;
  final Color text;
  final Color background;
  final Color border;

  const _StatusStyle({
    required this.label,
    required this.text,
    required this.background,
    required this.border,
  });
}
