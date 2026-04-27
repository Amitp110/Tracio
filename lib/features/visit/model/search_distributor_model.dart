import 'package:json_annotation/json_annotation.dart';

part 'search_distributor_model.g.dart';

@JsonSerializable()
class SearchDistributorModel {
  @JsonKey(readValue: _readId)
  final String? id;
  @JsonKey(readValue: _readLedgerId)
  final String? ledgerId;
  @JsonKey(readValue: _readBusinessName)
  final String? businessName;
  @JsonKey(readValue: _readOwnerName)
  final String? ownerName;
  @JsonKey(readValue: _readContactNo)
  final String? contactNo;
  @JsonKey(readValue: _readStateName)
  final String? stateName;
  @JsonKey(readValue: _readDistrictName)
  final String? districtName;
  @JsonKey(readValue: _readCityName)
  final String? cityName;
  @JsonKey(readValue: _readVillageName)
  final String? villageName;
  @JsonKey(readValue: _readBalance)
  final int? balance;
  @JsonKey(readValue: _readBalanceType)
  final String? balanceType;

  const SearchDistributorModel({
    this.id,
    this.ledgerId,
    this.businessName,
    this.ownerName,
    this.contactNo,
    this.stateName,
    this.districtName,
    this.cityName,
    this.villageName,
    this.balance,
    this.balanceType,
  });

  factory SearchDistributorModel.fromJson(Map<String, dynamic> json) =>
      _$SearchDistributorModelFromJson(json);

  Map<String, dynamic> toJson() => _$SearchDistributorModelToJson(this);

  String get displayName {
    final business = businessName?.trim();
    if (business != null && business.isNotEmpty) return business;
    return ownerName?.trim() ?? '';
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final str = value.toString();
    return str.isEmpty ? null : str;
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static Object? _readId(Map<dynamic, dynamic> json, String key) {
    return _asString(json['id']);
  }

  static Object? _readLedgerId(Map<dynamic, dynamic> json, String key) {
    return _asString(json['ledger_id'] ?? json['ledgerId']);
  }

  static Object? _readBusinessName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['business_name'] ?? json['businessName']);
  }

  static Object? _readOwnerName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['owner_name'] ?? json['ownerName']);
  }

  static Object? _readContactNo(Map<dynamic, dynamic> json, String key) {
    return _asString(json['contact_no'] ?? json['contactNo']);
  }

  static Object? _readStateName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['state_name'] ?? json['stateName']);
  }

  static Object? _readDistrictName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['district_name'] ?? json['districtName']);
  }

  static Object? _readCityName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['city_name'] ?? json['cityName']);
  }

  static Object? _readVillageName(Map<dynamic, dynamic> json, String key) {
    return _asString(json['village_name'] ?? json['villageName']);
  }

  static Object? _readBalance(Map<dynamic, dynamic> json, String key) {
    return _asInt(json['balance']);
  }

  static Object? _readBalanceType(Map<dynamic, dynamic> json, String key) {
    return _asString(json['balance_type'] ?? json['balanceType']);
  }
}
