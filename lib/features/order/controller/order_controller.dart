import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/features/collection/model/collection_distributor.dart';
import 'package:tracivo/features/order/model/order_item.dart';
import 'package:tracivo/features/order/model/order_product.dart';
import 'package:tracivo/features/order/model/order_submit_request.dart';
import 'package:tracivo/features/order/model/order_stock_response.dart';
import 'package:tracivo/features/order/model/todays_order_response.dart';
import 'package:tracivo/features/order/repo/order_api_repo.dart';
import 'package:tracivo/widgets/snack_bar.dart';

class OrderController extends GetxController {
  final orderService = OrderApiRepository();

  static const int minSearchLength = 3;

  final TextEditingController searchController = TextEditingController();

  final Rxn<CollectionDistributor> selectedVendor =
      Rxn<CollectionDistributor>();
  final RxString vendorQuery = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxList<OrderItem> orderItems = <OrderItem>[].obs;

  final RxBool isDistributorLoading = false.obs;
  final RxList<CollectionDistributor> vendors = <CollectionDistributor>[].obs;

  Timer? _getDistributorDebounce;
  int _distributorRequestToken = 0;

  Timer? _searchProductDebounce;
  final RxString searchProductQuery = ''.obs;
  int _searchproductRequestToken = 0;
  final RxBool isProductsLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isTodaysOrdersLoading = false.obs;
  final RxList<TodaysOrderItem> todaysOrders = <TodaysOrderItem>[].obs;

  final RxList<OrderProduct> products = <OrderProduct>[].obs;
  final RxBool isStockLoading = false.obs;
  final Rxn<OrderStockData> stockDetails = Rxn<OrderStockData>();
  final RxString stockError = ''.obs;

  List<OrderProduct> get filteredProducts {
    final query = _normalizeSearch(searchQuery.value);
    if (selectedVendor.value == null || query.length < minSearchLength) {
      return const [];
    }

    final queryParts = query
        .split(' ')
        .where((part) => part.isNotEmpty)
        .toList();

    return products.where((product) {
      final normalizedName = _normalizeSearch(product.name);
      final matchesQuery = queryParts.every(
        (part) => normalizedName.contains(part),
      );
      return matchesQuery;
    }).toList();
  }

  int get selectedProductCount => orderItems.length;

  int get totalQuantity =>
      orderItems.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      orderItems.fold(0, (sum, item) => sum + item.subTotal);

  double get estimatedGst =>
      orderItems.fold(0, (sum, item) => sum + item.gstAmount);

  double get grandTotal =>
      orderItems.fold(0, (sum, item) => sum + item.grandTotal);

  bool get canSubmit =>
      !isSubmitting.value &&
      selectedVendor.value != null &&
      orderItems.isNotEmpty;

  bool get hasMinSearchQuery =>
      searchQuery.value.trim().length >= minSearchLength;

  bool get hasMinVendorQuery =>
      vendorQuery.value.trim().length >= minSearchLength;

  void selectVendor(CollectionDistributor? vendor) {
    if (selectedVendor.value != null &&
        vendor?.id != null &&
        vendor?.id == selectedVendor.value?.id) {
      return;
    }
    selectedVendor.value = vendor;
    vendorQuery.value = '';
    vendors.clear();
    orderItems.clear();
    clearSearch();
  }

  void clearVendor() {
    _getDistributorDebounce?.cancel();
    selectedVendor.value = null;
    vendorQuery.value = '';
    vendors.clear();
    isDistributorLoading.value = false;
    orderItems.clear();
    clearSearch();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    searchProductOption(value);
  }

  void addProduct(OrderProduct product) {
    final index = orderItems.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.product.variantId == product.variantId,
    );
    if (index >= 0) {
      incrementQuantity(index);
      return;
    }

