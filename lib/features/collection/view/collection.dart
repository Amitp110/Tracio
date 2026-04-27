import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/collection/controller/collection_controller.dart';
import 'package:tracivo/features/collection/model/collection_distributor.dart';
import 'package:tracivo/features/visit/model/visit_photo.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  CollectionController get controller {
    if (Get.isRegistered<CollectionController>()) {
      return Get.find<CollectionController>();
    }
    return Get.put(CollectionController(), permanent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                context.w * 0.025,
                context.h * 0.02,
                context.w * 0.025,
                context.h * 0.02,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          context,
                          icon: Icons.person_outline,
                          title: 'Select Distributor',
                          isRequired: true,
                        ),
                        SizedBox(height: context.h * 0.014),
                        _buildDistributorField(context),
                        SizedBox(height: context.h * 0.016),
                        _buildOutstandingCard(context),
                      ],
                    ),
                  ),
                  SizedBox(height: context.h * 0.02),
                  _buildSectionCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          context,
                          icon: Icons.payments_outlined,
                          title: 'Payment Entry',
                          isRequired: true,
                        ),
                        SizedBox(height: context.h * 0.014),
                        _buildFieldLabel(
                          context,
                          'Collection Amount',
                          isRequired: true,
                        ),
                        SizedBox(height: context.h * 0.01),
                        _buildPaymentAmountField(context),
                        SizedBox(height: context.h * 0.018),
                        _buildFieldLabel(
                          context,
                          'Payment Mode',
                          isRequired: true,
                        ),
                        SizedBox(height: context.h * 0.01),
                        _buildPaymentModeGrid(context),
                      ],
                    ),
                  ),
                  SizedBox(height: context.h * 0.02),
                  _buildSectionCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          context,
                          icon: Icons.edit_note_rounded,
                          title: 'Remark',
                          trailing: 'Optional',
                        ),
                        SizedBox(height: context.h * 0.012),
                        _buildRemarkField(context),
                      ],
                    ),
                  ),
                  SizedBox(height: context.h * 0.02),
                  _buildSectionCard(
                    context,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          context,
                          icon: Icons.camera_alt_outlined,
                          title: 'Transaction Photo',
                          trailing: 'Optional',
                        ),
                        SizedBox(height: context.h * 0.012),
                        _buildTransactionPhotoCard(context),
                      ],
                    ),
                  ),
                  SizedBox(height: context.h * 0.03),
                  _buildActionButtons(context),
                  SizedBox(height: context.h * 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    final distributor = controller.selectedDistributor.value;

    return SizedBox(
      height: context.h * 0.06,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDistributorSheet(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: context.w * 0.035),
          decoration: BoxDecoration(
            color: AppColors.blueLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.sub, size: 20),
              SizedBox(width: context.w * 0.02),
              Expanded(
                child: AppText(
                  distributor?.name ?? 'Search distributor...',
                  fontSize: context.sp(14),
                  color: distributor == null ? AppColors.hint : AppColors.text,
                  fontWeight: FontWeight.w600,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (distributor != null)
                IconButton(
                  onPressed: controller.clearDistributor,
                  icon: const Icon(Icons.close_rounded, color: AppColors.sub),
                )
              else
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.sub,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistributorField(BuildContext context) {
    final distributor = controller.selectedDistributor.value;
    if (distributor == null) {
      return _buildSearchSection(context);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openDistributorSheet(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.04,
          vertical: context.h * 0.015,
        ),
        decoration: BoxDecoration(
          color: AppColors.greenLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.green.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.045,
              width: context.h * 0.045,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person_outline, color: AppColors.green),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    distributor.name,
                    fontSize: context.sp(14),
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: context.h * 0.004),
                  AppText(
                    'Distributor',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            AppText(
              'Change',
              fontSize: context.sp(13),
              color: AppColors.blue,
              fontWeight: FontWeight.w700,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionTile({
    required BuildContext context,
    required CollectionDistributor distributor,
    required bool isLast,
    VoidCallback? onSelected,
  }) {
    return InkWell(
      onTap: () {
        controller.selectDistributor(distributor);
        onSelected?.call();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.w * 0.035,
          vertical: context.h * 0.014,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: context.h * 0.05,
              width: context.h * 0.05,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.blueLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.blue,
                size: 22,
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    distributor.name,
                    fontSize: context.sp(14),
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                  SizedBox(height: context.h * 0.003),
                  AppText(
                    '${distributor.addressLabel} · Outstanding: ${controller.formatAmount(distributor.outstandingAmount)}',
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
            SizedBox(width: context.w * 0.02),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.w * 0.05,
                vertical: context.h * 0.012,
              ),
              decoration: BoxDecoration(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: AppText(
                'Select',
                fontSize: context.sp(13),
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDistributorSheet(BuildContext context) async {
    final searchController = TextEditingController();
    final searchFocusNode = FocusNode();
    controller.distributorQuery.value = '';
    controller.isDistributorLocked.value = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final mediaQuery = MediaQuery.of(context);
        final topGap = context.h * 0.06;
        final usableHeight = mediaQuery.size.height - topGap;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!searchFocusNode.hasFocus) {
            searchFocusNode.requestFocus();
          }
        });
        return SafeArea(
          child: Container(
            height: usableHeight,
            width: double.infinity,
            margin: EdgeInsets.only(top: topGap),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Obx(() {
              final suggestions = controller.filteredDistributors;
              final remainingChars =
                  CollectionController.minSearchLength -
                  controller.distributorQuery.value.trim().length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Center(
                    child: AppText(
                      'Select Distributor',
                      textAlign: TextAlign.center,
                      fontSize: context.sp(16),
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.h * 0.015),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: searchController,
                      focusNode: searchFocusNode,
                      onChanged: controller.onDistributorChanged,
                      decoration: _inputDecoration(
                        hint: 'Search by name or number...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.sub,
                        ),
                        suffixIcon: searchController.text.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  controller.onDistributorChanged('');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.sub,
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: context.h * 0.015),
                  Expanded(
                    child: controller.isDistributorLoading.value
                        ? const Center(child: CircularProgressIndicator())
                        : controller.distributorQuery.value.trim().isEmpty
                        ? Center(
                            child: AppText(
                              'Search distributor to fetch outstanding amount.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : !controller.hasMinSearchQuery
                        ? Center(
                            child: AppText(
                              'Type $remainingChars more character${remainingChars > 1 ? 's' : ''} to search.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : suggestions.isEmpty
                        ? Center(
                            child: AppText(
                              'No distributor found.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: suggestions.length,
                            itemBuilder: (context, index) {
                              final distributor = suggestions[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == suggestions.length - 1
                                      ? 0
                                      : 8,
                                ),
                                child: _buildSuggestionTile(
                                  context: context,
                                  distributor: distributor,
                                  isLast: index == suggestions.length - 1,
                                  onSelected: () {
                                    searchFocusNode.unfocus();
                                    Navigator.pop(context);
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            }),
          ),
        );
      },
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
    String? trailing,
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
        if (trailing != null)
          AppText(
            trailing,
            fontSize: context.sp(12),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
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

  Widget _buildOutstandingCard(BuildContext context) {
    final distributor = controller.selectedDistributor.value;
    final hasDistributor = distributor != null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.02,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blueDark_2, AppColors.blueDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            height: context.h * 0.055,
            width: context.h * 0.055,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.currency_rupee_rounded,
              color: AppColors.white,
            ),
          ),
          SizedBox(width: context.w * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Current Outstanding',
                  fontSize: context.sp(13),
                  color: AppColors.white.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w600,
                ),
                SizedBox(height: context.h * 0.004),
                AppText(
                  hasDistributor
                      ? controller.formatAmount(distributor.outstandingAmount)
                      : '--',
                  fontSize: context.sp(18),
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.w * 0.03,
              vertical: context.h * 0.006,
            ),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: AppText(
              hasDistributor ? 'Due' : 'Pending',
              fontSize: context.sp(12),
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentAmountField(BuildContext context) {
    final hasDistributor = controller.selectedDistributor.value != null;

    return _buildTextFieldCard(
      context: context,
      child: TextField(
        controller: controller.paymentAmountController,
        enabled: hasDistributor,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: TextStyle(
          fontSize: context.sp(18),
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        onChanged: controller.onPaymentAmountChanged,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
        ],
        decoration: _inputDecoration(
          hint: hasDistributor ? 'Enter amount' : 'Select distributor first',
          prefixIcon: const Icon(
            Icons.currency_rupee_rounded,
            color: AppColors.sub,
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentModeGrid(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - context.w * 0.03) / 2;
        return Wrap(
          spacing: context.w * 0.03,
          runSpacing: context.h * 0.012,
          children: controller.paymentModes.map((mode) {
            final isSelected = controller.selectedPaymentMode.value == mode;
            final displayLabel = _paymentLabel(mode);
            return SizedBox(
              width: tileWidth,
              child: _buildPaymentModeTile(
                context: context,
                label: displayLabel,
                icon: _paymentIcon(mode),
                isSelected: isSelected,
                onTap: () => controller.selectPaymentMode(mode),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPaymentModeTile({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        height: context.h * 0.065,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: context.w * 0.025,
            vertical: context.h * 0.01,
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
            crossAxisAlignment: CrossAxisAlignment.center,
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
                  maxLines: label.contains('Bank Transfer') ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                height: context.h * 0.024,
                width: context.h * 0.024,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.blue : AppColors.border,
                    width: 1.4,
                  ),
                ),
                child: isSelected
                    ? const Center(
                        child: Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: AppColors.blue,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _paymentIcon(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('cash')) return Icons.payments_outlined;
    if (normalized.contains('cheque')) return Icons.credit_card_outlined;
    if (normalized.contains('upi') || normalized.contains('qr')) {
      return Icons.phone_android;
    }
    return Icons.account_balance_outlined;
  }

  String _paymentLabel(String label) {
    final normalized = label.toLowerCase();
    if (normalized.contains('digital')) return 'UPI / QR';
    return label;
  }

  Widget _buildRemarkField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextFieldCard(
          context: context,
          child: TextField(
            controller: controller.remarkController,
            maxLength: CollectionController.remarkLimit,
            maxLines: 3,
            onChanged: controller.onRemarkChanged,
            decoration: _inputDecoration(
              hint: 'Add a note about this payment...',
              counterText: '',
            ),
          ),
        ),
        SizedBox(height: context.h * 0.008),
        Align(
          alignment: Alignment.centerRight,
          child: AppText(
            '${controller.remarkCount.value}/${CollectionController.remarkLimit}',
            fontSize: context.sp(12),
            color: AppColors.sub,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: context.h * 0.065,
            child: OutlinedButton(
              onPressed: () {
                FocusScope.of(context).unfocus();
                controller.resetCollectionForm();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AppText(
                'Cancel',
                fontSize: context.sp(14),
                color: AppColors.sub,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(width: context.w * 0.03),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: context.h * 0.065,
            child: ElevatedButton(
              onPressed: controller.canSubmit && !controller.isSubmitting.value
                  ? controller.submitCollection
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                disabledBackgroundColor: AppColors.blue.withValues(alpha: 0.4),
                disabledForegroundColor: AppColors.white.withValues(alpha: 0.8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: controller.isSubmitting.value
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
                        const Icon(Icons.check_rounded, color: AppColors.white),
                        SizedBox(width: context.w * 0.02),
                        AppText(
                          'Submit Collection',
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

  Widget _buildTransactionPhotoCard(BuildContext context) {
    final selectedPhoto = controller.selectedTransactionPhoto.value;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _PhotoSourceButton(
                label: 'Camera',
                icon: Icons.photo_camera_rounded,
                onTap: controller.addPhotoFromCamera,
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: _PhotoSourceButton(
                label: 'Gallery',
                icon: Icons.photo_library_rounded,
                onTap: controller.addPhotoFromGallery,
              ),
            ),
          ],
        ),
        if (selectedPhoto != null) ...[
          SizedBox(height: context.h * 0.015),
          Align(
            alignment: Alignment.centerLeft,
            child: AppText(
              'Selected Photo',
              fontSize: context.sp(13),
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.h * 0.01),
          _PhotoPreviewCard(
            photo: selectedPhoto,
            onRemove: controller.clearPhoto,
          ),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? counterText,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.blueLight,
      hintStyle: TextStyle(
        color: AppColors.hint,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counterText: counterText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      disabledBorder: OutlineInputBorder(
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

class _PhotoSourceButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _PhotoSourceButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: AppColors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      icon: Icon(icon, size: context.sp(18), color: AppColors.sub),
      label: AppText(
        label,
        fontSize: context.sp(13),
        color: AppColors.sub,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PhotoPreviewCard extends StatelessWidget {
  final VisitPhoto photo;
  final VoidCallback onRemove;

  const _PhotoPreviewCard({required this.photo, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.w * 0.38,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: InkWell(
              onTap: onRemove,
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.sub,
                size: 18,
              ),
            ),
          ),
          SizedBox(height: context.h * 0.006),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(photo.imagePath),
              height: context.h * 0.13,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: context.h * 0.13,
                width: double.infinity,
                color: AppColors.blueLight,
                alignment: Alignment.center,
                child: Icon(
                  photo.icon,
                  size: context.sp(34),
                  color: AppColors.sub,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
