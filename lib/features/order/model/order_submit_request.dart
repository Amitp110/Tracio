class OrderSubmitRequest {
  final String userId;
  final String date;
  final String time;
  final String distributorId;
  final List<Map<String, dynamic>> location;
  final List<OrderSubmitProduct> products;

  const OrderSubmitRequest({
    required this.userId,
    required this.date,
    required this.time,
    required this.distributorId,
    required this.location,
    required this.products,
  });

  Map<String, dynamic> toJson() {
    return {
      'userid': userId,
      'date': date,
      'time': time,
      'distid': distributorId,
      'location': location,
      'products': products.map((item) => item.toJson()).toList(),
    };
  }
}

class OrderSubmitProduct {
  final String productId;
  final String variantId;
  final String quantity;
  final String price;
  final String gstRate;
  final String gstAmount;
  final String priceWithGst;

  const OrderSubmitProduct({
    required this.productId,
    required this.variantId,
    required this.quantity,
    required this.price,
    required this.gstRate,
    required this.gstAmount,
    required this.priceWithGst,
  });

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'variant_id': variantId,
      'qty': quantity,
      'price': price,
      'gst_rate': gstRate,
      'gst_amount': gstAmount,
      'price_with_gst': priceWithGst,
    };
  }
}
