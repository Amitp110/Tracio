class OrderProduct {
  final String id;
  final String variantId;
  final String vendorId;
  final String name;
  final String categoryName;
  final String packSize;
  final int currentStock;
  final double price;
  final double gstRate;
  final double gstAmount;
  final double priceWithGst;

  const OrderProduct({
    required this.id,
    this.variantId = '',
    required this.vendorId,
    required this.name,
    this.categoryName = '',
    this.packSize = '',
    required this.currentStock,
    required this.price,
    required this.gstRate,
    this.gstAmount = 0,
    this.priceWithGst = 0,
  });
}
