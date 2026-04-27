// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todays_visit_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodaysVisitResponse _$TodaysVisitResponseFromJson(Map<String, dynamic> json) =>
    TodaysVisitResponse(
      status: json['status'] as String?,
      msg: json['msg'] as String?,
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => TodaysVisitItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TodaysVisitResponseToJson(
  TodaysVisitResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

TodaysVisitItem _$TodaysVisitItemFromJson(Map<String, dynamic> json) =>
    TodaysVisitItem(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      visitFor: json['visit_for'] as String?,
      visitTypeId: json['visit_type_id'] as String?,
      visitToId: json['visit_to_id'] as String?,
      visitNotes: json['visit_notes'] as String?,
      visitImage: json['visit_image'] as String?,
      nextFollowupDate: json['next_followup_date'] as String?,
      location: json['location'] as String?,
      visitDatetime: json['visit_datetime'] as String?,
      typeName: json['type_name'] as String?,
      visitToName: json['visit_to_name'] as String?,
    );

Map<String, dynamic> _$TodaysVisitItemToJson(TodaysVisitItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'visit_for': instance.visitFor,
      'visit_type_id': instance.visitTypeId,
      'visit_to_id': instance.visitToId,
      'visit_notes': instance.visitNotes,
      'visit_image': instance.visitImage,
      'next_followup_date': instance.nextFollowupDate,
      'location': instance.location,
      'visit_datetime': instance.visitDatetime,
      'type_name': instance.typeName,
      'visit_to_name': instance.visitToName,
    };
