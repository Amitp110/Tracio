import 'package:json_annotation/json_annotation.dart';

part 'order_product_search.g.dart';

@JsonSerializable()
class OrderProductSearchResponse {
  final String? status;
  final String? msg;
  final List<OrderProductApiItem> productData;

  const OrderProductSearchResponse({
    this.status,
    this.msg,
    this.productData = const [],
  });

  factory OrderProductSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderProductSearchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OrderProductSearchResponseToJson(this);
}

@JsonSerializable()
class OrderProductApiItem {
  @JsonKey(name: 'product_id')
  final String? productId;
  @JsonKey(name: 'variant_id')
  final String? variantId;
  @JsonKey(name: 'product_name')
  final String? productName;
  @JsonKey(name: 'pack_size')
  final String? packSize;
  @JsonKey(name: 'category_name')
  final String? categoryName;
  final num? price;
  final int? stock;
  @JsonKey(name: 'gst_rate')
  final num? gstRate;
  @JsonKey(name: 'gst_amount')
  final num? gstAmount;
  @JsonKey(name: 'price_with_gst')
  final num? priceWithGst;

  const OrderProductApiItem({
    this.productId,
    this.variantId,
    this.productName,
    this.packSize,
    this.categoryName,
    this.price,
    this.stock,
    this.gstRate,
    this.gstAmount,
    this.priceWithGst,
  });

  factory OrderProductApiItem.fromJson(Map<String, dynamic> json) =>
      _$OrderProductApiItemFromJson(json);

  Map<String, dynamic> toJson() => _$OrderProductApiItemToJson(this);
}
