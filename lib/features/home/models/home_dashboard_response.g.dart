// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_dashboard_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeDashboardResponse _$HomeDashboardResponseFromJson(
  Map<String, dynamic> json,
) => HomeDashboardResponse(
  status: json['status'] as String?,
  msg: json['msg'] as String?,
  data: json['data'] == null
      ? null
      : HomeDashboardData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HomeDashboardResponseToJson(
  HomeDashboardResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

HomeDashboardData _$HomeDashboardDataFromJson(Map<String, dynamic> json) =>
    HomeDashboardData(
      todayAttendance: json['today_attendance'] == null
          ? null
          : TodayAttendance.fromJson(
              json['today_attendance'] as Map<String, dynamic>,
            ),
      last5DaysAttendance:
          (json['last_5_days_attendance'] as List<dynamic>?)
              ?.map(
                (e) => AttendanceDayEntry.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      totalVisits: (json['total_visits'] as num?)?.toInt() ?? 0,
      totalCollectionAmount:
          (json['total_collection_amount'] as num?)?.toInt() ?? 0,
      totalExpenseAmount: (json['total_expense_amount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$HomeDashboardDataToJson(HomeDashboardData instance) =>
    <String, dynamic>{
      'today_attendance': instance.todayAttendance,
      'last_5_days_attendance': instance.last5DaysAttendance,
      'total_orders': instance.totalOrders,
      'total_visits': instance.totalVisits,
      'total_collection_amount': instance.totalCollectionAmount,
      'total_expense_amount': instance.totalExpenseAmount,
    };

TodayAttendance _$TodayAttendanceFromJson(Map<String, dynamic> json) =>
    TodayAttendance(
      date: json['date'] as String?,
      inTime: json['in_time'] as String?,
      outTime: json['out_time'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$TodayAttendanceToJson(TodayAttendance instance) =>
    <String, dynamic>{
      'date': instance.date,
      'in_time': instance.inTime,
      'out_time': instance.outTime,
      'status': instance.status,
    };

AttendanceDayEntry _$AttendanceDayEntryFromJson(Map<String, dynamic> json) =>
    AttendanceDayEntry(
      date: json['date'] as String?,
      inTime: json['in_time'] as String?,
      outTime: json['out_time'] as String?,
      totalHours: json['total_hours'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$AttendanceDayEntryToJson(AttendanceDayEntry instance) =>
    <String, dynamic>{
      'date': instance.date,
      'in_time': instance.inTime,
      'out_time': instance.outTime,
      'total_hours': instance.totalHours,
      'status': instance.status,
    };
