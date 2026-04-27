import 'package:json_annotation/json_annotation.dart';

part 'home_dashboard_response.g.dart';

@JsonSerializable()
class HomeDashboardResponse {
  final String? status;
  final String? msg;
  final HomeDashboardData? data;

  const HomeDashboardResponse({this.status, this.msg, this.data});

  factory HomeDashboardResponse.fromJson(Map<String, dynamic> json) =>
      _$HomeDashboardResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HomeDashboardResponseToJson(this);
}

@JsonSerializable()
class HomeDashboardData {
  @JsonKey(name: 'today_attendance')
  final TodayAttendance? todayAttendance;
  @JsonKey(name: 'last_5_days_attendance')
  final List<AttendanceDayEntry> last5DaysAttendance;
  @JsonKey(name: 'total_orders')
  final int totalOrders;
  @JsonKey(name: 'total_visits')
  final int totalVisits;
  @JsonKey(name: 'total_collection_amount')
  final int totalCollectionAmount;
  @JsonKey(name: 'total_expense_amount')
  final int totalExpenseAmount;

  const HomeDashboardData({
    this.todayAttendance,
    this.last5DaysAttendance = const [],
    this.totalOrders = 0,
    this.totalVisits = 0,
    this.totalCollectionAmount = 0,
    this.totalExpenseAmount = 0,
  });

  factory HomeDashboardData.fromJson(Map<String, dynamic> json) =>
      _$HomeDashboardDataFromJson(json);

  Map<String, dynamic> toJson() => _$HomeDashboardDataToJson(this);
}

@JsonSerializable()
class TodayAttendance {
  final String? date;
  @JsonKey(name: 'in_time')
  final String? inTime;
  @JsonKey(name: 'out_time')
  final String? outTime;
  final String? status;

  const TodayAttendance({
    this.date,
    this.inTime,
    this.outTime,
    this.status,
  });

  factory TodayAttendance.fromJson(Map<String, dynamic> json) =>
      _$TodayAttendanceFromJson(json);

  Map<String, dynamic> toJson() => _$TodayAttendanceToJson(this);
}

@JsonSerializable()
class AttendanceDayEntry {
  final String? date;
  @JsonKey(name: 'in_time')
  final String? inTime;
  @JsonKey(name: 'out_time')
  final String? outTime;
  @JsonKey(name: 'total_hours')
  final String? totalHours;
  final String? status;

  const AttendanceDayEntry({
    this.date,
    this.inTime,
    this.outTime,
    this.totalHours,
    this.status,
  });

  factory AttendanceDayEntry.fromJson(Map<String, dynamic> json) =>
      _$AttendanceDayEntryFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceDayEntryToJson(this);
}
