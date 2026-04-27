// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'state_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StateItem _$StateItemFromJson(Map<String, dynamic> json) => StateItem(
  id: json['id'] as String,
  stateName: json['state_name'] as String,
  stateAbbr: json['state_abbr'] as String,
  stateCode: json['state_code'] as String,
);

Map<String, dynamic> _$StateItemToJson(StateItem instance) => <String, dynamic>{
  'id': instance.id,
  'state_name': instance.stateName,
  'state_abbr': instance.stateAbbr,
  'state_code': instance.stateCode,
};
