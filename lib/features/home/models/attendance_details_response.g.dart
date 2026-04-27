// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_details_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceDetailsResponse _$AttendanceDetailsResponseFromJson(
  Map<String, dynamic> json,
) => AttendanceDetailsResponse(
  status: json['status'] as String?,
  msg: json['msg'] as String?,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => AttendanceDetailItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$AttendanceDetailsResponseToJson(
  AttendanceDetailsResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

AttendanceDetailItem _$AttendanceDetailItemFromJson(
  Map<String, dynamic> json,
) => AttendanceDetailItem(
  aid: json['aid'] as String?,
  userId: json['user_id'] as String?,
  date: json['date'] as String?,
  inTime: json['in_time'] as String?,
  inPhoto: json['in_photo'] as String?,
  inLocation: json['in_location'] as String?,
  outTime: json['out_time'] as String?,
  outPhoto: json['out_photo'] as String?,
  outLocation: json['out_location'] as String?,
  todayLocations: json['today_locations'] as String?,
  workingHours: json['working_hours'] as String?,
);

Map<String, dynamic> _$AttendanceDetailItemToJson(
  AttendanceDetailItem instance,
) => <String, dynamic>{
  'aid': instance.aid,
  'user_id': instance.userId,
  'date': instance.date,
  'in_time': instance.inTime,
  'in_photo': instance.inPhoto,
  'in_location': instance.inLocation,
  'out_time': instance.outTime,
  'out_photo': instance.outPhoto,
  'out_location': instance.outLocation,
  'today_locations': instance.todayLocations,
  'working_hours': instance.workingHours,
};
