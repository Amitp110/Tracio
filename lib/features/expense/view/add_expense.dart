import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/expense/controller/expense_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  ExpenseController get controller => Get.find<ExpenseController>();

  @override
  void initState() {
    super.initState();
    controller.loadExpenseTypes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Obx(
          () => Padding(
            padding: EdgeInsets.only(
              left: context.w * 0.025,
              top: context.h * 0.02,
              right: context.w * 0.025,
              bottom: context.h * 0.015,
            ),

            child: SizedBox(
              width: context.w * 0.9,
              child: _buildSaveButton(context),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(
          () => Stack(
            children: [
              Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: controller.isExpenseTypesLoading.value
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
                                _buildExpenseCategoryCard(context),
                                SizedBox(height: context.h * 0.02),
                                if (controller.selectedExpenseType.value ==
                                    null) ...[
                                  _buildEmptyInfoCard(context),
                                ] else ...[
                                  if (controller.isTravelExpense) ...[
                                    _buildTransportModeCard(context),
                                    SizedBox(height: context.h * 0.02),
                                  ],
                                  if (controller.isPublicTravel) ...[
                                    _buildAmountCard(context),
                                    SizedBox(height: context.h * 0.02),
                                    _buildPhotoCard(
                                      context,
                                      title: 'Travel Photo',
                                      helperText:
                                          'Add 1 photo — ticket or receipt',
                                    ),
                                    SizedBox(height: context.h * 0.02),
                                  ],
                                  if (controller.isPrivateTravel) ...[
                                    _buildKmDetailsCard(context),
                                    SizedBox(height: context.h * 0.02),
                                    _buildPhotoCard(
                                      context,
                                      title: 'Travel Photos',
                                      helperText:
                                          'Add 2 photos — start & end odometer reading',
                                    ),
                                    SizedBox(height: context.h * 0.02),
                                  ],
                                  if (!controller.isTravelExpense) ...[
                                    _buildAmountCard(context),
                                    SizedBox(height: context.h * 0.02),
                                    _buildPhotoCard(
                                      context,
                                      title: 'Expense Photo',
                                      helperText:
                                          'Add 1 photo — bill or receipt',
                                    ),
                                    SizedBox(height: context.h * 0.02),
                                  ],
                                  _buildDateTimeSection(context),
                                  SizedBox(height: context.h * 0.02),
                                  _buildRemarkSection(context),
                                ],
                                SizedBox(height: context.h * 0.12),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required BuildContext context,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.w * 0.04,
        context.h * 0.015,
        context.w * 0.04,
        context.h * 0.015,
      ),
      decoration: const BoxDecoration(color: AppColors.blueDark_2),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              height: context.h * 0.045,
              width: context.h * 0.045,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.blueDark_2, width: 0.1),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.white,
                size: 18,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: AppText(
                controller.isExpenseEditMode.value
                    ? 'Edit Expense'
                    : 'Add Expense',
                fontSize: context.sp(18),
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: context.h * 0.045),
        ],
      ),
    );
  }

  Widget _buildExpenseCategoryCard(BuildContext context) {
    return _buildDropdownCard(
      context: context,
      child: DropdownButtonFormField<String>(
        initialValue: controller.selectedExpenseTypeId.value,
        isExpanded: true,
        borderRadius: BorderRadius.circular(16),
        decoration:
            _inputDecoration(
              hint: controller.isExpenseTypesLoading.value
                  ? 'Loading expense categories...'
                  : 'Select expense category...',
              filled: true,
            ).copyWith(
              prefixIcon: const Icon(
                Icons.category_outlined,
                color: AppColors.sub,
              ),
              labelText: 'Expense Category *',
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: TextStyle(
                color: AppColors.sub,
                fontWeight: FontWeight.w600,
                fontSize: context.sp(12),
              ),
            ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.sub,
        ),
        dropdownColor: AppColors.white,
        items: controller.expenseTypeOptions
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.id,
                child: AppText(
                  option.name,
                  fontSize: context.sp(14),
                  color: AppColors.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
            .toList(),
        onChanged: controller.selectExpenseType,
      ),
    );
  }

  Widget _buildEmptyInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.05,
        vertical: context.h * 0.05,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.note_add_outlined,
            size: context.sp(42),
            color: AppColors.border,
          ),
          SizedBox(height: context.h * 0.015),
          AppText(
            'Select an expense category above\nto fill in the details',
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w500,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTransportModeCard(BuildContext context) {
    return _buildSectionCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            icon: Icons.directions_bus_outlined,
            title: 'Vehicle Type',
            isRequired: true,
          ),
          SizedBox(height: context.h * 0.014),
          _buildTransportTiles(context),
        ],
      ),
    );
  }

  Widget _buildTransportTiles(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - context.w * 0.03) / 2;
        return Row(
          children: controller.transportModeOptions.map((mode) {
            final isSelected = controller.selectedTransportMode.value == mode;
            final label = mode.toLowerCase().contains('public')
                ? 'Public'
                : 'Private';
            final icon = mode.toLowerCase().contains('public')
                ? Icons.directions_bus_outlined
                : Icons.directions_car_outlined;
            return Padding(
              padding: EdgeInsets.only(
                right: mode == controller.transportModeOptions.first
                    ? context.w * 0.03
                    : 0,
              ),
              child: SizedBox(
                width: tileWidth,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => controller.selectTransportMode(mode),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.w * 0.03,
                      vertical: context.h * 0.016,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.blue : AppColors.border,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: context.h * 0.042,
                          width: context.h * 0.042,
                          decoration: BoxDecoration(
                            color: AppColors.blueLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: AppColors.sub, size: 18),
                        ),
                        SizedBox(width: context.w * 0.02),
                        Expanded(
                          child: AppText(
                            label,
                            fontSize: context.sp(13),
                            color: AppColors.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildAmountCard(BuildContext context) {
    return _buildSectionCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(context, 'Amount', isRequired: true),
          SizedBox(height: context.h * 0.01),
          _buildTextFieldCard(
            context: context,
            child: TextField(
              controller: controller.publicAmountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: controller.onFormChanged,
              decoration: _inputDecoration(hint: 'Enter amount', filled: true)
                  .copyWith(
                    prefixIcon: const Icon(
                      Icons.currency_rupee_rounded,
                      color: AppColors.sub,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKmDetailsCard(BuildContext context) {
    return _buildSectionCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            context,
            icon: Icons.route_outlined,
            title: 'KM Details',
            isRequired: true,
          ),
          SizedBox(height: context.h * 0.014),
          Row(
            children: [
              Expanded(
                child: _buildTextFieldCard(
                  context: context,
                  child: TextField(
                    controller: controller.startKmController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}$'),
                      ),
                    ],
                    onChanged: controller.onFormChanged,
                    decoration: _inputDecoration(
                      hint: 'e.g. 12450',
                      filled: true,
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.w * 0.03),
              Expanded(
                child: _buildTextFieldCard(
                  context: context,
                  child: TextField(
                    controller: controller.endKmController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}$'),
                      ),
                    ],
                    onChanged: controller.onFormChanged,
                    decoration: _inputDecoration(
                      hint: 'e.g. 12520',
                      filled: true,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(
    BuildContext context, {
    required String title,
    required String helperText,
  }) {
    return _buildSectionCard(
      context,
      child: _buildGallerySection(
        context: context,
        title: title,
        helperText: helperText,
      ),
    );
  }

  Widget _buildDateTimeSection(BuildContext context) {
    return _buildSectionCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(context, 'Date & Time', isRequired: true),
          SizedBox(height: context.h * 0.01),
          _buildDateTimeCard(context),
        ],
      ),
    );
  }

  Widget _buildRemarkSection(BuildContext context) {
    return _buildSectionCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel(context, 'Title', isRequired: true),
          SizedBox(height: context.h * 0.01),
          _buildTextFieldCard(
            context: context,
            child: TextField(
              controller: controller.expenseTitleController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: controller.onFormChanged,
              decoration: _inputDecoration(
                hint: 'Enter expense title',
                filled: true,
              ),
            ),
          ),
          SizedBox(height: context.h * 0.018),
          Row(
            children: [
              AppText(
                'Remark',
                fontSize: context.sp(13),
                color: AppColors.sub,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(width: context.w * 0.02),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w * 0.02,
                  vertical: context.h * 0.003,
                ),
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppText(
                  'Optional',
                  fontSize: context.sp(11),
                  color: AppColors.sub,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: context.h * 0.01),
          _buildTextFieldCard(
            context: context,
            child: TextField(
              controller: controller.expenseRemarkController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                hint: 'Add a note about this expense...',
                filled: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SizedBox(
            height: context.h * 0.065,
            child: OutlinedButton(
              onPressed: controller.canSaveExpense
                  ? controller.saveExpense
                  : null,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.blue,
                disabledBackgroundColor: AppColors.blue,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: const BorderSide(color: AppColors.border),
              ),
              child: controller.isSavingExpense.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.save_outlined, color: AppColors.white),
                        SizedBox(width: context.w * 0.02),
                        AppText(
                          controller.isExpenseEditMode.value
                              ? 'Update Expense'
                              : 'Save Expense',
                          fontSize: context.sp(15),
                          color: AppColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.w * 0.045),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.blueRing,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isRequired = false,
  }) {
    return Row(
      children: [
        Container(
          height: context.h * 0.042,
          width: context.h * 0.042,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: AppColors.blue),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          child: Row(
            children: [
              AppText(
                title,
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
              if (isRequired)
                AppText(
                  ' *',
                  fontSize: context.sp(14),
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(
    BuildContext context,
    String label, {
    bool isRequired = false,
  }) {
    return Row(
      children: [
        AppText(
          label,
          fontSize: context.sp(13),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
        if (isRequired)
          AppText(
            ' *',
            fontSize: context.sp(13),
            color: AppColors.red,
            fontWeight: FontWeight.w600,
          ),
      ],
    );
  }

  Widget _buildTextFieldCard({
    required BuildContext context,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _buildGallerySection({
    required BuildContext context,
    required String title,
    required String helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: context.h * 0.042,
              width: context.h * 0.042,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.blue,
                size: 18,
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: AppText(
                title,
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: context.h * 0.012),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.w * 0.04),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: expensePhotoSourceButton(
                  label: 'Camera',
                  icon: Icons.photo_camera_rounded,
                  onTap: controller.pickExpenseImageFromCamera,
                ),
              ),
              SizedBox(width: context.w * 0.03),
              Expanded(
                child: expensePhotoSourceButton(
                  label: 'Gallery',
                  icon: Icons.photo_library_rounded,
                  onTap: controller.pickExpenseImageFromGallery,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.h * 0.008),
        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.sub,
              size: 16,
            ),
            SizedBox(width: context.w * 0.02),
            Expanded(
              child: AppText(
                helperText,
                fontSize: context.sp(12),
                color: AppColors.sub,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        if (controller.selectedExpenseImages.isNotEmpty) ...[
          SizedBox(height: context.h * 0.012),
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final count = controller.selectedExpenseImages.length;
                final spacing = context.w * 0.03;
                final maxWidth = constraints.maxWidth;
                final itemWidth = count == 1
                    ? maxWidth * 0.5
                    : (maxWidth - spacing) / 2;

                return Wrap(
                  alignment: WrapAlignment.center,
                  spacing: spacing,
                  runSpacing: spacing,
                  children: controller.selectedExpenseImages
                      .asMap()
                      .entries
                      .map(
                        (entry) => _buildImagePreview(
                          context: context,
                          path: entry.value,
                          index: entry.key,
                          width: itemWidth,
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget expensePhotoSourceButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.sub, size: 20),
            const SizedBox(width: 6),
            AppText(
              label,
              fontSize: 12,
              color: AppColors.sub,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview({
    required BuildContext context,
    required String path,
    required int index,
    double? width,
  }) {
    final isNetworkImage = _isNetworkImagePath(path);
    return Container(
      width: width ?? context.w * 0.4,
      padding: EdgeInsets.all(context.w * 0.02),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: context.h * 0.13,
              width: double.infinity,
              child: isNetworkImage
                  ? Image.network(
                      path,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.blueLight,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.sub,
                        ),
                      ),
                    )
                  : Image.file(
                      File(path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.blueLight,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.sub,
                        ),
                      ),
                    ),
            ),
          ),
          SizedBox(height: context.h * 0.01),
          InkWell(
            onTap: () => controller.removeExpenseImage(index),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: AppText(
                'Remove',
                fontSize: context.sp(12),
                color: AppColors.blue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isNetworkImagePath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null) return false;
    return uri.scheme == 'http' || uri.scheme == 'https';
  }

  Widget _buildDateTimeCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pickExpenseDateTime(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.016,
        ),
        decoration: BoxDecoration(
          color: AppColors.blueLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.sub,
              size: 18,
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: AppText(
                controller.formatExpenseDateTime(
                  controller.selectedExpenseDateTime.value,
                ),
                fontSize: context.sp(14),
                color: controller.selectedExpenseDateTime.value == null
                    ? AppColors.hint
                    : AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_right_rounded,
              color: AppColors.sub,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickExpenseDateTime(BuildContext context) async {
    final current = controller.selectedExpenseDateTime.value ?? DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );

    if (selectedDate == null) return;

    if (!context.mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );

    controller.setExpenseDate(selectedDate);
    if (selectedTime != null) {
      controller.setExpenseTime(selectedTime);
    }
  }

  InputDecoration _inputDecoration({
    required String hint,
    bool filled = false,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: filled,
      fillColor: filled ? AppColors.blueLight : null,
      hintStyle: TextStyle(
        color: AppColors.hint,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
