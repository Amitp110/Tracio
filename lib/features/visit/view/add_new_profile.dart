import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/visit/controller/visit_controller.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/widgets/app_text.dart';

class AddNewProfileScreen extends StatefulWidget {
  const AddNewProfileScreen({super.key});

  @override
  State<AddNewProfileScreen> createState() => _AddNewProfileScreenState();
}

class _AddNewProfileScreenState extends State<AddNewProfileScreen> {
  VisitController get visitController => Get.find<VisitController>();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _stateKey = GlobalKey();
  final GlobalKey _districtKey = GlobalKey();
  final GlobalKey _cityKey = GlobalKey();
  final GlobalKey _villageKey = GlobalKey();
  final GlobalKey _landmarkKey = GlobalKey();
  final GlobalKey _pincodeKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    visitController.getState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    await Future.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final context = key.currentContext;
      if (context == null) return;
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.15,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final visitFor = visitController.selectedVisitFor.value ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            left: context.w * 0.025,
            top: context.h * 0.015,
            right: context.w * 0.025,
            bottom: context.h * 0.015,
          ),
          child: SizedBox(
            width: context.w * 0.9,
            child: _buildActionButtons(context, visitFor),
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (visitController.isAddressLoading.value &&
              visitController.states.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return Column(
            children: [
              _buildHeader(context, visitFor),
              _buildStepper(context),
              if (visitController.isAddressLoading.value)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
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
                                title: 'Basic Information',
                                subtitle: 'Fields marked * are required',
                              ),
                              SizedBox(height: context.h * 0.018),
                              _buildFieldLabel(
                                context,
                                'Full Name',
                                isRequired: true,
                              ),
                              SizedBox(height: context.h * 0.01),
                              _buildTextFieldCard(
                                context: context,
                                child: TextField(
                                  controller:
                                      visitController.newProfileNameController,
                                  textCapitalization: TextCapitalization.words,
                                  onChanged:
                                      visitController.onNewProfileTextChanged,
                                  decoration: _inputDecoration(
                                    hint: 'Enter full name',
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                      color: AppColors.sub,
                                    ),
                                  ),
                                ),
                              ),
                              if (visitController.isAddProfileDistributor) ...[
                                SizedBox(height: context.h * 0.018),
                                _buildFieldLabel(
                                  context,
                                  'Company Name',
                                  isRequired: true,
                                ),
                                SizedBox(height: context.h * 0.01),
                                _buildTextFieldCard(
                                  context: context,
                                  child: TextField(
                                    controller: visitController
                                        .newProfileCompanyNameController,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    onChanged:
                                        visitController.onNewProfileTextChanged,
                                    decoration: _inputDecoration(
                                      hint: 'Enter company name',
                                      prefixIcon: const Icon(
                                        Icons.business_outlined,
                                        color: AppColors.sub,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: context.h * 0.018),
                              _buildFieldLabel(
                                context,
                                'Date of Birth',
                                isRequired: true,
                              ),
                              SizedBox(height: context.h * 0.01),
                              _buildDateCard(context),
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
                                icon: Icons.call_outlined,
                                title: 'Contact Details',
                                subtitle: 'Primary number is required',
                              ),
                              SizedBox(height: context.h * 0.018),
                              _buildFieldLabel(
                                context,
                                'Mobile Number',
                                isRequired: true,
                              ),
                              SizedBox(height: context.h * 0.01),
                              _buildTextFieldCard(
                                context: context,
                                child: TextField(
                                  controller: visitController
                                      .newProfileContactNumberController,
                                  keyboardType: TextInputType.phone,
                                  maxLength: 10,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  onChanged:
                                      visitController.onNewProfileTextChanged,
                                  decoration: _inputDecoration(
                                    hint: '10-digit mobile number',
                                    counterText: '',
                                    prefixIcon: const Icon(
                                      Icons.call_outlined,
                                      color: AppColors.sub,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: context.h * 0.018),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'Alt. Number',
                                          isOptional: true,
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        _buildTextFieldCard(
                                          context: context,
                                          child: TextField(
                                            controller: visitController
                                                .newProfileAlternateContactNumberController,
                                            keyboardType: TextInputType.phone,
                                            maxLength: 10,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            onChanged: visitController
                                                .onNewProfileTextChanged,
                                            decoration: _inputDecoration(
                                              hint: 'Alternate no.',
                                              counterText: '',
                                              prefixIcon: const Icon(
                                                Icons.phone_in_talk_outlined,
                                                color: AppColors.sub,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: context.w * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'Email ID',
                                          isOptional: true,
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        _buildTextFieldCard(
                                          context: context,
                                          child: TextField(
                                            controller: visitController
                                                .newProfileEmailController,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.deny(
                                                RegExp(r'\s'),
                                              ),
                                            ],
                                            onChanged: visitController
                                                .onNewProfileTextChanged,
                                            decoration: _inputDecoration(
                                              hint: 'Email address',
                                              prefixIcon: const Icon(
                                                Icons.mail_outline_rounded,
                                                color: AppColors.sub,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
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
                                icon: Icons.add_location_alt_outlined,
                                title: 'Address',
                                subtitle: 'Select State first to unlock others',
                              ),
                              SizedBox(height: context.h * 0.018),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'State',
                                          isRequired: true,
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _stateKey,
                                          child: _buildSearchDropdown(
                                            context: context,
                                            title: 'Select',
                                            isEnabled: true,
                                            searchController: visitController
                                                .stateSearchController,
                                            onQueryChanged: visitController
                                                .onStateQueryChanged,
                                            onClearQuery: () {
                                              visitController
                                                  .stateSearchController
                                                  .clear();
                                              visitController
                                                  .onStateQueryChanged('');
                                            },
                                            itemsBuilder: () => visitController
                                                .states
                                                .map(
                                                  (state) => _DropdownItem(
                                                    id: state.id,
                                                    label: state.stateName,
                                                  ),
                                                )
                                                .toList(),
                                            filteredItemsBuilder: () =>
                                                visitController.filteredStates
                                                    .map(
                                                      (state) => _DropdownItem(
                                                        id: state.id,
                                                        label: state.stateName,
                                                      ),
                                                    )
                                                    .toList(),
                                            selectedId: visitController
                                                .newProfileState
                                                .value,
                                            onSelected: (value) async {
                                              visitController
                                                  .setNewProfileState(value);
                                              await _scrollToKey(_districtKey);
                                            },
                                            leadingIcon:
                                                Icons.location_on_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: context.w * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'District',
                                          isRequired: true,
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _districtKey,
                                          child: _buildSearchDropdown(
                                            context: context,
                                            title: 'Select',
                                            isEnabled: visitController
                                                .canSelectDistrict,
                                            searchController: visitController
                                                .districtSearchController,
                                            onQueryChanged: visitController
                                                .onDistrictQueryChanged,
                                            onClearQuery: () {
                                              visitController
                                                  .districtSearchController
                                                  .clear();
                                              visitController
                                                  .onDistrictQueryChanged('');
                                            },
                                            itemsBuilder: () => visitController
                                                .districts
                                                .map(
                                                  (district) => _DropdownItem(
                                                    id: district.id,
                                                    label: district.name,
                                                  ),
                                                )
                                                .toList(),
                                            filteredItemsBuilder: () =>
                                                visitController
                                                    .filteredDistricts
                                                    .map(
                                                      (district) =>
                                                          _DropdownItem(
                                                            id: district.id,
                                                            label:
                                                                district.name,
                                                          ),
                                                    )
                                                    .toList(),
                                            selectedId: visitController
                                                .newProfileDistrict
                                                .value,
                                            onSelected: (value) async {
                                              visitController
                                                  .setNewProfileDistrict(value);
                                              await _scrollToKey(_cityKey);
                                            },
                                            leadingIcon: Icons.home_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: context.h * 0.018),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'City / Taluka',
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _cityKey,
                                          child: _buildSearchDropdown(
                                            context: context,
                                            title: 'Select',
                                            isEnabled:
                                                visitController.canSelectCity,
                                            searchController: visitController
                                                .citySearchController,
                                            onQueryChanged: visitController
                                                .onCityQueryChanged,
                                            onClearQuery: () {
                                              visitController
                                                  .citySearchController
                                                  .clear();
                                              visitController
                                                  .onCityQueryChanged('');
                                            },
                                            itemsBuilder: () => visitController
                                                .tehsils
                                                .map(
                                                  (city) => _DropdownItem(
                                                    id: city.id,
                                                    label: city.name,
                                                  ),
                                                )
                                                .toList(),
                                            filteredItemsBuilder: () =>
                                                visitController.filteredCities
                                                    .map(
                                                      (city) => _DropdownItem(
                                                        id: city.id,
                                                        label: city.name,
                                                      ),
                                                    )
                                                    .toList(),
                                            selectedId: visitController
                                                .newProfileCity
                                                .value,
                                            onSelected: (value) async {
                                              visitController.setNewProfileCity(
                                                value,
                                              );
                                              await _scrollToKey(_villageKey);
                                            },
                                            leadingIcon:
                                                Icons.business_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: context.w * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(context, 'Village'),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _villageKey,
                                          child: _buildSearchDropdown(
                                            context: context,
                                            title: 'Select',
                                            isEnabled: visitController
                                                .canSelectVillage,
                                            searchController: visitController
                                                .villageSearchController,
                                            onQueryChanged: visitController
                                                .onVillageQueryChanged,
                                            onClearQuery: () {
                                              visitController
                                                  .villageSearchController
                                                  .clear();
                                              visitController
                                                  .onVillageQueryChanged('');
                                            },
                                            itemsBuilder: () => visitController
                                                .villages
                                                .map(
                                                  (village) => _DropdownItem(
                                                    id: village.id,
                                                    label: village.name,
                                                  ),
                                                )
                                                .toList(),
                                            filteredItemsBuilder: () =>
                                                visitController.filteredVillages
                                                    .map(
                                                      (village) =>
                                                          _DropdownItem(
                                                            id: village.id,
                                                            label: village.name,
                                                          ),
                                                    )
                                                    .toList(),
                                            selectedId: visitController
                                                .newProfileVillage
                                                .value,
                                            onSelected: (value) async {
                                              visitController
                                                  .setNewProfileVillage(value);
                                              await _scrollToKey(_landmarkKey);
                                            },
                                            leadingIcon:
                                                Icons.home_work_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: context.h * 0.018),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(context, 'Landmark'),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _landmarkKey,
                                          child: _buildTextFieldCard(
                                            context: context,
                                            child: TextField(
                                              controller: visitController
                                                  .newProfileLandmarkController,
                                              textCapitalization:
                                                  TextCapitalization.words,
                                              enabled: visitController
                                                  .canEditAddressFields,
                                              onChanged: visitController
                                                  .onNewProfileTextChanged,
                                              decoration: _inputDecoration(
                                                hint: 'Near temple, school',
                                                prefixIcon: const Icon(
                                                  Icons.near_me_outlined,
                                                  color: AppColors.sub,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: context.w * 0.03),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildFieldLabel(
                                          context,
                                          'Pincode',
                                          isRequired: true,
                                        ),
                                        SizedBox(height: context.h * 0.01),
                                        KeyedSubtree(
                                          key: _pincodeKey,
                                          child: _buildTextFieldCard(
                                            context: context,
                                            child: TextField(
                                              controller: visitController
                                                  .newProfilePincodeController,
                                              keyboardType:
                                                  TextInputType.number,
                                              maxLength: 6,
                                              enabled: visitController
                                                  .canEditAddressFields,
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                              ],
                                              onChanged: visitController
                                                  .onNewProfileTextChanged,
                                              decoration: _inputDecoration(
                                                hint: '6-digit PIN',
                                                counterText: '',
                                                prefixIcon: const Icon(
                                                  Icons.location_on_outlined,
                                                  color: AppColors.sub,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String visitFor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        context.w * 0.025,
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
                'Add New $visitFor',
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

  Widget _buildStepper(BuildContext context) {
    final _ = visitController.newProfileFormTick.value;
    final name = visitController.newProfileNameController.text.trim();
    final company = visitController.newProfileCompanyNameController.text.trim();
    final contact = visitController.newProfileContactNumberController.text
        .trim();
    final landmark = visitController.newProfileLandmarkController.text.trim();
    final pincode = visitController.newProfilePincodeController.text.trim();
    final dob = visitController.newProfileDob.value;

    final basicDone =
        name.isNotEmpty &&
        dob != null &&
        (!visitController.isAddProfileDistributor || company.isNotEmpty);
    final contactDone = contact.length >= 10;
    final addressDone =
        visitController.newProfileState.value != null &&
        visitController.newProfileDistrict.value != null &&
        visitController.newProfileCity.value != null &&
        visitController.newProfileVillage.value != null &&
        landmark.isNotEmpty &&
        pincode.length >= 6;

    final activeIndex = !basicDone
        ? 0
        : !contactDone
        ? 1
        : !addressDone
        ? 2
        : 3;

    return Padding(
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
                label: 'Basic Info',
                isActive: activeIndex == 0,
                isDone: basicDone,
                step: '1',
              ),
              _buildStepLine(context, isDone: basicDone),
              _buildStepNode(
                context,
                label: 'Contact',
                isActive: activeIndex == 1,
                isDone: contactDone,
                step: '2',
              ),
              _buildStepLine(context, isDone: contactDone),
              _buildStepNode(
                context,
                label: 'Address',
                isActive: activeIndex == 2,
                isDone: addressDone,
                step: '3',
              ),
              _buildStepLine(context, isDone: addressDone),
              _buildStepNode(
                context,
                label: 'Done',
                isActive: activeIndex == 3,
                isDone: basicDone && contactDone && addressDone,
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
    String? step,
    bool isActive = false,
    bool isDone = false,
  }) {
    return Column(
      children: [
        Container(
          height: context.h * 0.04,
          width: context.h * 0.04,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.green
                : isActive
                ? AppColors.blue
                : AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone || isActive
                  ? AppColors.transparent
                  : AppColors.border,
              width: 1.4,
            ),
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
          color: isDone
              ? AppColors.green
              : isActive
              ? AppColors.blue
              : AppColors.sub,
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
    String? subtitle,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                title,
                fontSize: context.sp(15),
                color: AppColors.text,
                fontWeight: FontWeight.w700,
              ),
              if (subtitle != null)
                Padding(
                  padding: EdgeInsets.only(top: context.h * 0.004),
                  child: AppText(
                    subtitle,
                    fontSize: context.sp(12),
                    color: AppColors.sub,
                    fontWeight: FontWeight.w500,
                  ),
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
    bool isOptional = false,
  }) {
    return Row(
      children: [
        Flexible(
          child: AppText(
            label,
            fontSize: context.sp(13),
            color: AppColors.sub,
            fontWeight: FontWeight.w600,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isRequired)
          AppText(
            ' *',
            fontSize: context.sp(13),
            color: AppColors.red,
            fontWeight: FontWeight.w600,
          ),
        if (isOptional) ...[
          SizedBox(width: context.w * 0.02),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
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
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, String visitFor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
            child: Obx(() {
              return ElevatedButton(
                onPressed: visitController.isSubmitting.value
                    ? null
                    : () => visitController.submitNewLedger(),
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
                          const Icon(
                            Icons.check_rounded,
                            color: AppColors.white,
                          ),
                          SizedBox(width: context.w * 0.02),
                          AppText(
                            'Save $visitFor',
                            fontSize: context.sp(15),
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
              );
            }),
          ),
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

  Widget _buildSearchDropdown({
    required BuildContext context,
    required String title,
    required bool isEnabled,
    required TextEditingController searchController,
    required ValueChanged<String> onQueryChanged,
    required VoidCallback onClearQuery,
    required List<_DropdownItem> Function() itemsBuilder,
    required List<_DropdownItem> Function() filteredItemsBuilder,
    required String? selectedId,
    required ValueChanged<String?> onSelected,
    IconData? leadingIcon,
  }) {
    final items = itemsBuilder();
    final selectedLabel = _findLabel(items, selectedId);

    return InkWell(
      onTap: isEnabled
          ? () => _openSelectionSheet(
              context: context,
              title: title,
              searchController: searchController,
              onQueryChanged: onQueryChanged,
              onClearQuery: onClearQuery,
              filteredItemsBuilder: filteredItemsBuilder,
              selectedId: selectedId,
              onSelected: onSelected,
            )
          : null,
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: isEnabled ? 1 : 0.5,
        child: _buildDropdownCard(
          context: context,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, color: AppColors.sub, size: 18),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: AppText(
                    selectedLabel ?? title,
                    fontSize: context.sp(14),
                    color: selectedLabel == null
                        ? AppColors.hint
                        : AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.sub,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _findLabel(List<_DropdownItem> items, String? selectedId) {
    if (selectedId == null) return null;
    for (final item in items) {
      if (item.id == selectedId) return item.label;
    }
    return null;
  }

  Future<void> _openSelectionSheet({
    required BuildContext context,
    required String title,
    required TextEditingController searchController,
    required ValueChanged<String> onQueryChanged,
    required VoidCallback onClearQuery,
    required List<_DropdownItem> Function() filteredItemsBuilder,
    required String? selectedId,
    required ValueChanged<String?> onSelected,
  }) async {
    searchController.clear();
    onQueryChanged('');
    final focusNode = FocusNode();
    bool didRequestFocus = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        if (!didRequestFocus) {
          didRequestFocus = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (focusNode.canRequestFocus) {
              FocusScope.of(context).requestFocus(focusNode);
            }
          });
        }
        final mediaQuery = MediaQuery.of(context);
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
              final items = filteredItemsBuilder();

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
                      title,
                      textAlign: TextAlign.center,
                      fontSize: context.sp(16),
                      color: AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// Search TextField
                  _buildTextFieldCard(
                    context: context,
                    child: TextField(
                      controller: searchController,
                      focusNode: focusNode,
                      autofocus: true,
                      onChanged: onQueryChanged,
                      decoration: _inputDecoration(
                        hint: 'Search',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.sub,
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: onClearQuery,
                                icon: const Icon(
                                  Icons.close,
                                  color: AppColors.sub,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: AppText(
                              'No results found',
                              fontSize: context.sp(14),
                              color: AppColors.sub,
                              fontWeight: FontWeight.w500,
                            ),
                          )
                        : ListView.separated(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final isSelected = item.id == selectedId;
                              return InkWell(
                                onTap: () async {
                                  Navigator.pop(context);
                                  await Future.delayed(
                                    const Duration(milliseconds: 80),
                                  );
                                  onSelected(item.id);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: AppText(
                                          item.label,
                                          fontSize: context.sp(14),
                                          color: AppColors.text,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          color: AppColors.blue,
                                          size: 18,
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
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

  Widget _buildDateCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _pickDob(context),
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
                visitController.formatDob(visitController.newProfileDob.value),
                fontSize: context.sp(14),
                color: visitController.newProfileDob.value == null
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

  Future<void> _pickDob(BuildContext context) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate:
          visitController.newProfileDob.value ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(1940),
      lastDate: now,
    );

    if (selected != null) {
      visitController.setNewProfileDob(selected);
    }
  }

  InputDecoration _inputDecoration({
    required String hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? counterText,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.hint,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      counterText: counterText,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}

class _DropdownItem {
  final String id;
  final String label;

  const _DropdownItem({required this.id, required this.label});
}

/*

check my AddNewProfileScreen i have added ui code related to address ckeck that and make working ui for that (now have exception) and create associated variable and functions in controller too

*/
