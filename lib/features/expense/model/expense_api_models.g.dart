// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseListResponse _$ExpenseListResponseFromJson(Map<String, dynamic> json) =>
    ExpenseListResponse(
      status: json['status'] as String?,
      msg: json['msg'] as String?,
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => ExpenseApiItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ExpenseListResponseToJson(
  ExpenseListResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

ExpenseApiItem _$ExpenseApiItemFromJson(Map<String, dynamic> json) =>
    ExpenseApiItem(
      id: json['id'] as String?,
      expenseTypeId: json['expense_type_id'] as String?,
      expenseTypeName: json['expense_type_name'] as String?,
      title: json['title'] as String?,
      transportMode: json['transport_mode'] as String?,
      startKm: json['start_km'] as String?,
      endKm: json['end_km'] as String?,
      totalKm: json['total_km'] as String?,
      remark: json['remark'] as String?,
      expenseDatetime: json['expense_datetime'] as String?,
      location: json['location'] as String?,
      userId: json['user_id'] as String?,
      datetime: json['datetime'] as String?,
      expenseImages:
          (json['expense_images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      status: json['status'] as String?,
      isActive: json['is_active'] as String?,
      amount: json['amount'] as String?,
    );

Map<String, dynamic> _$ExpenseApiItemToJson(ExpenseApiItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'expense_type_id': instance.expenseTypeId,
      'expense_type_name': instance.expenseTypeName,
      'title': instance.title,
      'transport_mode': instance.transportMode,
      'start_km': instance.startKm,
      'end_km': instance.endKm,
      'total_km': instance.totalKm,
      'remark': instance.remark,
      'expense_datetime': instance.expenseDatetime,
      'location': instance.location,
      'user_id': instance.userId,
      'datetime': instance.datetime,
      'expense_images': instance.expenseImages,
      'status': instance.status,
      'is_active': instance.isActive,
      'amount': instance.amount,
    };
