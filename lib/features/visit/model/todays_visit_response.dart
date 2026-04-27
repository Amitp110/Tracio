import 'package:json_annotation/json_annotation.dart';

part 'todays_visit_response.g.dart';

@JsonSerializable()
class TodaysVisitResponse {
  final String? status;
  final String? msg;
  final List<TodaysVisitItem> data;

  const TodaysVisitResponse({
    this.status,
    this.msg,
    this.data = const [],
  });

  factory TodaysVisitResponse.fromJson(Map<String, dynamic> json) =>
      _$TodaysVisitResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysVisitResponseToJson(this);
}

@JsonSerializable()
class TodaysVisitItem {
  final String? id;
  @JsonKey(name: 'user_id')
  final String? userId;
  @JsonKey(name: 'visit_for')
  final String? visitFor;
  @JsonKey(name: 'visit_type_id')
  final String? visitTypeId;
  @JsonKey(name: 'visit_to_id')
  final String? visitToId;
  @JsonKey(name: 'visit_notes')
  final String? visitNotes;
  @JsonKey(name: 'visit_image')
  final String? visitImage;
  @JsonKey(name: 'next_followup_date')
  final String? nextFollowupDate;
  final String? location;
  @JsonKey(name: 'visit_datetime')
  final String? visitDatetime;
  @JsonKey(name: 'type_name')
  final String? typeName;
  @JsonKey(name: 'visit_to_name')
  final String? visitToName;

  const TodaysVisitItem({
    this.id,
    this.userId,
    this.visitFor,
    this.visitTypeId,
    this.visitToId,
    this.visitNotes,
    this.visitImage,
    this.nextFollowupDate,
    this.location,
    this.visitDatetime,
    this.typeName,
    this.visitToName,
  });

  factory TodaysVisitItem.fromJson(Map<String, dynamic> json) =>
      _$TodaysVisitItemFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysVisitItemToJson(this);
}
