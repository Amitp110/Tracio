import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/visit/model/visit_contact.dart';
import 'package:tracivo/features/visit/model/visit_photo.dart';
import 'package:tracivo/features/visit/model/state_item.dart';
import 'package:tracivo/features/visit/model/location_item.dart';
import 'package:tracivo/features/visit/model/search_visit_to_result.dart';
import 'package:tracivo/features/visit/model/todays_visit_response.dart';
import 'package:tracivo/features/visit/repo/visit_api_repo.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tracivo/widgets/snack_bar.dart';

class VisitController extends GetxController {
  final visitService = VisitApiRepository();

  static const int minSearchLength = 2;
  static const int notesLimit = 125;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController visitToController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final TextEditingController newProfileNameController =
      TextEditingController();
  final TextEditingController newProfileCompanyNameController =
      TextEditingController();
  final TextEditingController newProfileContactNumberController =
      TextEditingController();
  final TextEditingController newProfileAlternateContactNumberController =
      TextEditingController();
  final TextEditingController newProfileEmailController =
      TextEditingController();
  final TextEditingController newProfileLandmarkController =
      TextEditingController();
  final TextEditingController newProfilePincodeController =
      TextEditingController();
  final TextEditingController stateSearchController = TextEditingController();
  final TextEditingController districtSearchController =
      TextEditingController();
  final TextEditingController citySearchController = TextEditingController();
  final TextEditingController villageSearchController = TextEditingController();

  final RxnString selectedVisitFor = RxnString();
  final RxnString selectedVisitType = RxnString();
  final RxnString selectedVisitTypeId = RxnString();
  final RxnString selectedVisitToId = RxnString();
  final RxString visitToQuery = ''.obs;
  final RxBool isVisitToLocked = false.obs;
  final RxBool isVisitToLoading = false.obs;
  final RxInt notesCount = 0.obs;
  final Rxn<VisitPhoto> selectedVisitPhoto = Rxn<VisitPhoto>();
  final Rxn<DateTime> nextFollowUpDate = Rxn<DateTime>();
  final Rxn<DateTime> newProfileDob = Rxn<DateTime>();
  final RxnString newProfilePrimaryCrop = RxnString();
  final RxnString newProfileState = RxnString();
  final RxnString newProfileDistrict = RxnString();
  final RxnString newProfileCity = RxnString();
  final RxnString newProfileVillage = RxnString();
  final RxInt newProfileFormTick = 0.obs;

  var isAddressLoading = false.obs;

  final RxList<StateItem> states = <StateItem>[].obs;
  final RxList<LocationItem> districts = <LocationItem>[].obs;
  final RxList<LocationItem> tehsils = <LocationItem>[].obs;
  final RxList<LocationItem> villages = <LocationItem>[].obs;
  final RxList<SearchVisitToResult> visitToResults =
      <SearchVisitToResult>[].obs;
  final RxList<LocationItem> visitTypeOptions = <LocationItem>[].obs;
  final RxString stateQuery = ''.obs;
  final RxString districtQuery = ''.obs;
  final RxString cityQuery = ''.obs;
  final RxString villageQuery = ''.obs;

  final List<String> visitForOptions = const ['Farmer', 'Distributor'];
  final RxBool isVisitTypesLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isTodaysVisitsLoading = false.obs;
  final RxList<TodaysVisitItem> todaysVisits = <TodaysVisitItem>[].obs;
  Timer? _visitToDebounce;
  int _visitToRequestToken = 0;
  final List<String> primaryCropOptions = const [
    'Cotton',
    'Sugarcane',
    'Wheat',
    'Soybean',
    'Rice',
    'Maize',
    'Onion',
    'Vegetables',
  ];
  List<StateItem> get filteredStates {
    final query = stateQuery.value.trim().toLowerCase();
    if (query.isEmpty) return states;
    return states
        .where(
          (state) =>
              state.stateName.toLowerCase().contains(query) ||
              state.stateAbbr.toLowerCase().contains(query) ||
              state.stateCode.toLowerCase().contains(query),
        )
        .toList();
  }

