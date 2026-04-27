// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_product_search.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderProductSearchResponse _$OrderProductSearchResponseFromJson(
  Map<String, dynamic> json,
) => OrderProductSearchResponse(
  status: json['status'] as String?,
  msg: json['msg'] as String?,
  productData:
      (json['productData'] as List<dynamic>?)
          ?.map((e) => OrderProductApiItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$OrderProductSearchResponseToJson(
  OrderProductSearchResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'productData': instance.productData,
};

OrderProductApiItem _$OrderProductApiItemFromJson(Map<String, dynamic> json) =>
    OrderProductApiItem(
      productId: json['product_id'] as String?,
      variantId: json['variant_id'] as String?,
      productName: json['product_name'] as String?,
      packSize: json['pack_size'] as String?,
      categoryName: json['category_name'] as String?,
      price: json['price'] as num?,
      stock: (json['stock'] as num?)?.toInt(),
      gstRate: json['gst_rate'] as num?,
      gstAmount: json['gst_amount'] as num?,
      priceWithGst: json['price_with_gst'] as num?,
    );

Map<String, dynamic> _$OrderProductApiItemToJson(
  OrderProductApiItem instance,
) => <String, dynamic>{
  'product_id': instance.productId,
  'variant_id': instance.variantId,
  'product_name': instance.productName,
  'pack_size': instance.packSize,
  'category_name': instance.categoryName,
  'price': instance.price,
  'stock': instance.stock,
  'gst_rate': instance.gstRate,
  'gst_amount': instance.gstAmount,
  'price_with_gst': instance.priceWithGst,
};
