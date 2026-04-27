import 'package:json_annotation/json_annotation.dart';

part 'state_item.g.dart';

@JsonSerializable()
class StateItem {
  final String id;
  @JsonKey(name: 'state_name')
  final String stateName;
  @JsonKey(name: 'state_abbr')
  final String stateAbbr;
  @JsonKey(name: 'state_code')
  final String stateCode;

  const StateItem({
    required this.id,
    required this.stateName,
    required this.stateAbbr,
    required this.stateCode,
  });

  factory StateItem.fromJson(Map<String, dynamic> json) =>
      _$StateItemFromJson(json);

  Map<String, dynamic> toJson() => _$StateItemToJson(this);
}
