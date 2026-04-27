import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/home/models/attendance_details_response.dart';
import 'package:tracivo/features/home/models/attendance_entry.dart';
import 'package:tracivo/features/home/repo/home_api_repo.dart';
import 'package:tracivo/widgets/snack_bar.dart';

class AttendanceDetailsController extends GetxController {
  final homeService = HomeApiRepository();

  final RxString selectedMonth = ''.obs;
  final RxBool isLoading = false.obs;
  final RxList<AttendanceEntry> monthlyAttendance = <AttendanceEntry>[].obs;
  final RxList<AttendanceDetailItem> attendanceItems =
      <AttendanceDetailItem>[].obs;

  List<String> get monthOptions {
    final options = <String>[];
    final now = DateTime.now();
    var cursor = DateTime(2026, 1);
    while (cursor.year < now.year ||
        (cursor.year == now.year && cursor.month <= now.month)) {
      options.add(_monthLabelFromDate(cursor));
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
    return options.reversed.toList();
  }

  @override
  void onInit() {
    selectedMonth.value = _currentMonthLabel();
    if (!monthOptions.contains(selectedMonth.value)) {
      selectedMonth.value = monthOptions.isNotEmpty ? monthOptions.first : '';
    }
    loadAttendanceForSelectedMonth();
    super.onInit();
  }

  void onMonthChanged(String? month) {
    if (month == null) return;
    selectedMonth.value = month;
  }

  int get selectedMonthIndex => monthOptions.indexOf(selectedMonth.value);

  bool get canGoToPreviousMonth => selectedMonthIndex < monthOptions.length - 1;

  bool get canGoToNextMonth => selectedMonthIndex > 0;

  void goToPreviousMonth() {
    if (!canGoToPreviousMonth) return;
    selectedMonth.value = monthOptions[selectedMonthIndex + 1];
    loadAttendanceForSelectedMonth();
  }

  void goToNextMonth() {
    if (!canGoToNextMonth) return;
    selectedMonth.value = monthOptions[selectedMonthIndex - 1];
    loadAttendanceForSelectedMonth();
  }

  List<AttendanceEntry> get currentRows => monthlyAttendance;

  int get totalWorkingDays => currentRows.length;

  int get daysPresent => currentRows.where((e) => e.status == "Present").length;

  int get daysAbsent => currentRows.where((e) => e.status == "Absent").length;

  String get totalWorkingHours {
    int totalSeconds = 0;
    for (final item in attendanceItems) {
      totalSeconds += _parseDurationToSeconds(item.workingHours);
    }
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    return "$h:$m hrs";
  }

  String _currentMonthLabel() {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final now = DateTime.now();
    return "${months[now.month - 1]} ${now.year}";
  }

  DateTime _monthLabelToDate(String label) {
    const months = {
      "Jan": 1,
      "Feb": 2,
      "Mar": 3,
      "Apr": 4,
      "May": 5,
      "Jun": 6,
      "Jul": 7,
      "Aug": 8,
      "Sep": 9,
      "Oct": 10,
      "Nov": 11,
      "Dec": 12,
    };
    final parts = label.split(" ");
    final month = months[parts.first] ?? 1;
    final year = int.tryParse(parts.last) ?? 1970;
    return DateTime(year, month);
  }

  String _monthLabelFromDate(DateTime date) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${months[date.month - 1]} ${date.year}";
  }

  Future<void> loadAttendanceForSelectedMonth() async {
    if (isLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    isLoading.value = true;
    monthlyAttendance.clear();
    attendanceItems.clear();

    try {
      final date = _monthLabelToDate(selectedMonth.value);
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();

      final response = await homeService.getAttendanceAPI(
        userId: userId,
        month: month,
        year: year,
      );
      response.fold((l) => AppSnack.error('Error', l), (r) async {
        attendanceItems.assignAll(r);
        final mapped = r.map(_mapAttendanceEntry).toList();
        mapped.sort((a, b) => b.date.compareTo(a.date));
        monthlyAttendance.assignAll(mapped);
      });
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isLoading.value = false;
    }
  }

  AttendanceEntry _mapAttendanceEntry(AttendanceDetailItem item) {
    final parsedDate = _parseApiDate(item.date);
    final dateLabel = parsedDate == null
        ? (item.date ?? '--')
        : _formatDate(parsedDate);
    final dayLabel = parsedDate == null ? '--' : _dayName(parsedDate.weekday);

    final inTime = _formatTimeOrDash(item.inTime);
    final outTime = _formatTimeOrDash(item.outTime);
    final status = _resolveStatus(item.inTime, item.outTime);

    return AttendanceEntry(
      day: dayLabel,
      date: dateLabel,
      inTime: inTime,
      outTime: outTime,
      status: status,
    );
  }

  String _resolveStatus(String? inTime, String? outTime) {
    final hasIn = inTime != null && inTime.trim().isNotEmpty;
    final hasOut = outTime != null && outTime.trim().isNotEmpty;
    if (!hasIn) return "Absent";
    if (hasIn && !hasOut) return "In";
    return "Present";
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

  String _formatDate(DateTime date) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day.toString().padLeft(2, '0')} "
        "${months[date.month - 1]} ${date.year}";
  }

  String _dayName(int weekday) {
    const names = [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];
    if (weekday < 1 || weekday > 7) return "--";
    return names[weekday - 1];
  }

  String _formatTimeOrDash(String? value) {
    if (value == null || value.trim().isEmpty) return "--";
    final parts = value.trim().split(':');
    if (parts.length < 2) return value.trim();
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return value.trim();
    final isPm = hour >= 12;
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final minuteLabel = minute.toString().padLeft(2, '0');
    return '$hour12:$minuteLabel ${isPm ? 'PM' : 'AM'}';
  }

  int _parseDurationToSeconds(String? value) {
    if (value == null || value.trim().isEmpty) return 0;
    final parts = value.trim().split(':');
    if (parts.length < 2) return 0;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final s = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
    return (h * 3600) + (m * 60) + s;
  }
}
