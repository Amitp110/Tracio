import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/collection/model/collection_distributor.dart';
import 'package:tracivo/features/collection/model/todays_collection_response.dart';
import 'package:tracivo/features/collection/repo/collection_api_repo.dart';
import 'package:tracivo/features/visit/model/visit_photo.dart';
import 'package:tracivo/widgets/snack_bar.dart';
import 'package:permission_handler/permission_handler.dart';

class CollectionController extends GetxController {
  final collectionService = CollectionApiRepository();

  static const int minSearchLength = 2;
  static const int remarkLimit = 40;

  final TextEditingController distributorController = TextEditingController();
  final TextEditingController paymentAmountController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();

  final RxString distributorQuery = ''.obs;
  final RxString paymentAmountValue = ''.obs;
  final RxBool isDistributorLocked = false.obs;
  final Rx<DateTime> selectedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;
  final RxBool isPaymentAmountExceeded = false.obs;
  final RxBool isDistributorLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isTodaysCollectionsLoading = false.obs;
  final RxList<TodaysCollectionItem> todaysCollections =
      <TodaysCollectionItem>[].obs;
  final Rxn<CollectionDistributor> selectedDistributor =
      Rxn<CollectionDistributor>();
  final RxnString selectedPaymentMode = RxnString();
  final RxInt remarkCount = 0.obs;
  final Rxn<VisitPhoto> selectedTransactionPhoto = Rxn<VisitPhoto>();

  Timer? _getDistributorDebounce;
  int _distributorRequestToken = 0;
  final ImagePicker _imagePicker = ImagePicker();

  final List<String> paymentModes = const [
    'Cheque',
    'Bank Transfer',
    'Digital Transfer (UPI)',
  ];

  final RxList<CollectionDistributor> distributors =
      <CollectionDistributor>[].obs;

  List<CollectionDistributor> get filteredDistributors {
    final query = _normalize(distributorQuery.value);
    if (query.length < minSearchLength) return const [];
    return distributors;
  }

  bool get hasMinSearchQuery =>
      distributorQuery.value.trim().length >= minSearchLength;

  bool get shouldShowSuggestions => !isDistributorLocked.value;

  bool get canSubmit {
    final distributor = selectedDistributor.value;
    final amount = double.tryParse(paymentAmountValue.value.trim());
    final hasAmount = amount != null && amount > 0;
    return distributor != null &&
        hasAmount &&
        selectedPaymentMode.value != null &&
        selectedTransactionPhoto.value != null &&
        !isSubmitting.value;
  }

  void onDistributorChanged(String value) {
    isDistributorLocked.value = false;
    distributorQuery.value = value;
    selectedDistributor.value = null;
    paymentAmountController.clear();
    paymentAmountValue.value = '';
    isPaymentAmountExceeded.value = false;
    distributorSearchOption(value);
  }

  void selectDistributor(CollectionDistributor distributor) {
    selectedDistributor.value = distributor;
    distributorController.text = distributor.name;
    distributorQuery.value = '';
    isDistributorLocked.value = true;
    isPaymentAmountExceeded.value = false;
  }

  void clearDistributor() {
    distributorController.clear();
    distributorQuery.value = '';
    isDistributorLocked.value = false;
    selectedDistributor.value = null;
    paymentAmountController.clear();
    paymentAmountValue.value = '';
    isPaymentAmountExceeded.value = false;
  }

  void selectPaymentMode(String? value) {
    selectedPaymentMode.value = value;
  }

  void onPaymentAmountChanged(String value) {
    paymentAmountValue.value = value;
    isPaymentAmountExceeded.value = false;
  }

  void onPaymentAmountExceeded() {
    isPaymentAmountExceeded.value = true;
  }

  void onRemarkChanged(String value) {
    remarkCount.value = value.length;
  }

  bool get isPaymentAmountWithinOutstanding {
    return !isPaymentAmountExceeded.value;
  }

  String formatAmount(double amount) {
    return 'Rs-${amount.toStringAsFixed(0)}';
  }

  String formatAmountText(String? value) {
    final amount = double.tryParse(value ?? '');
    if (amount == null) return value ?? '--';
    return 'Rs-${amount.toStringAsFixed(0)}';
  }

  String formatCollectionDateTime(String? value) {
    if (value == null || value.trim().isEmpty) return '--';
    final dateTime = _parseCollectionDate(value);
    if (dateTime == null) return value;
    return '${_formatDate(dateTime)}, ${_formatTime(dateTime)}';
  }

  bool get canGoNextMonth {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return selectedMonth.value.isBefore(currentMonth);
  }

  void goToPreviousMonth() {
    final current = selectedMonth.value;
    final previous = DateTime(current.year, current.month - 1);
    selectedMonth.value = previous;
    loadMonthlyCollections();
  }

  void goToNextMonth() {
    if (!canGoNextMonth) return;
    final current = selectedMonth.value;
    final next = DateTime(current.year, current.month + 1);
    selectedMonth.value = next;
    loadMonthlyCollections();
  }

