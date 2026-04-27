import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/visit/controller/visit_controller.dart';
import 'package:tracivo/features/visit/model/todays_visit_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class TodaysVisitScreen extends StatefulWidget {
  final bool isMonthly;

  const TodaysVisitScreen({super.key, this.isMonthly = false});

  @override
  State<TodaysVisitScreen> createState() => _TodaysVisitScreenState();
}

class _TodaysVisitScreenState extends State<TodaysVisitScreen> {
  VisitController get controller {
    if (Get.isRegistered<VisitController>()) {
      return Get.find<VisitController>();
    }
    return Get.put(VisitController(), permanent: true);
  }

  String _selectedFilter = 'All';
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    if (widget.isMonthly) {
      controller.getVisitTypes();
    }
    _loadData();
  }

  List<String> get _filters => [
    'All',
    ...controller.visitTypeOptions
        .map((item) => item.name.trim())
        .where((name) => name.isNotEmpty),
  ];

  List<TodaysVisitItem> get _visibleVisits {
    if (!_filters.contains(_selectedFilter)) {
      _selectedFilter = 'All';
    }

    if (_selectedFilter == 'All') return controller.todaysVisits;

    return controller.todaysVisits.where((item) {
      final typeName = (item.typeName ?? '').trim().toLowerCase();
      return typeName == _selectedFilter.trim().toLowerCase();
    }).toList();
  }

  void _loadData() {
    if (widget.isMonthly) {
      controller.loadVisits(
        month: _selectedMonth.month,
        year: _selectedMonth.year,
      );
    } else {
      controller.loadVisits(date: DateTime.now());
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
          'My Visits',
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
                    _buildTotalVisits(context),
                    SizedBox(height: context.h * 0.02),
                    Expanded(
                      child: !controller.isTodaysVisitsLoading.value &&
                              _visibleVisits.isEmpty
                          ? SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              child: _buildEmptyState(context),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.only(bottom: context.h * 0.02),
                              itemCount: _visibleVisits.length,
                              itemBuilder: (context, index) {
                                final entry = _visibleVisits[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: context.h * 0.016,
                                  ),
                                  child: _buildVisitCard(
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
              if (controller.isTodaysVisitsLoading.value)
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
          final filter = _filters[index];
          final isSelected = filter == _selectedFilter;
          return Padding(
            padding: EdgeInsets.only(right: context.w * 0.02),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = filter),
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
                  filter,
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

  Widget _buildTotalVisits(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.018,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          AppText(
            'Total Visits',
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
          ),
          const Spacer(),
          AppText(
            _visibleVisits.length.toString(),
            fontSize: context.sp(16),
            color: AppColors.blueDark_2,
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
            Icons.location_on_outlined,
            size: context.sp(42),
            color: AppColors.hint,
          ),
          SizedBox(height: context.h * 0.012),
          AppText(
            _selectedFilter == 'All'
                ? 'No visits found for this month'
                : 'No ${_selectedFilter.toLowerCase()} found',
            fontSize: context.sp(12),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVisitCard({
    required BuildContext context,
    required TodaysVisitItem entry,
  }) {
    final dateLabel = controller
        .formatVisitDateTime(entry.visitDatetime)
        .replaceAll(',', ' ·');
    final typeStyle = _visitTypeStyle(entry.typeName);
    final followUpLabel = controller.formatFollowUpDateFromApi(
      entry.nextFollowupDate,
    );
    final photos = _parsePhotos(entry.visitImage);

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
              _buildVisitIcon(context),
              SizedBox(width: context.w * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      entry.visitToName ?? '--',
                      fontSize: context.sp(14),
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
              _buildTypeChip(context, typeStyle),
            ],
          ),
          SizedBox(height: context.h * 0.016),
          _buildDetailRow(
            context,
            label: 'Notes',
            trailing: AppText(
              entry.visitNotes ?? '--',
              fontSize: context.sp(12),
              color: AppColors.sub,
              fontWeight: FontWeight.w600,
              textAlign: TextAlign.right,
            ),
          ),
          if (entry.nextFollowupDate != null &&
              entry.nextFollowupDate!.trim().isNotEmpty) ...[
            Divider(height: context.h * 0.02, color: AppColors.border),
            _buildDetailRow(
              context,
              label: 'Follow-up',
              trailing: _buildFollowupChip(context, followUpLabel),
            ),
          ],
          Divider(height: context.h * 0.02, color: AppColors.border),
          _buildDetailRow(
            context,
            label: 'Photos',
            trailing: AppText(
              '${photos.length} attached',
              fontSize: context.sp(12),
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          Divider(height: context.h * 0.02, color: AppColors.border),
          GestureDetector(
            onTap: () => _openVisitDetail(entry),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
    );
  }

  Widget _buildVisitIcon(BuildContext context) {
    return Container(
      height: context.h * 0.055,
      width: context.h * 0.055,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.location_on_outlined,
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          fontSize: context.sp(12.5),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
        const Spacer(),
        Flexible(child: trailing),
      ],
    );
  }

  Widget _buildTypeChip(BuildContext context, _VisitTypeStyle style) {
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
      child: AppText(
        style.label,
        fontSize: context.sp(11.5),
        color: style.text,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildFollowupChip(BuildContext context, String label) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.03,
        vertical: context.h * 0.004,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFF2C97C)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: context.sp(14),
            color: AppColors.orange,
          ),
          SizedBox(width: context.w * 0.015),
          AppText(
            label,
            fontSize: context.sp(11.5),
            color: AppColors.orange,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }

  void _openVisitDetail(TodaysVisitItem entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VisitDetailSheet(entry: entry, controller: controller),
    );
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

class _VisitDetailSheet extends StatelessWidget {
  final TodaysVisitItem entry;
  final VisitController controller;

  const _VisitDetailSheet({required this.entry, required this.controller});

  @override
  Widget build(BuildContext context) {
    final typeStyle = _visitTypeStyle(entry.typeName);
    final dateLabel = controller.formatVisitDateTime(entry.visitDatetime);
    final followUpLabel = controller.formatFollowUpDateFromApi(
      entry.nextFollowupDate,
    );
    final photos = _parsePhotos(entry.visitImage);
    final hasFollowUp =
        entry.nextFollowupDate != null && entry.nextFollowupDate!.isNotEmpty;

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
                        _buildVisitIcon(context),
                        SizedBox(width: context.w * 0.03),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                entry.visitToName ?? '--',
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
                    SizedBox(height: context.h * 0.02),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: context.w * 0.04,
                        vertical: context.h * 0.02,
                      ),
                      decoration: BoxDecoration(
                        color: typeStyle.background,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: context.h * 0.05,
                            width: context.h * 0.05,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.location_on_outlined,
                              color: typeStyle.text,
                              size: context.sp(20),
                            ),
                          ),
                          SizedBox(width: context.w * 0.03),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                'Visit Type',
                                fontSize: context.sp(12),
                                color: typeStyle.text.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w600,
                              ),
                              SizedBox(height: context.h * 0.004),
                              AppText(
                                typeStyle.label,
                                fontSize: context.sp(16),
                                color: typeStyle.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'VISIT DETAILS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    _detailRow(
                      context,
                      label: 'Distributor',
                      value: entry.visitToName ?? '--',
                    ),
                    _divider(context),
                    _detailRow(context, label: 'Date & Time', value: dateLabel),
                    _divider(context),
                    _detailRow(
                      context,
                      label: 'Notes',
                      value: entry.visitNotes ?? '--',
                      valueStyle: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: AppColors.sub,
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (hasFollowUp) ...[
                      _divider(context),
                      _detailRow(
                        context,
                        label: 'Follow-up Date',
                        value: followUpLabel,
                        trailing: _buildFollowupChip(context, followUpLabel),
                      ),
                    ],
                    SizedBox(height: context.h * 0.02),
                    AppText(
                      'PHOTOS',
                      fontSize: context.sp(11),
                      color: AppColors.hint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                    SizedBox(height: context.h * 0.012),
                    Wrap(
                      spacing: context.w * 0.03,
                      runSpacing: context.h * 0.02,
                      children: List.generate(
                        photos.isEmpty ? 2 : photos.length,
                        (index) {
                          final path = photos.isEmpty ? null : photos[index];
                          return _buildPhotoTile(
                            context,
                            label: 'Photo ${index + 1}',
                            path: path,
                          );
                        },
                      ),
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

  Widget _detailRow(
    BuildContext context, {
    required String label,
    required String value,
    Widget? trailing,
    TextStyle? valueStyle,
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
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style:
                      valueStyle ??
                      TextStyle(
                        fontSize: context.sp(12.5),
                        color: AppColors.text,
                        fontWeight: FontWeight.w700,
                      ),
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

  Widget _buildVisitIcon(BuildContext context) {
    return Container(
      height: context.h * 0.055,
      width: context.h * 0.055,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.location_on_outlined,
        color: AppColors.blue,
        size: context.sp(20),
      ),
    );
  }

  Widget _buildFollowupChip(BuildContext context, String label) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.03,
        vertical: context.h * 0.004,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3D6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFF2C97C)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: context.sp(14),
            color: AppColors.orange,
          ),
          SizedBox(width: context.w * 0.015),
          AppText(
            label,
            fontSize: context.sp(11.5),
            color: AppColors.orange,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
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

  _VisitTypeStyle _visitTypeStyle(String? value) {
    final label = value?.trim().isNotEmpty == true ? value!.trim() : '--';
    final normalized = label.toLowerCase();
    if (normalized.contains('intro')) {
      return const _VisitTypeStyle(
        label: 'Introduction',
        background: Color(0xFFEDE9FE),
        border: Color(0xFFD6CCFF),
        text: Color(0xFF7C3AED),
      );
    }
    if (normalized.contains('follow')) {
      return const _VisitTypeStyle(
        label: 'Follow-up Visit',
        background: Color(0xFFDFF6FF),
        border: Color(0xFFBAE6FD),
        text: Color(0xFF0891B2),
      );
    }
    if (normalized.contains('collection')) {
      return const _VisitTypeStyle(
        label: 'Collection Visit',
        background: Color(0xFFE8F7EA),
        border: Color(0xFFC7F1D2),
        text: Color(0xFF16A34A),
      );
    }
    if (normalized.contains('complaint')) {
      return const _VisitTypeStyle(
        label: 'Complaint Visit',
        background: Color(0xFFFDE8E8),
        border: Color(0xFFF5B8B8),
        text: Color(0xFFDC2626),
      );
    }
    return _VisitTypeStyle(
      label: label,
      background: AppColors.blueLight,
      border: AppColors.border,
      text: AppColors.blue,
    );
  }

  List<String> _parsePhotos(String? value) {
    if (value == null || value.trim().isEmpty) return [];
    if (value.contains(',')) {
      return value
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [value.trim()];
  }
}

_VisitTypeStyle _visitTypeStyle(String? value) {
  final label = value?.trim().isNotEmpty == true ? value!.trim() : '--';
  final normalized = label.toLowerCase();
  if (normalized.contains('intro')) {
    return const _VisitTypeStyle(
      label: 'Introduction',
      background: Color(0xFFEDE9FE),
      border: Color(0xFFD6CCFF),
      text: Color(0xFF7C3AED),
    );
  }
  if (normalized.contains('follow')) {
    return const _VisitTypeStyle(
      label: 'Follow-up Visit',
      background: Color(0xFFDFF6FF),
      border: Color(0xFFBAE6FD),
      text: Color(0xFF0891B2),
    );
  }
  if (normalized.contains('collection')) {
    return const _VisitTypeStyle(
      label: 'Collection Visit',
      background: Color(0xFFE8F7EA),
      border: Color(0xFFC7F1D2),
      text: Color(0xFF16A34A),
    );
  }
  if (normalized.contains('complaint')) {
    return const _VisitTypeStyle(
      label: 'Complaint Visit',
      background: Color(0xFFFDE8E8),
      border: Color(0xFFF5B8B8),
      text: Color(0xFFDC2626),
    );
  }
  return _VisitTypeStyle(
    label: label,
    background: AppColors.blueLight,
    border: AppColors.border,
    text: AppColors.blue,
  );
}

List<String> _parsePhotos(String? value) {
  if (value == null || value.trim().isEmpty) return [];
  if (value.contains(',')) {
    return value
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return [value.trim()];
}

class _VisitTypeStyle {
  final String label;
  final Color background;
  final Color border;
  final Color text;

  const _VisitTypeStyle({
    required this.label,
    required this.background,
    required this.border,
    required this.text,
  });
}
