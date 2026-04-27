import 'package:json_annotation/json_annotation.dart';

part 'attendance_details_response.g.dart';

@JsonSerializable()
class AttendanceDetailsResponse {
  final String? status;
  final String? msg;
  final List<AttendanceDetailItem> data;

  const AttendanceDetailsResponse({
    this.status,
    this.msg,
    this.data = const [],
  });

  factory AttendanceDetailsResponse.fromJson(Map<String, dynamic> json) =>
      _$AttendanceDetailsResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceDetailsResponseToJson(this);
}

@JsonSerializable()
class AttendanceDetailItem {
  final String? aid;
  @JsonKey(name: 'user_id')
  final String? userId;
  final String? date;
  @JsonKey(name: 'in_time')
  final String? inTime;
  @JsonKey(name: 'in_photo')
  final String? inPhoto;
  @JsonKey(name: 'in_location')
  final String? inLocation;
  @JsonKey(name: 'out_time')
  final String? outTime;
  @JsonKey(name: 'out_photo')
  final String? outPhoto;
  @JsonKey(name: 'out_location')
  final String? outLocation;
  @JsonKey(name: 'today_locations')
  final String? todayLocations;
  @JsonKey(name: 'working_hours')
  final String? workingHours;

  const AttendanceDetailItem({
    this.aid,
    this.userId,
    this.date,
    this.inTime,
    this.inPhoto,
    this.inLocation,
    this.outTime,
    this.outPhoto,
    this.outLocation,
    this.todayLocations,
    this.workingHours,
  });

  factory AttendanceDetailItem.fromJson(Map<String, dynamic> json) =>
      _$AttendanceDetailItemFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceDetailItemToJson(this);
}