  List<LocationItem> _filterLocationItems(
    List<LocationItem> items,
    String query,
  ) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return items;
    return items
        .where((item) => item.name.toLowerCase().contains(normalized))
        .toList();
  }

  List<LocationItem> get filteredDistricts =>
      _filterLocationItems(districts, districtQuery.value);

  List<LocationItem> get filteredCities =>
      _filterLocationItems(tehsils, cityQuery.value);

  List<LocationItem> get filteredVillages =>
      _filterLocationItems(villages, villageQuery.value);

  bool get canSelectDistrict =>
      newProfileState.value != null && districts.isNotEmpty;

  bool get canSelectCity =>
      newProfileDistrict.value != null && tehsils.isNotEmpty;

  bool get canSelectVillage =>
      newProfileCity.value != null && villages.isNotEmpty;

  bool get canEditAddressFields => newProfileVillage.value != null;

  final RxList<VisitContact> contacts = <VisitContact>[
    const VisitContact(name: 'Ramesh Patil', category: 'Farmer'),
    const VisitContact(name: 'Suresh Jadhav', category: 'Farmer'),
    const VisitContact(name: 'Mahadev Shinde', category: 'Farmer'),
    const VisitContact(name: 'blue Crop Center', category: 'Distributor'),
    const VisitContact(name: 'Agro World Traders', category: 'Distributor'),
    const VisitContact(name: 'Farm Plus Distributors', category: 'Distributor'),
  ].obs;

  bool get hasMinSearchQuery =>
      visitToQuery.value.trim().length >= minSearchLength;

  bool get hasVisitToSelection => visitToController.text.trim().isNotEmpty;

  bool get shouldShowVisitToResults =>
      selectedVisitFor.value != null &&
      !isVisitToLocked.value &&
      hasMinSearchQuery;

  bool get canSubmit =>
      selectedVisitFor.value != null &&
      selectedVisitType.value != null &&
      hasVisitToSelection &&
      selectedVisitPhoto.value != null &&
      !isSubmitting.value;

  bool get canSubmitNewLedger {
    final visitFor = selectedVisitFor.value;
    if (visitFor == null) return false;

    final name = newProfileNameController.text.trim();
    final companyName = newProfileCompanyNameController.text.trim();
    final contactNumber = newProfileContactNumberController.text.trim();
    final alternateNumber = newProfileAlternateContactNumberController.text
        .trim();
    final email = newProfileEmailController.text.trim();
    final landmark = newProfileLandmarkController.text.trim();
    final pincode = newProfilePincodeController.text.trim();

    if (name.isEmpty) return false;
    if (isAddProfileDistributor && companyName.isEmpty) return false;
    if (!_isValidPhone(contactNumber)) return false;
    if (alternateNumber.isNotEmpty && !_isValidPhone(alternateNumber)) {
      return false;
    }
    if (email.isNotEmpty && !_isValidEmail(email)) return false;
    if (newProfileDob.value == null) return false;
    if (newProfileState.value == null ||
        newProfileDistrict.value == null ||
        newProfileCity.value == null ||
        newProfileVillage.value == null) {
      return false;
    }
    if (pincode.isEmpty || !_isValidPincode(pincode)) return false;
    if (landmark.isEmpty) return false;
    if (isAddProfileFarmer && newProfilePrimaryCrop.value == null) {
      return false;
    }
    return !isSubmitting.value;
  }

  void selectVisitFor(String? value) {
    if (value == selectedVisitFor.value) return;
    selectedVisitFor.value = value;
    clearVisitTo();
  }

  void selectVisitType(String? value) {
    selectedVisitType.value = value;
    selectedVisitTypeId.value = _findVisitTypeId(value);
  }

  void onVisitToSearchOption(String value) async {
    isVisitToLocked.value = false;
    visitToQuery.value = value;

    _visitToDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      visitToResults.clear();
      isVisitToLoading.value = false;
      return;
    }
    if (query.length < minSearchLength) {
      visitToResults.clear();
      isVisitToLoading.value = false;
      return;
    }

    _visitToDebounce = Timer(const Duration(milliseconds: 350), () async {
      final requestToken = ++_visitToRequestToken;
      final visitFor = selectedVisitFor.value ?? '';
      final userId = UserDataManager.userId ?? '';
      if (visitFor.isEmpty || userId.isEmpty) {
        visitToResults.clear();
        return;
      }

      isVisitToLoading.value = true;
      try {
        final response = await visitService.searchVisitToAPI(
          query: query,
          userId: userId,
          visitFor: visitFor,
        );
        response.fold(
          (l) {
            if (requestToken == _visitToRequestToken) {
              visitToResults.clear();
            }
          },
          (r) async {
            if (requestToken == _visitToRequestToken) {
              visitToResults.assignAll(r);
            }
          },
        );
      } catch (e) {
        if (requestToken == _visitToRequestToken) {
          visitToResults.clear();
        }
      } finally {
        if (requestToken == _visitToRequestToken) {
          isVisitToLoading.value = false;
        }
      }
    });
  }

  void selectVisitTo(VisitContact contact) {
    visitToController.text = contact.name;
    visitToQuery.value = '';
    isVisitToLocked.value = true;
    selectedVisitToId.value = contact.id;
  }

  void selectVisitToResult(SearchVisitToResult result) {
    visitToController.text = result.displayName;
    visitToQuery.value = '';
    isVisitToLocked.value = true;
    visitToResults.clear();
    selectedVisitToId.value = result.id;
  }

  void clearVisitTo() {
    visitToController.clear();
    visitToQuery.value = '';
    isVisitToLocked.value = false;
    visitToResults.clear();
    _visitToDebounce?.cancel();
    isVisitToLoading.value = false;
    selectedVisitToId.value = null;
  }

  void addNewVisitTo() {
    if (selectedVisitFor.value == null) {
      AppSnack.info(
        'Visit For required',
        'Visit For selection is compulsory to add New.',
      );
    }
  }

  bool get isAddProfileFarmer => selectedVisitFor.value == 'Farmer';

  bool get isAddProfileDistributor => selectedVisitFor.value == 'Distributor';

  // Reset and prefill the add-profile form before opening the screen.
  void prepareAddNewVisitProfile() {
    newProfileNameController.clear();
    newProfileCompanyNameController.clear();
    newProfileContactNumberController.clear();
    newProfileAlternateContactNumberController.clear();
    newProfileEmailController.clear();
    newProfileLandmarkController.clear();
    newProfilePincodeController.clear();
    newProfileDob.value = null;
    newProfilePrimaryCrop.value = null;
    newProfileState.value = null;
    newProfileDistrict.value = null;
    newProfileCity.value = null;
    newProfileVillage.value = null;
  }

  void setNewProfileDob(DateTime date) {
    newProfileDob.value = date;
    _bumpNewProfileForm();
  }

  void setNewProfilePrimaryCrop(String? crop) {
    newProfilePrimaryCrop.value = crop;
    _bumpNewProfileForm();
  }

  void setNewProfileState(String? state) {
    newProfileState.value = state;
    if (state != null) {
      stateSearchController.clear();
      stateQuery.value = '';
    }
    newProfileDistrict.value = null;
    newProfileCity.value = null;
    newProfileVillage.value = null;
    districts.clear();
    tehsils.clear();
    villages.clear();
    districtSearchController.clear();
    citySearchController.clear();
    villageSearchController.clear();
    districtQuery.value = '';
    cityQuery.value = '';
    villageQuery.value = '';
    if (state != null) {
      getDistrict(stateId: state);
    }
    _bumpNewProfileForm();
  }

  void onStateQueryChanged(String value) {
    stateQuery.value = value;
  }

  void onDistrictQueryChanged(String value) {
    districtQuery.value = value;
  }

  void onCityQueryChanged(String value) {
    cityQuery.value = value;
  }

  void onVillageQueryChanged(String value) {
    villageQuery.value = value;
  }

  void setNewProfileDistrict(String? district) {
    newProfileDistrict.value = district;
    newProfileCity.value = null;
    newProfileVillage.value = null;
    tehsils.clear();
    villages.clear();
    citySearchController.clear();
    villageSearchController.clear();
    cityQuery.value = '';
    villageQuery.value = '';
    if (district != null) {
      getTehsils(districtId: district);
    }
    _bumpNewProfileForm();
  }

  void setNewProfileCity(String? city) {
    newProfileCity.value = city;
    newProfileVillage.value = null;
    villages.clear();
    villageSearchController.clear();
    villageQuery.value = '';
    if (city != null) {
      getVillages(tehsilId: city);
    }
    _bumpNewProfileForm();
  }

  void setNewProfileVillage(String? village) {
    newProfileVillage.value = village;
    _bumpNewProfileForm();
  }

  String formatDob(DateTime? date) {
    if (date == null) return 'Select DOB';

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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Get Visit Types
  Future<void> getVisitTypes() async {
    isVisitTypesLoading.value = true;

    try {
      final response = await visitService.getVisitTypesAPI();
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          visitTypeOptions.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isVisitTypesLoading.value = false;
    }
  }

  /// Get States
  Future<void> getState() async {
    isAddressLoading.value = true;

    try {
      final response = await visitService.getStateAPI();
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          states.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isAddressLoading.value = false;
    }
  }

  /// Get Districts
  Future<void> getDistrict({required String stateId}) async {
    isAddressLoading.value = true;

    try {
      final response = await visitService.getDistrictAPI(stateId: stateId);
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          districts.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isAddressLoading.value = false;
    }
  }

  /// Get Cities
  Future<void> getTehsils({required String districtId}) async {
    isAddressLoading.value = true;

    try {
      final response = await visitService.getTehsilAPI(districtId: districtId);
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          tehsils.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isAddressLoading.value = false;
    }
  }

  /// Get Villages
  Future<void> getVillages({required String tehsilId}) async {
    isAddressLoading.value = true;

    try {
      final response = await visitService.getVillegeAPI(tehsilId: tehsilId);
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          villages.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isAddressLoading.value = false;
    }
  }

  bool hasContact({required String name, required String category}) {
    return contacts.any(
      (contact) =>
          contact.category == category &&
          _normalize(contact.name) == _normalize(name),
    );
  }

  void saveNewVisitTo(VisitContact contact) {
    if (!hasContact(name: contact.name, category: contact.category)) {
      contacts.add(contact);
    }

    selectVisitTo(contact);
  }

  void onNotesChanged(String value) {
    notesCount.value = value.length;
  }

  void onNewProfileTextChanged(String _) {
    _bumpNewProfileForm();
  }

  void _bumpNewProfileForm() {
    newProfileFormTick.value++;
  }

  Future<void> addPhotoFromCamera() async {
    final hasPermission = await _ensurePermission(
      permission: Permission.camera,
      deniedMessage: 'Please allow camera permission and try again.',
    );
    if (!hasPermission) return;

    await _pickPhoto(
      source: ImageSource.camera,
      sourceLabel: 'Camera',
      icon: Icons.photo_camera_rounded,
    );
  }

  Future<void> addPhotoFromGallery() async {
    // On iOS, image_picker handles the photo library flow more reliably than
    // pre-checking Permission.photos, especially on simulator.
    if (Platform.isIOS) {
      await _pickPhoto(
        source: ImageSource.gallery,
        sourceLabel: 'Gallery',
        icon: Icons.photo_library_rounded,
      );
      return;
    }

    var hasPermission = await _ensurePermission(
      permission: Permission.photos,
      deniedMessage: 'Please allow gallery permission and try again.',
    );
    if (!hasPermission && Platform.isAndroid) {
      hasPermission = await _ensurePermission(
        permission: Permission.storage,
        deniedMessage: 'Please allow storage permission and try again.',
      );
    }
    if (!hasPermission) return;

    await _pickPhoto(
      source: ImageSource.gallery,
      sourceLabel: 'Gallery',
      icon: Icons.photo_library_rounded,
    );
  }

  Future<void> _pickPhoto({
    required ImageSource source,
    required String sourceLabel,
    required IconData icon,
  }) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      selectedVisitPhoto.value = VisitPhoto(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        sourceLabel: sourceLabel,
        icon: icon,
        imagePath: pickedFile.path,
      );
    } on MissingPluginException {
      _showPluginRestartMessage();
    } catch (_) {
      AppSnack.error(
        'Photo access failed',
        'Please allow camera or gallery permission and try again.',
      );
    }
  }

  Future<bool> _ensurePermission({
    required Permission permission,
    required String deniedMessage,
  }) async {
    PermissionStatus status;
    try {
      status = await permission.status;
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted || status.isLimited) {
      return true;
    }

    try {
      status = await permission.request();
    } on MissingPluginException {
      _showPluginRestartMessage();
      return false;
    }

    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      AppSnack.info(
        'Permission blocked',
        '$deniedMessage Enable it from Settings.',
      );
    }
    return false;
  }

  // Permission dialog removed: we now trigger system permission prompt directly.

  void _showPluginRestartMessage() {
    AppSnack.error(
      'Plugin not ready',
      'Camera/gallery plugin not registered. Stop the app and run it again.',
    );
  }

  void clearPhoto() {
    selectedVisitPhoto.value = null;
  }

  void setFollowUpDate(DateTime date) {
    nextFollowUpDate.value = date;
  }

  Future<void> loadVisits({DateTime? date, int? month, int? year}) async {
    if (isTodaysVisitsLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }
    isTodaysVisitsLoading.value = true;
    todaysVisits.clear();
    try {
      final response = await visitService.getVisitsAPI(
        userId: userId,
        date: date == null ? null : _formatDateForApiDaily(date),
        month: month?.toString().padLeft(2, '0'),
        year: year?.toString(),
      );
      response.fold((l) => AppSnack.error('Error', l), (r) async {
        todaysVisits.assignAll(r);
      });
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isTodaysVisitsLoading.value = false;
    }
  }

  Future<void> loadTodaysVisits() async {
    await loadVisits(date: DateTime.now());
  }

  String formatFollowUpDate(DateTime? date) {
    if (date == null) return 'Select next follow up date';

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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String formatFollowUpDateFromApi(String? value) {
    final parsed = _parseApiDate(value);
    if (parsed == null) return value ?? '--';
    return formatFollowUpDate(parsed);
  }

  String formatVisitDateTime(String? value) {
    final parsed = _parseVisitDateTime(value);
    if (parsed == null) return value ?? '--';
    return '${_formatDisplayDate(parsed)}, ${_formatDisplayTime(parsed)}';
  }

  String _formatDateForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatDateForApiDaily(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  DateTime? _parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }

  DateTime? _parseVisitDateTime(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.split(' ');
    if (parts.isEmpty) return null;
    final dateParts = parts[0].split('-');
    if (dateParts.length != 3) return null;
    final year = int.tryParse(dateParts[0]);
    final month = int.tryParse(dateParts[1]);
    final day = int.tryParse(dateParts[2]);
    if (year == null || month == null || day == null) return null;
    int hour = 0;
    int minute = 0;
    int second = 0;
    if (parts.length > 1) {
      final timeParts = parts[1].split(':');
      if (timeParts.length >= 2) {
        hour = int.tryParse(timeParts[0]) ?? 0;
        minute = int.tryParse(timeParts[1]) ?? 0;
        if (timeParts.length > 2) {
          second = int.tryParse(timeParts[2]) ?? 0;
        }
      }
    }
    return DateTime(year, month, day, hour, minute, second);
  }

  String _formatDisplayDate(DateTime date) {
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
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _formatDisplayTime(DateTime date) {
    int hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  Future<List<Map<String, dynamic>>> _buildLocationPayload() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return const [];

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (permission == LocationPermission.deniedForever) {
        await openAppSettings();
      }
      return const [];
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );

    return [
      {
        "lat": position.latitude,
        "lng": position.longitude,
        "time": _formatLocationTimestamp(DateTime.now()),
        "accuracy": position.accuracy,
      },
    ];
  }

  String _formatLocationTimestamp(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute:$second';
  }

  /// Submit New Profile
  void submitNewLedger() async {
    final visitFor = selectedVisitFor.value;
    final name = newProfileNameController.text.trim();
    final companyName = newProfileCompanyNameController.text.trim();
    final contactNumber = newProfileContactNumberController.text.trim();
    final alternateNumber = newProfileAlternateContactNumberController.text
        .trim();
    final email = newProfileEmailController.text.trim();
    final landmark = newProfileLandmarkController.text.trim();
    final pincode = newProfilePincodeController.text.trim();

    if (visitFor == null) {
      AppSnack.info('Visit for required', 'Please select Visit For first.');
      return;
    }

    if (name.isEmpty) {
      AppSnack.info('Name required', 'Please enter name.');
      return;
    }

    if (hasContact(name: name, category: visitFor)) {
      AppSnack.info('Already exists', 'This visit entry is already available.');
      return;
    }

    if (isAddProfileDistributor && companyName.isEmpty) {
      AppSnack.info('Company required', 'Please enter company name.');
      return;
    }

    if (!_isValidPhone(contactNumber)) {
      AppSnack.info('Contact required', 'Please enter a valid contact number.');
      return;
    }

    if (alternateNumber.isNotEmpty && !_isValidPhone(alternateNumber)) {
      AppSnack.info(
        'Alternate contact invalid',
        'Please enter a valid alternate contact number.',
      );
      return;
    }

    if (email.isNotEmpty && !_isValidEmail(email)) {
      AppSnack.info('Email invalid', 'Please enter a valid email id.');
      return;
    }

    if (newProfileDob.value == null) {
      AppSnack.info('DOB required', 'Please select DOB.');
      return;
    }

    if (newProfileState.value == null ||
        newProfileDistrict.value == null ||
        newProfileCity.value == null ||
        newProfileVillage.value == null) {
      AppSnack.info('Address required', 'Please select full address.');
      return;
    }

    if (pincode.isEmpty || !_isValidPincode(pincode)) {
      AppSnack.info('Pincode required', 'Please enter a valid pincode.');
      return;
    }

    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    if (landmark.isEmpty) {
      AppSnack.info('Landmark required', 'Please enter landmark.');
      return;
    }

    try {
      isSubmitting.value = true;
      final location = await _buildLocationPayload();

      final response = await visitService.uploadLedgerDataAPI(
        location: location,
        userId: userId,
        ledgerType: visitFor,
        ledgerName: name,
        companyName: isAddProfileDistributor ? companyName : '',
        contactNo: contactNumber,
        altContactNo: alternateNumber,
        email: email,
        dob: _formatDateForApi(newProfileDob.value!),
        stateId: newProfileState.value ?? '',
        districtId: newProfileDistrict.value ?? '',
        tehsilId: newProfileCity.value ?? '',
        villageId: newProfileVillage.value ?? '',
        address: landmark,
        pincode: pincode,
      );
      await response.fold(
        (l) async {
          AppSnack.error("Error", l);
        },
        (r) async {
          AppSnack.success("Success", "Profile added successfully.");
          final ledgerId = _extractLedgerId(r);
          final newContact = VisitContact(
            id: ledgerId,
            name: name,
            category: visitFor,
            companyName: isAddProfileDistributor ? companyName : null,
            contactNumber: contactNumber,
            alternateContactNumber: alternateNumber.isEmpty
                ? null
                : alternateNumber,
            email: email.isEmpty ? null : email,
            dob: newProfileDob.value,
            primaryCrop: isAddProfileFarmer
                ? newProfilePrimaryCrop.value
                : null,
          );
          saveNewVisitTo(newContact);
          if (Get.isOverlaysOpen) {
            Get.back(closeOverlays: true, result: newContact);
          } else {
            Get.back(result: newContact);
          }
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isSubmitting.value = false;
    }
  }

  /// Submit Visit API Call
  void submitVisit() async {
    if (isSubmitting.value) return;
    if (selectedVisitFor.value == null) {
      AppSnack.info('Visit For required', 'Please select Visit For.');
      return;
    }
    if (!hasVisitToSelection) {
      AppSnack.info('Visit To required', 'Please select or add Visit To.');
      return;
    }
    if (selectedVisitType.value == null) {
      AppSnack.info('Visit Type required', 'Please select Visit Type.');
      return;
    }
    if (selectedVisitPhoto.value == null) {
      AppSnack.info('Visit Photo required', 'Please add a visit photo.');
      return;
    }
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    try {
      final visitTypeId =
          selectedVisitTypeId.value ??
          _findVisitTypeId(selectedVisitType.value);
      if (visitTypeId == null || visitTypeId.isEmpty) {
        AppSnack.error('Visit Type required', 'Please select Visit Type.');
        return;
      }

      isSubmitting.value = true;
      final visitNotes = notesController.text.trim();
      final nextFollowUp = nextFollowUpDate.value == null
          ? ''
          : _formatDateForApi(nextFollowUpDate.value!);
      final visitImagePath = selectedVisitPhoto.value?.imagePath ?? '';
      final visitImage = visitImagePath.isEmpty ? null : File(visitImagePath);
      final location = await _buildLocationPayload();

      final response = await visitService.saveVisitAPI(
        visitFor: selectedVisitFor.value ?? '',
        visitTypeId: visitTypeId,
        visitToId: selectedVisitToId.value ?? '',
        visitNotes: visitNotes,
        nextFollowUpDate: nextFollowUp,
        visitImage: visitImage,
        location: location,
        userId: userId,
      );
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          AppSnack.success("Success", "Visit submitted successfully.");
          _resetVisitForm();
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isSubmitting.value = false;
    }
  }

  String? _findVisitTypeId(String? value) {
    if (value == null) return null;
    for (final item in visitTypeOptions) {
      if (item.name == value) return item.id;
    }
    return null;
  }

  String? _extractLedgerId(Map<String, dynamic> data) {
    final direct = data['ledger_id'] ?? data['ledgerId'] ?? data['id'];
    if (direct == null) return null;
    final id = direct.toString().trim();
    return id.isEmpty ? null : id;
  }

  void _resetVisitForm() {
    selectedVisitFor.value = null;
    selectedVisitType.value = null;
    selectedVisitTypeId.value = null;
    clearVisitTo();
    notesController.clear();
    notesCount.value = 0;
    nextFollowUpDate.value = null;
    clearPhoto();
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isValidPhone(String value) {
    return RegExp(r'^\d{10}$').hasMatch(value);
  }

  bool _isValidEmail(String value) {
    return RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    ).hasMatch(value);
  }

  bool _isValidPincode(String value) {
    return RegExp(r'^\d{6}$').hasMatch(value);
  }

  @override
  void onClose() {
    visitToController.dispose();
    notesController.dispose();
    newProfileNameController.dispose();
    newProfileCompanyNameController.dispose();
    newProfileContactNumberController.dispose();
    newProfileAlternateContactNumberController.dispose();
    newProfileEmailController.dispose();
    newProfileLandmarkController.dispose();
    newProfilePincodeController.dispose();
    super.onClose();
  }
}
