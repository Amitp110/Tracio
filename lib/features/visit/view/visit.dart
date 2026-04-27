import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/visit/controller/visit_controller.dart';
import 'package:tracivo/features/visit/model/visit_contact.dart';
import 'package:tracivo/features/visit/model/visit_photo.dart';
import 'package:tracivo/features/visit/view/add_new_profile.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class VisitScreen extends StatefulWidget {
  const VisitScreen({super.key});

  @override
  State<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends State<VisitScreen> {
  VisitController get visitController {
    if (Get.isRegistered<VisitController>()) {
      return Get.find<VisitController>();
    }
    return Get.put(VisitController(), permanent: true);
  }

  @override
  void initState() {
    super.initState();
    visitController.getVisitTypes();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Stack(
        children: [
          Column(
            children: [
              _buildStepper(context),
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
                              icon: Icons.person_outline_rounded,
                              title: 'Visit For',
                              isRequired: true,
                            ),
                            SizedBox(height: context.h * 0.018),
                            _buildFieldLabel(context, 'Category'),
                            SizedBox(height: context.h * 0.01),
                            _buildDropdownCard(
                              context: context,
                              child: DropdownButtonFormField<String>(
                                initialValue:
                                    visitController.selectedVisitFor.value,
                                isExpanded: true,
                                borderRadius: BorderRadius.circular(16),
                                decoration: _inputDecoration(
                                  hint: 'Select visit for',
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.blue,
                                ),
                                dropdownColor: AppColors.white,
                                items: visitController.visitForOptions
                                    .map(
                                      (option) => DropdownMenuItem<String>(
                                        value: option,
                                        child: AppText(
                                          option,
                                          fontSize: context.sp(14),
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: visitController.selectVisitFor,
                              ),
                            ),
                            SizedBox(height: context.h * 0.016),
                            _buildFieldLabel(context, 'Visit To'),
                            SizedBox(height: context.h * 0.01),
                            _buildVisitToSection(context),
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
                              icon: Icons.category_outlined,
                              title: 'Visit Type',
                              isRequired: true,
                            ),
                            SizedBox(height: context.h * 0.014),
                            _buildVisitTypeChips(context),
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
                              title: 'Visit Notes',
                            ),
                            SizedBox(height: context.h * 0.014),
                            _buildNotesCard(context),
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
                              title: 'Visit Photos',
                              trailing: 'Optional',
                            ),
                            SizedBox(height: context.h * 0.014),
                            _buildPhotosCard(context),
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
                              icon: Icons.calendar_month_outlined,
                              title: 'Next Follow Up',
                              trailing: 'Optional',
                            ),
                            SizedBox(height: context.h * 0.014),
                            _buildFollowUpCard(context),
                          ],
                        ),
                      ),
                      SizedBox(height: context.h * 0.025),
                      _buildActionButtons(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (visitController.isVisitTypesLoading.value)
            Positioned.fill(
              child: Container(
                color: AppColors.white,
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          if (!visitController.isVisitTypesLoading.value &&
              visitController.visitTypeOptions.isEmpty)
            Positioned.fill(
              child: Container(
                color: AppColors.white,
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: context.w * 0.12),
                child: AppText(
                  'Visit types are unavailable right now. Please try after sometime.',
                  fontSize: context.sp(14),
                  color: AppColors.sub,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStepper(BuildContext context) {
    final whoDone = true;
    final detailsDone =
        visitController.selectedVisitToId.value != null &&
        visitController.isVisitToLocked.value &&
        visitController.selectedVisitType.value != null &&
        visitController.notesCount.value > 0;
    final photosDone = visitController.selectedVisitPhoto.value != null;
    final followDone = visitController.nextFollowUpDate.value != null;

    final activeIndex = !detailsDone
        ? 1
        : !photosDone
        ? 2
        : 3;

    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(
        horizontal: context.w * 0.04,
        vertical: context.h * 0.01,
      ),
      child: Center(
        child: SizedBox(
          width: context.w * 0.9,
          child: Row(
            children: [
              _buildStepNode(
                context,
                label: 'Who',
                isActive: activeIndex == 0,
                isDone: whoDone,
              ),
              _buildStepLine(context, isDone: whoDone),
              _buildStepNode(
                context,
                label: 'Details',
                isActive: activeIndex == 1,
                isDone: detailsDone,
                step: '2',
              ),
              _buildStepLine(context, isDone: detailsDone),
              _buildStepNode(
                context,
                label: 'Photos',
                isActive: activeIndex == 2,
                isDone: photosDone,
                step: '3',
              ),
              _buildStepLine(context, isDone: photosDone),
              _buildStepNode(
                context,
                label: 'Follow Up',
                isActive: activeIndex == 3,
                isDone: followDone,
                step: '4',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepNode(
    BuildContext context, {
    required String label,
    required bool isActive,
    required bool isDone,
    String? step,
  }) {
    final circleColor = isDone
        ? AppColors.green
        : isActive
        ? AppColors.blue
        : AppColors.white;
    final borderColor = isDone || isActive
        ? AppColors.transparent
        : AppColors.border;
    final labelColor = isDone
        ? AppColors.green
        : isActive
        ? AppColors.blue
        : AppColors.sub;

    return Column(
      children: [
        Container(
          height: context.h * 0.04,
          width: context.h * 0.04,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: isDone
              ? const Icon(
                  Icons.check_rounded,
                  color: AppColors.white,
                  size: 18,
                )
              : AppText(
                  step ?? '',
                  fontSize: context.sp(12),
                  color: isActive ? AppColors.white : AppColors.sub,
                  fontWeight: FontWeight.w700,
                ),
        ),
        SizedBox(height: context.h * 0.006),
        AppText(
          label,
          fontSize: context.sp(11),
          color: labelColor,
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepLine(BuildContext context, {bool isDone = false}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: EdgeInsets.only(bottom: context.h * 0.02),
        color: isDone ? AppColors.green : AppColors.border,
      ),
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

  Widget _buildFieldLabel(BuildContext context, String label) {
    return Row(
      children: [
        AppText(
          label,
          fontSize: context.sp(13),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
        AppText(
          ' *',
          fontSize: context.sp(13),
          color: AppColors.red,
          fontWeight: FontWeight.w600,
        ),
      ],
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

  Widget _buildVisitToSection(BuildContext context) {
    final hasVisitFor = visitController.selectedVisitFor.value != null;
    final visitForLabel = visitController.selectedVisitFor.value ?? '';
    final hasResults = visitController.visitToResults.isNotEmpty;
    final selectedName = visitController.visitToController.text.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = math.min(
          constraints.maxWidth * 0.32,
          context.w * 0.28,
        );

        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: context.h * 0.058,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    if (!hasVisitFor) {
                      visitController.addNewVisitTo();
                      return;
                    }
                    _openVisitToSheet(context, visitForLabel);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: context.w * 0.04),
                    decoration: BoxDecoration(
                      color: AppColors.blueLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: AppColors.sub,
                          size: 20,
                        ),
                        SizedBox(width: context.w * 0.014),
                        Expanded(
                          child: AppText(
                            selectedName.isEmpty
                                ? 'Search by Name, Number, City, Village'
                                : selectedName,
                            fontSize: context.sp(13),
                            color: selectedName.isEmpty
                                ? AppColors.hint
                                : AppColors.text,
                            fontWeight: FontWeight.w600,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (selectedName.isNotEmpty)
                          IconButton(
                            onPressed: visitController.clearVisitTo,
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.sub,
                            ),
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
              ),
            ),
            SizedBox(width: context.w * 0.015),
            SizedBox(
              width: buttonWidth,
              height: context.h * 0.06,
              child: ElevatedButton(
                onPressed: () {
                  if (!hasVisitFor) {
                    visitController.addNewVisitTo();
                    return;
                  }
                  if (hasResults) return;
                  _openAddNewProfile(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  disabledBackgroundColor: AppColors.blue,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: context.w * 0.015),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_rounded, color: AppColors.white),
                    SizedBox(width: context.w * 0.007),
                    AppText(
                      'Add New',
                      fontSize: context.sp(13),
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVisitTypeChips(BuildContext context) {
    if (visitController.isVisitTypesLoading.value) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: context.h * 0.02),
        alignment: Alignment.center,
        child: AppText(
          'Loading visit types...',
          fontSize: context.sp(13),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (visitController.visitTypeOptions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: context.h * 0.02),
        alignment: Alignment.center,
        child: AppText(
          'No visit types found.',
          fontSize: context.sp(13),
          color: AppColors.sub,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return Wrap(
      spacing: context.w * 0.03,
      runSpacing: context.h * 0.012,
      children: visitController.visitTypeOptions.map((option) {
        final isSelected =
            visitController.selectedVisitType.value == option.name;

        return InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => visitController.selectVisitType(option.name),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.w * 0.05,
              vertical: context.h * 0.012,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.blueLight : AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected ? AppColors.blue : AppColors.border,
                width: 1.2,
              ),
            ),
            child: AppText(
              option.name,
              fontSize: context.sp(13),
              color: isSelected ? AppColors.blue : AppColors.sub,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _openVisitToSheet(
    BuildContext context,
    String visitForLabel,
  ) async {
    final searchController = TextEditingController();
    visitController.visitToQuery.value = '';
    visitController.isVisitToLocked.value = false;
    visitController.visitToResults.clear();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) {
        final mediaQuery = MediaQuery.of(sheetContext);
        final topGap = context.h * 0.06;
        final usableHeight = mediaQuery.size.height - topGap;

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
              final results = visitController.visitToResults;
              final remainingChars =
                  VisitController.minSearchLength -
                  visitController.visitToQuery.value.trim().length;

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
                      'Select $visitForLabel',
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
                      autofocus: true,
                      controller: searchController,
                      onChanged: visitController.onVisitToSearchOption,
                      decoration: _inputDecoration(
                        hint: 'Search by name or number...',
                        hintStyle: TextStyle(
                          color: AppColors.hint,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.sub,
                        ),
                        suffixIcon: searchController.text.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  searchController.clear();
                                  visitController.onVisitToSearchOption('');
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
                    child: visitController.isVisitToLoading.value
                        ? const Center(child: CircularProgressIndicator())
                        : visitController.visitToQuery.value.trim().isEmpty
                        ? Center(
                            child: AppText(
                              'Search $visitForLabel to continue.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : !visitController.hasMinSearchQuery
                        ? Center(
                            child: AppText(
                              'Type $remainingChars more character${remainingChars > 1 ? 's' : ''} to search.',
                              fontSize: context.sp(13),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : results.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AppText(
                                  'The $visitForLabel not found',
                                  fontSize: context.sp(13),
                                  color: AppColors.sub,
                                  fontWeight: FontWeight.w600,
                                ),
                                SizedBox(height: context.h * 0.006),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(sheetContext);
                                    _openAddNewProfile(context);
                                  },
                                  child: AppText(
                                    'Add this $visitForLabel',
                                    fontSize: context.sp(13),
                                    color: AppColors.blue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: results.length,
                            itemBuilder: (context, index) {
                              final item = results[index];
                              final locationParts = [
                                if (item.cityName != null &&
                                    item.cityName!.isNotEmpty)
                                  item.cityName!,
                                if (item.villageName != null &&
                                    item.villageName!.isNotEmpty)
                                  item.villageName!,
                              ];

                              return Container(
                                margin: EdgeInsets.only(
                                  bottom: index == results.length - 1 ? 0 : 8,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    visitController.selectVisitToResult(item);
                                    Navigator.pop(sheetContext);
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.w * 0.035,
                                      vertical: context.h * 0.014,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          height: context.h * 0.05,
                                          width: context.h * 0.05,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: AppColors.blueLight,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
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
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AppText(
                                                item.displayName,
                                                fontSize: context.sp(14),
                                                color: AppColors.text,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              SizedBox(
                                                height: context.h * 0.004,
                                              ),
                                              AppText(
                                                _buildVisitToSubtitle(
                                                  address: locationParts.isEmpty
                                                      ? 'Address unavailable'
                                                      : locationParts.join(
                                                          ', ',
                                                        ),
                                                  contactNo: item.contactNo,
                                                ),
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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

  Future<void> _openAddNewProfile(BuildContext context) async {
    final visitFor = visitController.selectedVisitFor.value;

    if (visitFor == null) {
      visitController.addNewVisitTo();
      return;
    }

    visitController.prepareAddNewVisitProfile();

    final createdContact = await Get.to<VisitContact>(
      () => const AddNewProfileScreen(),
    );

    if (createdContact == null) return;

    visitController.selectVisitTo(createdContact);
  }

  String _buildVisitToSubtitle({required String address, String? contactNo}) {
    final contact = contactNo?.trim();
    if (contact != null && contact.isNotEmpty) {
      return '$address • $contact';
    }
    return address;
  }

  Widget _buildNotesCard(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: visitController.notesController,
            maxLength: VisitController.notesLimit,
            maxLines: 4,
            onChanged: visitController.onNotesChanged,
            decoration: _inputDecoration(
              hint: 'What happened during this visit? Any key points...',
              counterText: '',
            ),
          ),
          SizedBox(height: context.h * 0.008),
          Align(
            alignment: Alignment.centerRight,
            child: AppText(
              '${visitController.notesCount.value}/${VisitController.notesLimit}',
              fontSize: context.sp(12),
              color: AppColors.sub,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosCard(BuildContext context) {
    final selectedPhoto = visitController.selectedVisitPhoto.value;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _PhotoSourceButton(
                label: 'Camera',
                icon: Icons.photo_camera_rounded,
                onTap: () => visitController.addPhotoFromCamera(),
              ),
            ),
            SizedBox(width: context.w * 0.03),
            Expanded(
              child: _PhotoSourceButton(
                label: 'Gallery',
                icon: Icons.photo_library_rounded,
                onTap: () => visitController.addPhotoFromGallery(),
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
            onRemove: visitController.clearPhoto,
          ),
        ],
      ],
    );
  }

  Widget _buildFollowUpCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pickFollowUpDate(context),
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
                visitController.formatFollowUpDate(
                  visitController.nextFollowUpDate.value,
                ),
                fontSize: context.sp(14),
                color: visitController.nextFollowUpDate.value == null
                    ? AppColors.hint
                    : AppColors.text,
                fontWeight: FontWeight.w500,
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

  Future<void> _pickFollowUpDate(BuildContext context) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: visitController.nextFollowUpDate.value ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );

    if (selected != null) {
      visitController.setFollowUpDate(selected);
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: context.h * 0.065,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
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
              onPressed:
                  visitController.canSubmit &&
                      !visitController.isSubmitting.value
                  ? visitController.submitVisit
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.blue,
                disabledBackgroundColor: AppColors.blue,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: visitController.isSubmitting.value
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
                          'Submit Visit',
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

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? counterText,
    TextStyle? hintStyle,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle:
          hintStyle ??
          TextStyle(color: AppColors.hint, fontWeight: FontWeight.w500),
      counterStyle: const TextStyle(
        color: AppColors.sub,
        fontWeight: FontWeight.w500,
      ),
      counterText: counterText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.blueLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.2),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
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