    orderItems.add(OrderItem(product: product, quantity: 1));
  }

  void incrementQuantity(int index) {
    final item = orderItems[index];
    orderItems[index] = item.copyWith(quantity: item.quantity + 1);
  }

  void decrementQuantity(int index) {
    final item = orderItems[index];
    if (item.quantity == 1) {
      AppSnack.info(
        'Minimum quantity',
        'Quantity cannot be less than 1. Use remove to delete the product.',
      );
      return;
    }
    orderItems[index] = item.copyWith(quantity: item.quantity - 1);
  }

  void removeProduct(int index) {
    orderItems.removeAt(index);
  }

  bool isProductAdded(OrderProduct product) {
    return orderItems.any(
      (item) =>
          item.product.id == product.id &&
          item.product.variantId == product.variantId,
    );
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
  }

  void resetStockDetails() {
    stockDetails.value = null;
    stockError.value = '';
    isStockLoading.value = false;
  }

  Future<void> loadStockAvailability({
    required String productId,
    required String variantId,
  }) async {
    if (isStockLoading.value) return;
    stockDetails.value = null;
    stockError.value = '';
    isStockLoading.value = true;

    final response = await orderService.checkStockAvailableAPI(
      productId: productId,
      variantId: variantId,
    );

    response.fold(
      (l) => stockError.value = l,
      (data) => stockDetails.value = data,
    );

    isStockLoading.value = false;
  }

  String formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  String formatOrderAmount(String? value) {
    final amount = double.tryParse(value ?? '');
    if (amount == null) return value ?? '--';
    return '₹${amount.toStringAsFixed(0)}';
  }

  String formatOrderDateTime(TodaysOrderItem item) {
    final date = item.orderDate;
    final time = item.orderTime;
    if (date == null || time == null) {
      return item.datetime ?? '--';
    }
    final parsed = _parseOrderDateTime('$date $time');
    if (parsed == null) {
      return '${item.orderDate ?? ''} ${item.orderTime ?? ''}';
    }
    return '${_formatDisplayDate(parsed)}, ${_formatDisplayTime(parsed)}';
  }

  String _normalizeSearch(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<void> loadOrders({DateTime? date, int? month, int? year}) async {
    if (isTodaysOrdersLoading.value) return;
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    isTodaysOrdersLoading.value = true;
    todaysOrders.clear();
    try {
      final response = await orderService.getOrdersAPI(
        userId: userId,
        date: date == null ? null : _formatDateForApi(date),
        month: month?.toString().padLeft(2, '0'),
        year: year?.toString(),
      );
      response.fold((l) => AppSnack.error('Error', l), (r) async {
        todaysOrders.assignAll(r);
      });
    } catch (_) {
      AppSnack.error('Error', 'Something went wrong. Please try again later.');
    } finally {
      isTodaysOrdersLoading.value = false;
    }
  }

  Future<void> loadTodaysOrders() async {
    await loadOrders(date: DateTime.now());
  }

  /// Search Distributor
  void distributorSearchOption(String value) async {
    vendorQuery.value = value;
    _getDistributorDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      vendors.clear();
      isDistributorLoading.value = false;
      return;
    }
    if (query.length < minSearchLength) {
      vendors.clear();
      isDistributorLoading.value = false;
      return;
    }

    _getDistributorDebounce = Timer(
      const Duration(milliseconds: 350),
      () async {
        final requestToken = ++_distributorRequestToken;
        isDistributorLoading.value = true;
        final userId = UserDataManager.userId ?? '';
        if (userId.isEmpty) {
          vendors.clear();
          isDistributorLoading.value = false;
          return;
        }

        try {
          final response = await orderService.searchDistributorAPI(
            query: query,
            userId: userId,
          );
          response.fold(
            (l) {
              if (requestToken == _distributorRequestToken) {
                vendors.clear();
              }
            },
            (r) async {
              if (requestToken == _distributorRequestToken) {
                final mapped = r
                    .map(
                      (item) => CollectionDistributor(
                        id: item.id,
                        name: item.displayName,
                        outstandingAmount: (item.balance ?? 0).toDouble(),
                        balanceType: item.balanceType,
                        cityName: item.cityName,
                        villageName: item.villageName,
                        contactNo: item.contactNo,
                      ),
                    )
                    .toList();
                vendors.assignAll(mapped);
              }
            },
          );
        } catch (e) {
          if (requestToken == _distributorRequestToken) {
            vendors.clear();
          }
        } finally {
          if (requestToken == _distributorRequestToken) {
            isDistributorLoading.value = false;
          }
        }
      },
    );
  }

  void searchProductOption(String value) async {
    searchProductQuery.value = value;
    _searchProductDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      products.clear();
      isProductsLoading.value = false;
      return;
    }
    if (query.length < minSearchLength) {
      products.clear();
      isProductsLoading.value = false;
      return;
    }

    _searchProductDebounce = Timer(const Duration(milliseconds: 350), () async {
      final requestToken = ++_searchproductRequestToken;
      isProductsLoading.value = true;

      try {
        final response = await orderService.searchProductAPI(query: query);
        response.fold(
          (l) {
            if (requestToken == _searchproductRequestToken) {
              products.clear();
            }
          },
          (r) async {
            if (requestToken == _searchproductRequestToken) {
              final vendorId = selectedVendor.value?.id ?? '';
              final mapped = r
                  .map(
                    (item) => OrderProduct(
                      id: item.productId ?? '',
                      variantId: item.variantId ?? '',
                      vendorId: vendorId,
                      name: item.productName ?? '',
                      categoryName: item.categoryName ?? '',
                      packSize: item.packSize ?? '',
                      price: (item.price ?? 0).toDouble(),
                      currentStock: (item.stock ?? 0),
                      gstRate: ((item.gstRate ?? 0).toDouble()) / 100,
                      gstAmount: (item.gstAmount ?? 0).toDouble(),
                      priceWithGst: (item.priceWithGst ?? 0).toDouble(),
                    ),
                  )
                  .where((item) => item.id.isNotEmpty)
                  .toList();
              products.assignAll(mapped);
            }
          },
        );
      } catch (e) {
        if (requestToken == _searchproductRequestToken) {
          products.clear();
        }
      } finally {
        if (requestToken == _searchproductRequestToken) {
          isProductsLoading.value = false;
        }
      }
    });
  }

  /// Submit Order
  void submitOrder() {
    if (isSubmitting.value) return;
    if (selectedVendor.value == null) {
      AppSnack.info('Vendor required', 'Please select a vendor first.');
      return;
    }
    if (orderItems.isEmpty) {
      AppSnack.info(
        'Products required',
        'Add at least one product to continue.',
      );
      return;
    }

    _submitOrderAPI();
  }

  Future<void> _submitOrderAPI() async {
    final userId = UserDataManager.userId ?? '';
    if (userId.isEmpty) {
      AppSnack.error('User missing', 'Please login again.');
      return;
    }

    final vendor = selectedVendor.value;
    if (vendor == null) {
      AppSnack.info('Vendor required', 'Please select a vendor first.');
      return;
    }

    isSubmitting.value = true;
    final now = DateTime.now();
    final location = await _buildLocationPayload(now);

    final payload = OrderSubmitRequest(
      userId: userId,
      date: _formatDateForApi(now),
      time: _formatTimeForApi(now),
      distributorId: vendor.id!,
      location: location,
      products: orderItems
          .map(
            (item) => OrderSubmitProduct(
              productId: item.product.id,
              variantId: item.product.variantId,
              quantity: item.quantity.toString(),
              price: item.product.price.toStringAsFixed(2),
              gstRate: (item.product.gstRate * 100).toStringAsFixed(2),
              gstAmount: item.product.gstAmount.toStringAsFixed(2),
              priceWithGst: item.product.priceWithGst.toStringAsFixed(2),
            ),
          )
          .toList(),
    );

    try {
      final response = await orderService.submitOrderAPI(
        payload: payload.toJson(),
      );

      response.fold((l) => AppSnack.error('Error', l), (r) {
        if (r) {
          AppSnack.success(
            'Order ready',
            '${vendor.name} | $totalQuantity qty | ${formatCurrency(grandTotal)}',
          );
          _resetOrderForm();
        }
      });
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<List<Map<String, dynamic>>> _buildLocationPayload(
    DateTime fallbackTime,
  ) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return const [];

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return const [];
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
    final capturedAt = (position.timestamp).toLocal();

    return [
      {
        "lat": position.latitude,
        "lng": position.longitude,
        "time": _formatLocationTimestamp(capturedAt),
        "accuracy": position.accuracy,
      },
    ];
  }

  String _formatLocationTimestamp(DateTime dateTime) {
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute:$second';
  }

  String _formatDateForApi(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day-$month-${date.year}';
  }

  String _formatTimeForApi(DateTime date) {
    int hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  DateTime? _parseOrderDateTime(String value) {
    final parts = value.split(' ');
    if (parts.isEmpty) return null;
    final dateParts = parts[0].split('-');
    if (dateParts.length != 3) return null;
    final year = int.tryParse(dateParts[0]);
    final month = int.tryParse(dateParts[1]);
    final day = int.tryParse(dateParts[2]);
    if (year == null || month == null || day == null) return null;
    int hour = 0;
    int minute = 0;
    int second = 0;
    if (parts.length > 1) {
      final timeParts = parts[1].split(':');
      if (timeParts.length >= 2) {
        hour = int.tryParse(timeParts[0]) ?? 0;
        minute = int.tryParse(timeParts[1]) ?? 0;
        if (timeParts.length > 2) {
          second = int.tryParse(timeParts[2]) ?? 0;
        }
      }
    }
    return DateTime(year, month, day, hour, minute, second);
  }

  String _formatDisplayDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  String _formatDisplayTime(DateTime date) {
    int hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void _resetOrderForm() {
    selectedVendor.value = null;
    vendorQuery.value = '';
    vendors.clear();
    orderItems.clear();
    products.clear();
    clearSearch();
  }
}
