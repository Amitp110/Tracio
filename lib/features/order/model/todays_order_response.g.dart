// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todays_order_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodaysOrderResponse _$TodaysOrderResponseFromJson(Map<String, dynamic> json) =>
    TodaysOrderResponse(
      status: json['status'] as String?,
      msg: json['msg'] as String?,
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => TodaysOrderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TodaysOrderResponseToJson(
  TodaysOrderResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'msg': instance.msg,
  'data': instance.data,
};

TodaysOrderItem _$TodaysOrderItemFromJson(Map<String, dynamic> json) =>
    TodaysOrderItem(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      distributorId: json['distributor_id'] as String?,
      orderDate: json['order_date'] as String?,
      orderTime: json['order_time'] as String?,
      subTotal: json['sub_total'] as String?,
      totalSgst: json['total_sgst'] as String?,
      totalCgst: json['total_cgst'] as String?,
      totalIgst: json['total_igst'] as String?,
      totalAmount: json['total_amount'] as String?,
      orderStatus: json['order_status'] as String?,
      location: json['location'] as String?,
      datetime: json['datetime'] as String?,
      businessName: json['business_name'] as String?,
      items:
          (json['items'] as List<dynamic>?)
              ?.map(
                (e) => TodaysOrderItemLine.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TodaysOrderItemToJson(TodaysOrderItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'distributor_id': instance.distributorId,
      'order_date': instance.orderDate,
      'order_time': instance.orderTime,
      'sub_total': instance.subTotal,
      'total_sgst': instance.totalSgst,
      'total_cgst': instance.totalCgst,
      'total_igst': instance.totalIgst,
      'total_amount': instance.totalAmount,
      'order_status': instance.orderStatus,
      'location': instance.location,
      'datetime': instance.datetime,
      'business_name': instance.businessName,
      'items': instance.items,
    };

TodaysOrderItemLine _$TodaysOrderItemLineFromJson(Map<String, dynamic> json) =>
    TodaysOrderItemLine(
      orderItemId: json['order_item_id'] as String?,
      productId: json['product_id'] as String?,
      variantId: json['variant_id'] as String?,
      qty: json['qty'] as String?,
      price: json['price'] as String?,
      gstRate: json['gst_rate'] as String?,
      totalAmount: json['tot_amount'] as String?,
      productName: json['product_name'] as String?,
      packSize: json['pack_size'] as String?,
    );

Map<String, dynamic> _$TodaysOrderItemLineToJson(
  TodaysOrderItemLine instance,
) => <String, dynamic>{
  'order_item_id': instance.orderItemId,
  'product_id': instance.productId,
  'variant_id': instance.variantId,
  'qty': instance.qty,
  'price': instance.price,
  'gst_rate': instance.gstRate,
  'tot_amount': instance.totalAmount,
  'product_name': instance.productName,
  'pack_size': instance.packSize,
};
