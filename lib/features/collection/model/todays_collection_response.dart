import 'package:json_annotation/json_annotation.dart';

part 'todays_collection_response.g.dart';

@JsonSerializable()
class TodaysCollectionResponse {
  final String? status;
  final String? msg;
  final List<TodaysCollectionItem> data;

  const TodaysCollectionResponse({this.status, this.msg, this.data = const []});

  factory TodaysCollectionResponse.fromJson(Map<String, dynamic> json) =>
      _$TodaysCollectionResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysCollectionResponseToJson(this);
}

@JsonSerializable()
class TodaysCollectionItem {
  final String? id;
  @JsonKey(name: 'user_id')
  final String? userId;
  @JsonKey(name: 'distributor_id')
  final String? distributorId;
  final String? amount;
  final String? paymode;
  final String? remark;
  final String? location;
  @JsonKey(name: 'collection_image')
  final String? collectionImage;
  final String? status;
  @JsonKey(name: 'reject_remark')
  final String? rejectRemark;
  final String? datetime;
  @JsonKey(name: 'business_name')
  final String? businessName;
  @JsonKey(name: 'owner_name')
  final String? ownerName;

  const TodaysCollectionItem({
    this.id,
    this.userId,
    this.distributorId,
    this.amount,
    this.paymode,
    this.remark,
    this.location,
    this.collectionImage,
    this.status,
    this.rejectRemark,
    this.datetime,
    this.businessName,
    this.ownerName,
  });

  factory TodaysCollectionItem.fromJson(Map<String, dynamic> json) =>
      _$TodaysCollectionItemFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysCollectionItemToJson(this);
}
