import 'package:json_annotation/json_annotation.dart';

part 'order_stock_response.g.dart';

@JsonSerializable()
class OrderStockResponse {
  final String? status;
  final String? msg;
  final OrderStockData? data;

  const OrderStockResponse({this.status, this.msg, this.data});

  factory OrderStockResponse.fromJson(Map<String, dynamic> json) =>
      _$OrderStockResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStockResponseToJson(this);
}

@JsonSerializable()
class OrderStockData {
  @JsonKey(name: 'product_id')
  final int? productId;
  @JsonKey(name: 'variant_id')
  final int? variantId;
  @JsonKey(name: 'product_name')
  final String? productName;
  @JsonKey(name: 'pack_size')
  final String? packSize;
  @JsonKey(name: 'total_stock', defaultValue: 0)
  final int totalStock;
  @JsonKey(defaultValue: [])
  final List<OrderWarehouse> warehouses;

  const OrderStockData({
    this.productId,
    this.variantId,
    this.productName,
    this.packSize,
    this.totalStock = 0,
    this.warehouses = const [],
  });

  factory OrderStockData.fromJson(Map<String, dynamic> json) =>
      _$OrderStockDataFromJson(json);

  Map<String, dynamic> toJson() => _$OrderStockDataToJson(this);
}

@JsonSerializable()
class OrderWarehouse {
  @JsonKey(name: 'warehouse_id')
  final String? warehouseId;
  @JsonKey(name: 'warehouse_name')
  final String? warehouseName;
  final String? state;
  final String? district;
  final String? tehsil;
  @JsonKey(defaultValue: 0)
  final int stock;

  const OrderWarehouse({
    this.warehouseId,
    this.warehouseName,
    this.state,
    this.district,
    this.tehsil,
    this.stock = 0,
  });

  factory OrderWarehouse.fromJson(Map<String, dynamic> json) =>
      _$OrderWarehouseFromJson(json);

  Map<String, dynamic> toJson() => _$OrderWarehouseToJson(this);
}

