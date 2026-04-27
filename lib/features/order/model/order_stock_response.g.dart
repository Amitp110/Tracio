// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_stock_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderStockResponse _$OrderStockResponseFromJson(Map<String, dynamic> json) =>
    OrderStockResponse(
      status: json['status'] as String?,
      msg: json['msg'] as String?,
      data: json['data'] == null
          ? null
          : OrderStockData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$OrderStockResponseToJson(OrderStockResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'msg': instance.msg,
      'data': instance.data,
    };

OrderStockData _$OrderStockDataFromJson(Map<String, dynamic> json) =>
    OrderStockData(
      productId: (json['product_id'] as num?)?.toInt(),
      variantId: (json['variant_id'] as num?)?.toInt(),
      productName: json['product_name'] as String?,
      packSize: json['pack_size'] as String?,
      totalStock: (json['total_stock'] as num?)?.toInt() ?? 0,
      warehouses:
          (json['warehouses'] as List<dynamic>?)
              ?.map((e) => OrderWarehouse.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

Map<String, dynamic> _$OrderStockDataToJson(OrderStockData instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'variant_id': instance.variantId,
      'product_name': instance.productName,
      'pack_size': instance.packSize,
      'total_stock': instance.totalStock,
      'warehouses': instance.warehouses,
    };

OrderWarehouse _$OrderWarehouseFromJson(Map<String, dynamic> json) =>
    OrderWarehouse(
      warehouseId: json['warehouse_id'] as String?,
      warehouseName: json['warehouse_name'] as String?,
      state: json['state'] as String?,
      district: json['district'] as String?,
      tehsil: json['tehsil'] as String?,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$OrderWarehouseToJson(OrderWarehouse instance) =>
    <String, dynamic>{
      'warehouse_id': instance.warehouseId,
      'warehouse_name': instance.warehouseName,
      'state': instance.state,
      'district': instance.district,
      'tehsil': instance.tehsil,
      'stock': instance.stock,
    };
