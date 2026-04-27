import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

class LocationSample {
  const LocationSample({
    required this.capturedAt,
    required this.latitude,
    required this.longitude,
  });

  final DateTime capturedAt;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    "capturedAt": capturedAt.toIso8601String(),
    "latitude": latitude,
    "longitude": longitude,
  };

  factory LocationSample.fromJson(Map<String, dynamic> json) {
    return LocationSample(
      capturedAt: DateTime.parse(json["capturedAt"] as String),
      latitude: (json["latitude"] as num).toDouble(),
      longitude: (json["longitude"] as num).toDouble(),
    );
  }
}

class LocationStorage {
  static const _key = "punch_in_locations";
  static const _punchInTimeKey = "punch_in_time";
  static const _punchOutTimeKey = "punch_out_time";

  static Future<List<LocationSample>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(LocationSample.fromJson)
        .toList();
  }

  static Future<void> saveAll(List<LocationSample> samples) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(samples.map((e) => e.toJson()).toList());
    await prefs.setString(_key, payload);
  }

  static Future<void> add(LocationSample sample) async {
    final list = await load();
    list.add(sample);
    await saveAll(list);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<LocationSample?> last() async {
    final list = await load();
    if (list.isEmpty) return null;
    return list.last;
  }

  static Future<void> savePunchInTime(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_punchInTimeKey, time.toIso8601String());
  }

  static Future<DateTime?> loadPunchInTime() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_punchInTimeKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static Future<void> clearPunchInTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_punchInTimeKey);
  }

  static Future<void> savePunchOutTime(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_punchOutTimeKey, time.toIso8601String());
  }

  static Future<DateTime?> loadPunchOutTime() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_punchOutTimeKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static Future<void> clearPunchOutTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_punchOutTimeKey);
  }
}

class LocationBackgroundService {
  static const double movementThresholdMeters = 25.0;

  static const int minIntervalMinutes = 30;

  static const Duration maxTrackingDuration = Duration(hours: 10);
  static const String _taskName = "punch_in_location_task";
  static const String _taskId = "punch_in_location_task_id";

  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  }

  static Future<int> start({required int intervalMinutes}) async {
    await initialize();

    final effectiveInterval = intervalMinutes < minIntervalMinutes
        ? minIntervalMinutes
        : intervalMinutes;

    await Workmanager().registerPeriodicTask(
      _taskId,
      _taskName,
      frequency: Duration(minutes: effectiveInterval),
      constraints: Constraints(networkType: NetworkType.not_required),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );

    return effectiveInterval;
  }

  static Future<void> stop() async {
    await Workmanager().cancelByUniqueName(_taskId);
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != LocationBackgroundService._taskName) {
      return true;
    }

    final punchInTime = await LocationStorage.loadPunchInTime();
    if (punchInTime == null) {
      await Workmanager().cancelByUniqueName(LocationBackgroundService._taskId);
      return true;
    }

    final elapsed = DateTime.now().difference(punchInTime);
    if (elapsed > LocationBackgroundService.maxTrackingDuration) {
      await Workmanager().cancelByUniqueName(LocationBackgroundService._taskId);
      return true;
    }

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return true;

    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return true;
    }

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
    } catch (_) {}

    return true;
  });
}