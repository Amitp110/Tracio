import 'package:json_annotation/json_annotation.dart';

part 'product_catlog_response.g.dart';

@JsonSerializable()
class ProductCatlogResponse {
  final String? status;
  final String? msg;
  @JsonKey(defaultValue: [])
  final List<ProductCatlogItem> data;

  const ProductCatlogResponse({
    this.status,
    this.msg,
    this.data = const [],
  });

  factory ProductCatlogResponse.fromJson(Map<String, dynamic> json) =>
      _$ProductCatlogResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ProductCatlogResponseToJson(this);
}

@JsonSerializable()
class ProductCatlogItem {
  final String? id;
  @JsonKey(name: 'category_id')
  final String? categoryId;
  @JsonKey(name: 'category_name')
  final String? categoryName;
  @JsonKey(name: 'product_name')
  final String? productName;
  @JsonKey(name: 'product_description')
  final String? productDescription;
  @JsonKey(name: 'product_image')
  final String? productImage;
  @JsonKey(defaultValue: [])
  final List<ProductVariant> variants;

  const ProductCatlogItem({
    this.id,
    this.categoryId,
    this.categoryName,
    this.productName,
    this.productDescription,
    this.productImage,
    this.variants = const [],
  });

  factory ProductCatlogItem.fromJson(Map<String, dynamic> json) =>
      _$ProductCatlogItemFromJson(json);

  Map<String, dynamic> toJson() => _$ProductCatlogItemToJson(this);
}

@JsonSerializable()
class ProductVariant {
  @JsonKey(name: 'variant_id')
  final String? variantId;
  @JsonKey(name: 'pack_size')
  final String? packSize;
  @JsonKey(defaultValue: 0, fromJson: _toInt)
  final int price;

  const ProductVariant({
    this.variantId,
    this.packSize,
    this.price = 0,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) =>
      _$ProductVariantFromJson(json);

  Map<String, dynamic> toJson() => _$ProductVariantToJson(this);

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}

