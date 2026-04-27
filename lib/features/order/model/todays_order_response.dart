import 'package:json_annotation/json_annotation.dart';

part 'todays_order_response.g.dart';

@JsonSerializable()
class TodaysOrderResponse {
  final String? status;
  final String? msg;
  final List<TodaysOrderItem> data;

  const TodaysOrderResponse({
    this.status,
    this.msg,
    this.data = const [],
  });

  factory TodaysOrderResponse.fromJson(Map<String, dynamic> json) =>
      _$TodaysOrderResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysOrderResponseToJson(this);
}

@JsonSerializable()
class TodaysOrderItem {
  final String? id;
  @JsonKey(name: 'user_id')
  final String? userId;
  @JsonKey(name: 'distributor_id')
  final String? distributorId;
  @JsonKey(name: 'order_date')
  final String? orderDate;
  @JsonKey(name: 'order_time')
  final String? orderTime;
  @JsonKey(name: 'sub_total')
  final String? subTotal;
  @JsonKey(name: 'total_sgst')
  final String? totalSgst;
  @JsonKey(name: 'total_cgst')
  final String? totalCgst;
  @JsonKey(name: 'total_igst')
  final String? totalIgst;
  @JsonKey(name: 'total_amount')
  final String? totalAmount;
  @JsonKey(name: 'order_status')
  final String? orderStatus;
  final String? location;
  final String? datetime;
  @JsonKey(name: 'business_name')
  final String? businessName;
  final List<TodaysOrderItemLine> items;

  const TodaysOrderItem({
    this.id,
    this.userId,
    this.distributorId,
    this.orderDate,
    this.orderTime,
    this.subTotal,
    this.totalSgst,
    this.totalCgst,
    this.totalIgst,
    this.totalAmount,
    this.orderStatus,
    this.location,
    this.datetime,
    this.businessName,
    this.items = const [],
  });

  factory TodaysOrderItem.fromJson(Map<String, dynamic> json) =>
      _$TodaysOrderItemFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysOrderItemToJson(this);
}

@JsonSerializable()
class TodaysOrderItemLine {
  @JsonKey(name: 'order_item_id')
  final String? orderItemId;
  @JsonKey(name: 'product_id')
  final String? productId;
  @JsonKey(name: 'variant_id')
  final String? variantId;
  final String? qty;
  final String? price;
  @JsonKey(name: 'gst_rate')
  final String? gstRate;
  @JsonKey(name: 'tot_amount')
  final String? totalAmount;
  @JsonKey(name: 'product_name')
  final String? productName;
  @JsonKey(name: 'pack_size')
  final String? packSize;

  const TodaysOrderItemLine({
    this.orderItemId,
    this.productId,
    this.variantId,
    this.qty,
    this.price,
    this.gstRate,
    this.totalAmount,
    this.productName,
    this.packSize,
  });

  factory TodaysOrderItemLine.fromJson(Map<String, dynamic> json) =>
      _$TodaysOrderItemLineFromJson(json);

  Map<String, dynamic> toJson() => _$TodaysOrderItemLineToJson(this);
}
