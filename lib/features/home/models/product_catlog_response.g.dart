// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_catlog_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductCatlogResponse _$ProductCatlogResponseFromJson(
  Map<String, dynamic> json,
) => ProductCatlogResponse(
  status: json['status'] as String?,
  msg: json['msg'] as String?,
  data:
      (json['data'] as List<dynamic>?)
          ?.map((e) => ProductCatlogItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$ProductCatlogResponseToJson(
  ProductCatlogResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

ProductCatlogItem _$ProductCatlogItemFromJson(Map<String, dynamic> json) =>
    ProductCatlogItem(
      id: json['id'] as String?,
      categoryId: json['category_id'] as String?,
      categoryName: json['category_name'] as String?,
      productName: json['product_name'] as String?,
      productDescription: json['product_description'] as String?,
      productImage: json['product_image'] as String?,
      variants:
          (json['variants'] as List<dynamic>?)
              ?.map((e) => ProductVariant.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$ProductCatlogItemToJson(ProductCatlogItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category_id': instance.categoryId,
      'category_name': instance.categoryName,
      'product_name': instance.productName,
      'product_description': instance.productDescription,
      'product_image': instance.productImage,
      'variants': instance.variants,
    };

ProductVariant _$ProductVariantFromJson(Map<String, dynamic> json) =>
    ProductVariant(
      variantId: json['variant_id'] as String?,
      packSize: json['pack_size'] as String?,
      price: json['price'] == null ? 0 : ProductVariant._toInt(json['price']),
    );

Map<String, dynamic> _$ProductVariantToJson(ProductVariant instance) =>
    <String, dynamic>{
      'variant_id': instance.variantId,
      'pack_size': instance.packSize,
      'price': instance.price,
    };
