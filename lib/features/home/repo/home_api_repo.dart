import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/features/home/models/home_dashboard_response.dart';
import 'package:tracivo/features/home/models/attendance_details_response.dart';
import 'package:tracivo/features/home/models/product_catlog_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class HomeApiRepository {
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

  /// Home dashboard API call
  EitherSuccess<HomeDashboardData> getHomeDataAPI({
    required String userId,
  }) async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.home + userId,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is Map
            ? HomeDashboardData.fromJson(
                Map<String, dynamic>.from(data['data'] as Map),
              )
            : const HomeDashboardData();
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Product catlog API call
  EitherSuccess<List<ProductCatlogItem>> getProductCatlogDataAPI() async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.getProductCatlog,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) => ProductCatlogItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <ProductCatlogItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Get All Distributors API call
  EitherSuccess<List<String>> getDistributorsDataAPI({
    required String userId,
  }) async {
    try {
      log("URL --> ${ApiEndpoint.getDistributors + userId}");
      final response = await apiService.getRequest(
        url: ApiEndpoint.getDistributors + userId,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        return Right([]);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  EitherSuccess<bool> submitAttendanceAPI({required FormData formData}) async {
    try {
      final response = await apiService.postRequest(
        url: ApiEndpoint.punchAttendance,
        formData: formData,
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

  /// Attendance details API call
  EitherSuccess<List<AttendanceDetailItem>> getAttendanceAPI({
    required String userId,
    required String month,
    required String year,
  }) async {
    try {
      final formData = FormData.fromMap({
        "user_id": userId,
        "month": month,
        "year": year,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.getAttendance,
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
                    (item) => AttendanceDetailItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <AttendanceDetailItem>[];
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
