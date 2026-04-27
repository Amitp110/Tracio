import 'package:json_annotation/json_annotation.dart';

part 'expense_api_models.g.dart';

@JsonSerializable()
class ExpenseListResponse {
  final String? status;
  final String? msg;
  final List<ExpenseApiItem> data;

  const ExpenseListResponse({this.status, this.msg, this.data = const []});

  factory ExpenseListResponse.fromJson(Map<String, dynamic> json) =>
      _$ExpenseListResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseListResponseToJson(this);
}

@JsonSerializable()
class ExpenseApiItem {
  final String? id;
  @JsonKey(name: 'expense_type_id')
  final String? expenseTypeId;
  @JsonKey(name: 'expense_type_name')
  final String? expenseTypeName;
  final String? title;
  @JsonKey(name: 'transport_mode')
  final String? transportMode;
  @JsonKey(name: 'start_km')
  final String? startKm;
  @JsonKey(name: 'end_km')
  final String? endKm;
  @JsonKey(name: 'total_km')
  final String? totalKm;
  final String? remark;
  @JsonKey(name: 'expense_datetime')
  final String? expenseDatetime;
  final String? location;
  @JsonKey(name: 'user_id')
  final String? userId;
  final String? datetime;
  @JsonKey(name: 'expense_images')
  final List<String> expenseImages;
  final String? status;
  @JsonKey(name: 'is_active')
  final String? isActive;
  final String? amount;

  const ExpenseApiItem({
    this.id,
    this.expenseTypeId,
    this.expenseTypeName,
    this.title,
    this.transportMode,
    this.startKm,
    this.endKm,
    this.totalKm,
    this.remark,
    this.expenseDatetime,
    this.location,
    this.userId,
    this.datetime,
    this.expenseImages = const [],
    this.status,
    this.isActive,
    this.amount,
  });

  factory ExpenseApiItem.fromJson(Map<String, dynamic> json) =>
      _$ExpenseApiItemFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseApiItemToJson(this);
}
