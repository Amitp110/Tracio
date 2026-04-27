import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/home/models/attendance_entry.dart';
import 'package:tracivo/features/home/models/home_dashboard_response.dart';
import 'package:tracivo/features/home/models/product_catlog_response.dart';
import 'package:tracivo/features/home/repo/home_api_repo.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/services/location_background_service.dart';
import 'package:tracivo/widgets/app_text.dart';
import 'package:tracivo/widgets/snack_bar.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeController extends GetxController {
  final homeService = HomeApiRepository();
  final ImagePicker _imagePicker = ImagePicker();

  final RxBool isPunchedIn = false.obs;
  final Rxn<DateTime> punchInTime = Rxn<DateTime>();
  final Rxn<DateTime> punchOutTime = Rxn<DateTime>();
  final RxInt remainingSeconds = 0.obs;
  final RxBool isPunchOutLocked = false.obs;

  final RxInt locationIntervalMinutes = 30.obs;
  final Rxn<LocationSample> lastLocationSample = Rxn<LocationSample>();
  final RxList<LocationSample> capturedLocations = <LocationSample>[].obs;
  final RxBool isInternetAvailable = true.obs;
  final RxBool hasLocationPermission = false.obs;
  final RxBool isLocationServiceEnabled = true.obs;

  Timer? _timer;
  Timer? _refreshTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  bool _trackingStopped = false;

  final RxString myTodaysOrder = "0".obs;
  final RxString myTodaysVisits = "0".obs;
  final RxString myTodaysCollections = "0".obs;
  final RxString myTodaysExpenses = "0".obs;

  final RxBool isHomeLoading = false.obs;
  final Rxn<HomeDashboardData> homeData = Rxn<HomeDashboardData>();
  final RxList<AttendanceEntry> last5DaysAttendance = <AttendanceEntry>[].obs;
  DateTime? _lastHomeFetch;

  final RxBool isProductsLoading = false.obs;
  final RxList<ProductCatlogItem> productCatlogItems =
      <ProductCatlogItem>[].obs;

  final RxBool isDistributorLoading = false.obs;
  final RxList<String> distributorsList = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAttendanceState();
    refreshStoredLocations();
    _refreshConnectivity();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((
      connectivityList,
    ) {
      isInternetAvailable.value = connectivityList.any(
        (result) => result != ConnectivityResult.none,
      );
    });
  }

  Future<void> _initializeAttendanceState() async {
    await _restorePunchOutState();
    await _restorePunchInState();
  }

  /// Get Home Data
  Future<void> getHomeData({bool force = false}) async {
    if (isHomeLoading.value) return;
    if (!force && _lastHomeFetch != null) {
      final elapsed = DateTime.now().difference(_lastHomeFetch!);
      if (elapsed.inSeconds < 10) return;
    }

    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error("User missing", "Please login again.");
      return;
    }

    isHomeLoading.value = true;

    try {
      final response = await homeService.getHomeDataAPI(userId: userId);
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          homeData.value = r;
          _lastHomeFetch = DateTime.now();
          _applyHomeData(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isHomeLoading.value = false;
    }
  }

  /// Get Product Catlog Data
  Future<void> getProductCatlogData() async {
    isProductsLoading.value = true;

    try {
      final response = await homeService.getProductCatlogDataAPI();
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          productCatlogItems.assignAll(r);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isProductsLoading.value = false;
    }
  }

  /// Get All Distributors Data
  Future<void> getDistributorsData() async {
    isDistributorLoading.value = true;

    try {
      final response = await homeService.getDistributorsDataAPI(userId: "");
      response.fold(
        (l) {
          AppSnack.error("Error", l);
        },
        (r) async {
          distributorsList.assignAll([]);
        },
      );
    } catch (e) {
      AppSnack.error("Error", "Something went wrong. Please try again later.");
    } finally {
      isDistributorLoading.value = false;
    }
  }

  bool get hasHomeData => homeData.value != null;

  void _applyHomeData(HomeDashboardData data) {
    myTodaysOrder.value = data.totalOrders.toString();
    myTodaysVisits.value = data.totalVisits.toString();
    myTodaysCollections.value = data.totalCollectionAmount.toString();
    myTodaysExpenses.value = data.totalExpenseAmount.toString();
    last5DaysAttendance.assignAll(
      data.last5DaysAttendance.map(_mapAttendanceEntry),
    );
    _syncAttendanceFromApi(data.todayAttendance);
  }

  AttendanceEntry _mapAttendanceEntry(AttendanceDayEntry entry) {
    final parsed = _parseApiDate(entry.date);
    final dayLabel = parsed == null ? '--' : _dayName(parsed.weekday);
    final dateLabel = parsed == null
        ? (entry.date ?? '--')
        : _formatDate(parsed);

    return AttendanceEntry(
      day: dayLabel,
      date: dateLabel,
      inTime: _formatTimeOrDash(entry.inTime),
      outTime: _formatTimeOrDash(entry.outTime),
      status: entry.status ?? '--',
    );
  }

  String _formatTimeOrDash(String? value) {
    if (value == null || value.trim().isEmpty) return "--";
    final trimmed = value.trim();
    if (trimmed.toUpperCase().contains('AM') ||
        trimmed.toUpperCase().contains('PM')) {
      return trimmed;
    }
    final parts = trimmed.split(':');
    if (parts.length < 2) return trimmed;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return trimmed;
    final isPm = hour >= 12;
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final minuteLabel = minute.toString().padLeft(2, '0');
    return '$hour12:$minuteLabel ${isPm ? 'PM' : 'AM'}';
  }

  DateTime? _parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime? _parseApiDateTime(String? dateValue, String? timeValue) {
    if (dateValue == null || dateValue.trim().isEmpty) return null;
    if (timeValue == null || timeValue.trim().isEmpty) return null;
    final date = _parseApiDate(dateValue);
    if (date == null) return null;

    final raw = timeValue.trim();
    int? hour;
    int? minute;

    if (raw.toUpperCase().contains('AM') || raw.toUpperCase().contains('PM')) {
      final parts = raw.split(' ');
      if (parts.isEmpty) return null;
      final timePart = parts.first;
      final ampm = raw.toUpperCase().contains('PM') ? 'PM' : 'AM';
      final timeParts = timePart.split(':');
      if (timeParts.length < 2) return null;
      final h = int.tryParse(timeParts[0]);
      final m = int.tryParse(timeParts[1]);
      if (h == null || m == null) return null;
      hour = h % 12 + (ampm == 'PM' ? 12 : 0);
      minute = m;
    } else {
      final timeParts = raw.split(':');
      if (timeParts.length < 2) return null;
      hour = int.tryParse(timeParts[0]);
      minute = int.tryParse(timeParts[1]);
      if (hour == null || minute == null) return null;
    }

    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  Future<void> _syncAttendanceFromApi(TodayAttendance? attendance) async {
    if (attendance == null) return;

    final today = DateTime.now();
    final attendanceDate = _parseApiDate(attendance.date);
    if (attendanceDate == null || !_isSameDay(attendanceDate, today)) {
      _timer?.cancel();
      _timer = null;
      _refreshTimer?.cancel();
      _refreshTimer = null;
      isPunchedIn.value = false;
      isPunchOutLocked.value = false;
      punchInTime.value = null;
      punchOutTime.value = null;
      remainingSeconds.value = 0;
      await _resetDailyLocations();
      await LocationStorage.clearPunchInTime();
      await LocationStorage.clearPunchOutTime();
      await LocationBackgroundService.stop();
      return;
    }

    final hasInTime =
        attendance.inTime != null && attendance.inTime!.trim().isNotEmpty;
    final hasOutTime =
        attendance.outTime != null && attendance.outTime!.trim().isNotEmpty;

    if (!hasInTime && !hasOutTime) {
      _timer?.cancel();
      _timer = null;
      _refreshTimer?.cancel();
      _refreshTimer = null;
      isPunchedIn.value = false;
      isPunchOutLocked.value = false;
      punchInTime.value = null;
      punchOutTime.value = null;
      remainingSeconds.value = 0;
      await _resetDailyLocations();
      await LocationStorage.clearPunchInTime();
      await LocationStorage.clearPunchOutTime();
      await LocationBackgroundService.stop();
      return;
    }

    if (hasInTime) {
      final parsedIn = _parseApiDateTime(attendance.date, attendance.inTime);
      if (parsedIn != null) {
        punchInTime.value = parsedIn;
        await LocationStorage.savePunchInTime(parsedIn);
      }
    }

    if (hasOutTime) {
      final parsedOut = _parseApiDateTime(attendance.date, attendance.outTime);
      if (parsedOut != null) {
        punchOutTime.value = parsedOut;
        await LocationStorage.savePunchOutTime(parsedOut);
      }
      _timer?.cancel();
      _timer = null;
      _refreshTimer?.cancel();
      _refreshTimer = null;
      if (punchInTime.value != null && parsedOut != null) {
        remainingSeconds.value = parsedOut
            .difference(punchInTime.value!)
            .inSeconds;
      } else {
        remainingSeconds.value = 0;
      }
      isPunchedIn.value = false;
      isPunchOutLocked.value = true;
      await LocationBackgroundService.stop();
      return;
    }

    // Only punched in from API
    punchOutTime.value = null;
    await LocationStorage.clearPunchOutTime();
    if (punchInTime.value != null) {
      _startPunchInSessionFrom(punchInTime.value!);
    } else {
      isPunchedIn.value = true;
    }
    isPunchOutLocked.value = false;
  }

  String _dayName(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    if (weekday < 1 || weekday > 7) return '--';
    return names[weekday - 1];
  }

  String _formatDate(DateTime date) {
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

  /// Punch In
  Future<void> punchIn() async {
    if (isPunchedIn.value || isPunchOutLocked.value) return;

    final selfie = await _captureSelfieWithPreview(actionLabel: 'Punch In');
    if (selfie == null) return;

    await _refreshConnectivity();
    final canTrack = await _ensureLocationReady();
    if (!canTrack) return;

    final now = DateTime.now();
    final success = await _submitAttendance(
      type: 'in',
      selfie: selfie,
      locations: const [],
      eventTime: now,
    );
    if (!success) return;

    await _resetDailyLocations();
    punchInTime.value = now;
    punchOutTime.value = null;
    isPunchedIn.value = true;
    remainingSeconds.value = 0;
    _trackingStopped = false;
    await LocationStorage.savePunchInTime(now);
    await LocationStorage.clearPunchOutTime();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final start = punchInTime.value;
      if (start == null) return;
      _updateRemainingFrom(start);
    });

    await _captureImmediateLocation();

    final effectiveInterval = await LocationBackgroundService.start(
      intervalMinutes: locationIntervalMinutes.value,
    );
    locationIntervalMinutes.value = effectiveInterval;
    _startRefreshTimer();
    await refreshStoredLocations();
  }

  /// Punch Out
  Future<void> punchOut() async {
    if (!isPunchedIn.value) return;

    final selfie = await _captureSelfieWithPreview(actionLabel: 'Punch Out');
    if (selfie == null) return;

    final now = DateTime.now();
    await refreshStoredLocations();
    final locationsSnapshot = List<LocationSample>.from(capturedLocations);
    final success = await _submitAttendance(
      type: 'out',
      selfie: selfie,
      locations: locationsSnapshot,
      eventTime: now,
    );
    if (!success) return;

    _timer?.cancel();
    _timer = null;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    isPunchedIn.value = false;
    _trackingStopped = false;

    punchOutTime.value = now;
    if (punchInTime.value != null) {
      remainingSeconds.value = now.difference(punchInTime.value!).inSeconds;
    }
    isPunchOutLocked.value = true;
    await LocationStorage.savePunchOutTime(now);

    await LocationBackgroundService.stop();
    await refreshStoredLocations();
  }

  String get timerText {
    final total = remainingSeconds.value;
    final hours = (total ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (total % 60).toString().padLeft(2, '0');
    return "$hours:$minutes:$seconds";
  }

  String get lastLocationText {
    final sample = lastLocationSample.value;
    if (sample == null) {
      return "Location not captured yet";
    }
    final lat = sample.latitude.toStringAsFixed(5);
    final lng = sample.longitude.toStringAsFixed(5);
    return "$lat, $lng";
  }

  String get internetText {
    return isInternetAvailable.value ? "Internet: Online" : "Internet: Offline";
  }

  Future<File?> _captureSelfieWithPreview({required String actionLabel}) async {
    while (true) {
      final selfie = await _captureSelfie();
      if (selfie == null) return null;
      final confirmed = await _showSelfiePreview(
        file: selfie,
        actionLabel: actionLabel,
      );
      if (confirmed == true) return selfie;
      if (confirmed == false) {
        continue; // Retake
      }
      return null;
    }
  }

  Future<File?> _captureSelfie() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      AppSnack.info(
        'Camera permission',
        'Please allow camera access to capture selfie.',
      );
      return null;
    }
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 75,
      );
      if (picked == null) return null;
      return File(picked.path);
    } catch (_) {
      AppSnack.error('Error', 'Unable to open camera. Please try again.');
      return null;
    }
  }

  Future<bool?> _showSelfiePreview({
    required File file,
    required String actionLabel,
  }) {
    return Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  file,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Use this selfie to $actionLabel?',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: AppText('Retake', color: AppColors.black),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: AppText('Continue', color: AppColors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  /// Submit Todays Attendance API call
  Future<bool> _submitAttendance({
    required String type,
    required File selfie,
    required List<LocationSample> locations,
    required DateTime eventTime,
  }) async {
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return false;
    }

    final todayLocationsPayload = _buildTodayLocationsPayload(
      type == 'in' ? const [] : locations,
    );
    final currentLocationPayload = await _buildCurrentLocationPayload(
      eventTime,
    );

    final formData = FormData.fromMap({
      'user_id': userId,
      'type': type,
      'date': _formatAttendanceDate(eventTime),
      'time': _formatAttendanceTime(eventTime),
      'today_locations': jsonEncode(todayLocationsPayload),
      'location': jsonEncode(currentLocationPayload),
      'photo': await MultipartFile.fromFile(
        selfie.path,
        filename: selfie.path.split('/').last,
      ),
    });

    final response = await homeService.submitAttendanceAPI(formData: formData);
    return response.fold((l) {
      AppSnack.error('Error', l);
      return false;
    }, (r) => r);
  }

  String _formatAttendanceDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  String _formatAttendanceTime(DateTime date) {
    int hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  List<Map<String, dynamic>> _buildTodayLocationsPayload(
    List<LocationSample> locations,
  ) {
    final payload = <Map<String, dynamic>>[];

    for (final item in locations) {
      payload.add({
        'lat': item.latitude,
        'lng': item.longitude,
        'time': _formatLocationTimestamp(item.capturedAt),
      });
    }

    return payload;
  }

  Future<List<Map<String, dynamic>>> _buildCurrentLocationPayload(
    DateTime eventTime,
  ) async {
    final sample = lastLocationSample.value;
    if (sample != null) {
      return [
        {
          'lat': sample.latitude,
          'lng': sample.longitude,
          'time': _formatLocationTimestamp(sample.capturedAt),
        },
      ];
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final capturedAt = (position.timestamp).toLocal();
      return [
        {
          'lat': position.latitude,
          'lng': position.longitude,
          'time': _formatAttendanceTime(capturedAt),
        },
      ];
    } catch (_) {
      return [
        {'lat': '', 'lng': '', 'time': _formatLocationTimestamp(eventTime)},
      ];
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

  Future<void> updateLocationInterval(int minutes) async {
    locationIntervalMinutes.value = minutes;
    if (!isPunchedIn.value) return;
    final effectiveInterval = await LocationBackgroundService.start(
      intervalMinutes: minutes,
    );
    locationIntervalMinutes.value = effectiveInterval;
  }

  Future<bool> _ensureLocationReady() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    isLocationServiceEnabled.value = serviceEnabled;
    if (!serviceEnabled) {
      AppSnack.error(
        "Location disabled",
        "Turn on location services to capture punch-in movement.",
      );
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      hasLocationPermission.value = false;
      AppSnack.error(
        "Permission required",
        "Allow location permission to capture punch-in movement.",
      );
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      hasLocationPermission.value = false;
      AppSnack.error(
        "Permission required",
        "Please enable location permission from app settings.",
      );
      await openAppSettings();
      return false;
    }

    if (Platform.isAndroid || Platform.isIOS) {
      final alwaysStatus = await Permission.locationAlways.status;
      if (!alwaysStatus.isGranted) {
        final request = await Permission.locationAlways.request();
        if (!request.isGranted) {
          hasLocationPermission.value = false;
          AppSnack.error(
            "Allow background location",
            "Set location to Allow all the time for punch-in tracking.",
          );
          return false;
        }
      }
    }

    hasLocationPermission.value = true;
    return true;
  }

  Future<void> refreshStoredLocations() async {
    final list = await LocationStorage.load();
    capturedLocations.assignAll(list);
    lastLocationSample.value = list.isNotEmpty ? list.last : null;
  }

  Future<void> _restorePunchInState() async {
    if (isPunchOutLocked.value) return;
    final stored = await LocationStorage.loadPunchInTime();
    if (stored == null) return;

    if (!_isSameDay(stored, DateTime.now())) {
      await LocationStorage.clearPunchInTime();
      await LocationStorage.clearPunchOutTime();
      await _resetDailyLocations();
      return;
    }

    _startPunchInSessionFrom(stored);
  }

  Future<void> _restorePunchOutState() async {
    final stored = await LocationStorage.loadPunchOutTime();
    if (stored == null) {
      isPunchOutLocked.value = false;
      return;
    }

    final now = DateTime.now();
    final sameDay =
        stored.year == now.year &&
        stored.month == now.month &&
        stored.day == now.day;

    if (sameDay) {
      punchOutTime.value = stored;
      isPunchOutLocked.value = true;
      isPunchedIn.value = false;
      _timer?.cancel();
      _timer = null;
      _refreshTimer?.cancel();
      _refreshTimer = null;
      await LocationBackgroundService.stop();
      final storedIn = await LocationStorage.loadPunchInTime();
      if (storedIn != null && _isSameDay(storedIn, stored)) {
        remainingSeconds.value = stored.difference(storedIn).inSeconds;
      } else {
        remainingSeconds.value = 0;
      }
    } else {
      punchOutTime.value = null;
      isPunchOutLocked.value = false;
      remainingSeconds.value = 0;
      await _resetDailyLocations();
      await LocationStorage.clearPunchOutTime();
    }
  }

  Future<void> _captureImmediateLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      final capturedAt = (position.timestamp).toLocal();
      await LocationStorage.add(
        LocationSample(
          capturedAt: capturedAt,
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
      await refreshStoredLocations();
    } catch (_) {}
  }

  void _startPunchInSessionFrom(DateTime start) {
    if (isPunchOutLocked.value) {
      isPunchedIn.value = false;
      return;
    }
    final punchedOutAt = punchOutTime.value;
    if (punchedOutAt != null && _isSameDay(punchedOutAt, start)) {
      isPunchedIn.value = false;
      return;
    }
    punchInTime.value = start;
    isPunchedIn.value = true;
    _trackingStopped = false;
    final elapsed = DateTime.now().difference(start);
    if (elapsed > LocationBackgroundService.maxTrackingDuration) {
      unawaited(_handleMaxTrackingReached());
    }
    remainingSeconds.value = elapsed.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final active = punchInTime.value;
      if (active == null) return;
      _updateRemainingFrom(active);
    });
    _startRefreshTimer();
  }

  Future<void> _resetDailyLocations() async {
    await LocationStorage.clear();
    capturedLocations.clear();
    lastLocationSample.value = null;
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      if (!isPunchedIn.value) return;
      await refreshStoredLocations();
      await _refreshConnectivity();
    });
  }

  Future<void> _refreshConnectivity() async {
    final connectivityList = await Connectivity().checkConnectivity();
    isInternetAvailable.value = connectivityList.any(
      (result) => result != ConnectivityResult.none,
    );
  }

  @override
  void onClose() {
    _timer?.cancel();
    _refreshTimer?.cancel();
    _connectivitySub?.cancel();
    super.onClose();
  }

  void _updateRemainingFrom(DateTime start) {
    final elapsed = DateTime.now().difference(start);
    if (elapsed > LocationBackgroundService.maxTrackingDuration) {
      unawaited(_handleMaxTrackingReached());
    }
    remainingSeconds.value = elapsed.inSeconds;
  }

  Future<void> _handleMaxTrackingReached() async {
    if (!isPunchedIn.value || _trackingStopped) return;
    _trackingStopped = true;
    await LocationBackgroundService.stop();
  }
}
