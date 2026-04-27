// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileResponse _$ProfileResponseFromJson(Map<String, dynamic> json) =>
    ProfileResponse(
      status: json['status'] as String?,
      msg: json['msg'] as String?,
      data: json['data'] == null
          ? null
          : ProfileData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProfileResponseToJson(ProfileResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'msg': instance.msg,
      'data': instance.data,
    };

ProfileData _$ProfileDataFromJson(Map<String, dynamic> json) => ProfileData(
  userId: json['user_id'] as String?,
  name: json['name'] as String?,
  contactNo: json['contact_no'] as String?,
  contactNoAlt: json['contact_no_alt'] as String?,
  email: json['email'] as String?,
  profilePic: json['profile_pic'] as String?,
  reportingManager: json['reporting_manager'] as String?,
  regDate: json['reg_date'] as String?,
  monthlySummary: json['monthly_summary'] == null
      ? null
      : MonthlySummary.fromJson(
          json['monthly_summary'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ProfileDataToJson(ProfileData instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'name': instance.name,
      'contact_no': instance.contactNo,
      'contact_no_alt': instance.contactNoAlt,
      'email': instance.email,
      'profile_pic': instance.profilePic,
      'reporting_manager': instance.reportingManager,
      'reg_date': instance.regDate,
      'monthly_summary': instance.monthlySummary,
    };

MonthlySummary _$MonthlySummaryFromJson(Map<String, dynamic> json) =>
    MonthlySummary(
      month: json['month'] as String?,
      year: json['year'] as String?,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      totalVisits: (json['total_visits'] as num?)?.toInt() ?? 0,
      totalCollectionAmount:
          (json['total_collection_amount'] as num?)?.toInt() ?? 0,
      totalExpenseAmount: (json['total_expense_amount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$MonthlySummaryToJson(MonthlySummary instance) =>
    <String, dynamic>{
      'month': instance.month,
      'year': instance.year,
      'total_orders': instance.totalOrders,
      'total_visits': instance.totalVisits,
      'total_collection_amount': instance.totalCollectionAmount,
      'total_expense_amount': instance.totalExpenseAmount,
    };