  Future<void> loadCollections({DateTime? date, int? month, int? year}) async {
    if (isTodaysCollectionsLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    isTodaysCollectionsLoading.value = true;
    todaysCollections.clear();
    try {
      final response = await collectionService.getCollectionsAPI(
        userId: userId,
        date: date == null ? null : _formatDateForApi(date),
        month: month?.toString().padLeft(2, '0'),
        year: year?.toString(),
      );
      response.fold((l) => AppSnack.error('Error', l), (r) async {
        todaysCollections.assignAll(r);
      });
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isTodaysCollectionsLoading.value = false;
    }
  }

  Future<void> loadMonthlyCollections() async {
    final current = selectedMonth.value;
    await loadCollections(month: current.month, year: current.year);
  }

  /// Search Distributor
  void distributorSearchOption(String value) async {
    _getDistributorDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      distributors.clear();
      isDistributorLoading.value = false;
      return;
    }
    if (query.length < minSearchLength) {
      distributors.clear();
      isDistributorLoading.value = false;
      return;
    }

    _getDistributorDebounce = Timer(
      const Duration(milliseconds: 350),
      () async {
        final requestToken = ++_distributorRequestToken;
        isDistributorLoading.value = true;
        final visitFor = "Distributor";
        final userId = UserDataManager.userId ?? '';
        if (visitFor.isEmpty || userId.isEmpty) {
          distributors.clear();
          isDistributorLoading.value = false;
          return;
        }

        try {
          final response = await collectionService.searchDistributorAPI(
            query: query,
            userId: userId,
            visitFor: visitFor,
          );
          response.fold(
            (l) {
              if (requestToken == _distributorRequestToken) {
                distributors.clear();
              }
            },
            (r) async {
              if (requestToken == _distributorRequestToken) {
                final mapped = r
                    .map(
                      (item) => CollectionDistributor(
                        id: item.id,
                        ledgerId: item.ledgerId,
                        name: item.displayName,
                        outstandingAmount: (item.balance ?? 0).toDouble(),
                        balanceType: item.balanceType,
                        cityName: item.cityName,
                        villageName: item.villageName,
                        contactNo: item.contactNo,
                      ),
                    )
                    .toList();
                distributors.assignAll(mapped);
              }
            },
          );
        } catch (e) {
          if (requestToken == _distributorRequestToken) {
            distributors.clear();
          }
        } finally {
          if (requestToken == _distributorRequestToken) {
            isDistributorLoading.value = false;
          }
        }
      },
    );
  }

  void submitCollection() async {
    final distributor = selectedDistributor.value;

    if (distributor == null) {
      AppSnack.info(
        'Distributor required',
        'Please search and select distributor first.',
      );
      return;
    }

    final paymentText = paymentAmountController.text.trim();
    final paymentAmount = double.tryParse(paymentText) ?? 0;

    if (paymentText.isEmpty || paymentAmount <= 0) {
      AppSnack.info('Amount required', 'Please enter a valid amount.');
      return;
    }

    if (selectedPaymentMode.value == null) {
      AppSnack.info('Payment mode required', 'Please select payment mode.');
      return;
    }

    if (selectedTransactionPhoto.value == null) {
      AppSnack.info(
        'Transaction photo required',
        'Please upload a transaction photo.',
      );
      return;
    }

    final ledgerId = distributor.id;
    if (ledgerId == null || ledgerId.trim().isEmpty) {
      AppSnack.info(
        'Distributor required',
        'Please select a distributor from search results.',
      );
      return;
    }

    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }
    debugPrint('Submitting collection...');

    await _submitCollectionAPI(
      ledgerId: ledgerId,
      amount: paymentText,
      paymode: selectedPaymentMode.value ?? '',
      remark: remarkController.text.trim(),
      userId: userId,
    );
  }

  /// Submit Collection API
  Future<void> _submitCollectionAPI({
    required String ledgerId,
    required String amount,
    required String paymode,
    required String remark,
    required String userId,
  }) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    try {
      final photoPath = selectedTransactionPhoto.value?.imagePath ?? '';
      final paymentImage = photoPath.isEmpty ? null : File(photoPath);
      final location = await _buildLocationPayload();

      final response = await collectionService.saveCollectionAPI(
        ledgerId: ledgerId,
        amount: amount,
        paymode: paymode,
        remark: remark,
        paymentImage: paymentImage,
        location: location,
        userId: userId,
      );
      response.fold((l) => AppSnack.error('Error', l), (r) async {
        AppSnack.success('Success', 'Collection saved successfully.');
        _resetCollectionForm();
      });
    } catch (e) {
      debugPrint('Submit collection failed: $e');
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isSubmitting.value = false;
    }
  }

  void _resetCollectionForm() {
    clearDistributor();
    paymentAmountController.clear();
    paymentAmountValue.value = '';
    selectedPaymentMode.value = null;
    remarkController.clear();
    remarkCount.value = 0;
    clearPhoto();
  }

  void resetCollectionForm() {
    _resetCollectionForm();
  }

  Future<List<Map<String, dynamic>>> _buildLocationPayload() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return const [];

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const [];
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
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
    } catch (e) {
      debugPrint('Location fetch failed: $e');
      return const [];
    }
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

  DateTime? _parseCollectionDate(String value) {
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

  String _formatDate(DateTime dateTime) {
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
    return '${dateTime.day.toString().padLeft(2, '0')} '
        '${months[dateTime.month - 1]} ${dateTime.year}';
  }

  String _formatTime(DateTime dateTime) {
    int hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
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

      selectedTransactionPhoto.value = VisitPhoto(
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
    selectedTransactionPhoto.value = null;
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _formatDateForApi(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$year-$month-$day';
  }

  @override
  void onClose() {
    distributorController.dispose();
    paymentAmountController.dispose();
    remarkController.dispose();
    super.onClose();
  }
}
