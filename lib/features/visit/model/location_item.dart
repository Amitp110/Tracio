import 'package:json_annotation/json_annotation.dart';

part 'location_item.g.dart';

@JsonSerializable()
class LocationItem {
  final String id;
  @JsonKey(readValue: _readName)
  final String name;

  const LocationItem({required this.id, required this.name});

  factory LocationItem.fromJson(Map<String, dynamic> json) =>
      _$LocationItemFromJson(json);

  Map<String, dynamic> toJson() => _$LocationItemToJson(this);

  static Object? _readName(Map<dynamic, dynamic> json, String key) {
    return json['district_name'] ??
        json['tehsil_name'] ??
        json['village_name'] ??
        json['visit_type'] ??
        json['type_name'] ??
        json['type'] ??
        json['name'] ??
        '';
  }
}
