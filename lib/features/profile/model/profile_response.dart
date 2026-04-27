import 'package:json_annotation/json_annotation.dart';

part 'profile_response.g.dart';

@JsonSerializable()
class ProfileResponse {
  final String? status;
  final String? msg;
  final ProfileData? data;

  const ProfileResponse({this.status, this.msg, this.data});

  factory ProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$ProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileResponseToJson(this);
}

@JsonSerializable()
class ProfileData {
  @JsonKey(name: 'user_id')
  final String? userId;
  final String? name;
  @JsonKey(name: 'contact_no')
  final String? contactNo;
  @JsonKey(name: 'contact_no_alt')
  final String? contactNoAlt;
  final String? email;
  @JsonKey(name: 'profile_pic')
  final String? profilePic;
  @JsonKey(name: 'reporting_manager')
  final String? reportingManager;
  @JsonKey(name: 'reg_date')
  final String? regDate;
  @JsonKey(name: 'monthly_summary')
  final MonthlySummary? monthlySummary;

  const ProfileData({
    this.userId,
    this.name,
    this.contactNo,
    this.contactNoAlt,
    this.email,
    this.profilePic,
    this.reportingManager,
    this.regDate,
    this.monthlySummary,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) =>
      _$ProfileDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProfileDataToJson(this);
}

@JsonSerializable()
class MonthlySummary {
  final String? month;
  final String? year;
  @JsonKey(name: 'total_orders', defaultValue: 0)
  final int totalOrders;
  @JsonKey(name: 'total_visits', defaultValue: 0)
  final int totalVisits;
  @JsonKey(name: 'total_collection_amount', defaultValue: 0)
  final int totalCollectionAmount;
  @JsonKey(name: 'total_expense_amount', defaultValue: 0)
  final int totalExpenseAmount;

  const MonthlySummary({
    this.month,
    this.year,
    this.totalOrders = 0,
    this.totalVisits = 0,
    this.totalCollectionAmount = 0,
    this.totalExpenseAmount = 0,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) =>
      _$MonthlySummaryFromJson(json);

  Map<String, dynamic> toJson() => _$MonthlySummaryToJson(this);
}

