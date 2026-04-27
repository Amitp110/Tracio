// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todays_collection_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodaysCollectionResponse _$TodaysCollectionResponseFromJson(
  Map<String, dynamic> json,
) => TodaysCollectionResponse(
  status: json['status'] as String?,
  msg: json['msg'] as String?,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => TodaysCollectionItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$TodaysCollectionResponseToJson(
  TodaysCollectionResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

TodaysCollectionItem _$TodaysCollectionItemFromJson(
  Map<String, dynamic> json,
) => TodaysCollectionItem(
  id: json['id'] as String?,
  userId: json['user_id'] as String?,
  distributorId: json['distributor_id'] as String?,
  amount: json['amount'] as String?,
  paymode: json['paymode'] as String?,
  remark: json['remark'] as String?,
  location: json['location'] as String?,
  collectionImage: json['collection_image'] as String?,
  status: json['status'] as String?,
  rejectRemark: json['reject_remark'] as String?,
  datetime: json['datetime'] as String?,
  businessName: json['business_name'] as String?,
  ownerName: json['owner_name'] as String?,
);

Map<String, dynamic> _$TodaysCollectionItemToJson(
  TodaysCollectionItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'distributor_id': instance.distributorId,
  'amount': instance.amount,
  'paymode': instance.paymode,
  'remark': instance.remark,
  'location': instance.location,
  'collection_image': instance.collectionImage,
  'status': instance.status,
  'reject_remark': instance.rejectRemark,
  'datetime': instance.datetime,
  'business_name': instance.businessName,
  'owner_name': instance.ownerName,
};
