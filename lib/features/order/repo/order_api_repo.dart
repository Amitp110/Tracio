import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/features/order/model/order_product_search.dart';
import 'package:tracivo/features/order/model/order_stock_response.dart';
import 'package:tracivo/features/order/model/todays_order_response.dart';
import 'package:tracivo/features/visit/model/search_distributor_model.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class OrderApiRepository {
  NetworkApiServices apiService = NetworkApiServices.getInstance;

  bool _isSuccess(dynamic data) {
    if (data is Map) {
      final success = data['success'];
      if (success is bool) return success;
      final status = data['status'];
      if (status is String) {
        final normalized = status.toLowerCase();
        return normalized == 'success' || normalized == 'ok';
      }
      if (status is int) return status == 1 || status == 200;
    }
    return false;
  }

  String _messageFromResponse(dynamic data) {
    if (data is Map) {
      final message = data['message'] ?? data['msg'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    return "Something went wrong. Please try again later.";
  }

  /// Search Visit To API call
  EitherSuccess<List<SearchDistributorModel>> searchDistributorAPI({
    required String userId,
    required String query,
  }) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final response = await apiService.getRequest(
        url: "${ApiEndpoint.searchDistributor}/$userId/$encodedQuery",
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {

        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) => SearchDistributorModel.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <SearchDistributorModel>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  EitherSuccess<List<OrderProductApiItem>> searchProductAPI({
    required String query,
  }) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);
      final response = await apiService.getRequest(
        url: "${ApiEndpoint.searchProduct}$encodedQuery",
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) => OrderProductApiItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <OrderProductApiItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  EitherSuccess<bool> submitOrderAPI({
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await apiService.postRequest(
        url: ApiEndpoint.submitOrder,
        data: payload,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        return const Right(true);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Get Stocks Available API
  EitherSuccess<OrderStockData> checkStockAvailableAPI({
    required String productId,
    required String variantId,
  }) async {
    try {
      final formData = FormData.fromMap({
        "product_id": productId,
        "variant_id": variantId,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.getStocks,
        formData: formData,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is Map
            ? OrderStockData.fromJson(
                Map<String, dynamic>.from(data['data'] as Map),
              )
            : null;
        if (payload != null) {
          return Right(payload);
        }
        return Left("Stock data missing in response.");
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Get Today's Orders API call
  EitherSuccess<List<TodaysOrderItem>> getOrdersAPI({
    required String userId,
    String? date,
    String? month,
    String? year,
  }) async {
    try {
      final formData = FormData.fromMap({
        "user_id": userId,
        if (date != null && date.trim().isNotEmpty) "date": date.trim(),
        if (date == null || date.trim().isEmpty) "month": month,
        if (date == null || date.trim().isEmpty) "year": year,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.getOrders,
        formData: formData,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .whereType<Map>()
                  .map(
                    (item) => TodaysOrderItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <TodaysOrderItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }
}
