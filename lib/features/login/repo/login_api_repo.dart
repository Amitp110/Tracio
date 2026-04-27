import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/core/core.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class LoginApiRepository {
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

  /// login API
  EitherSuccess<Map<String, dynamic>> loginUserAPI({
    required String number,
    required String password,
    required String deviceId,
  }) async {
    try {
      final body = {
        "contact_no": number,
        "password": password,
        // "device_id": deviceId,
      };

      final response = await apiService.postRequest(
        url: ApiEndpoint.login,
        data: body,
        headers: {Headers.contentTypeHeader: Headers.formUrlEncodedContentType},
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : <String, dynamic>{};
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  EitherSuccess<Map<String, dynamic>> sendOTP({
    required String number,
    required String otp,
  }) async {
    try {
      final body = {"contact_no": number, "otp": otp};

      final response = await apiService.postRequest(
        url: ApiEndpoint.sendOTP,
        data: body,
        headers: {Headers.contentTypeHeader: Headers.formUrlEncodedContentType},
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : <String, dynamic>{};
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  EitherSuccess<Map<String, dynamic>> resetPassword({
    required String number,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final body = {
        "contact_no": number,
        "otp": otp,
        "new_password": newPassword,
      };

      final response = await apiService.postRequest(
        url: ApiEndpoint.resetPassword,
        data: body,
        headers: {Headers.contentTypeHeader: Headers.formUrlEncodedContentType},
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : <String, dynamic>{};
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Logout
  EitherSuccess<Map<String, dynamic>> logout({required String userId}) async {
    final body = {"userid": userId};

    try {
      final response = await apiService.postRequest(
        url: ApiEndpoint.logout,
        data: body,
      );

      final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        fromJson: (json) => json,
      );

      // Clear tokens on successful logout
      if (apiResponse.success) {
        return Right(apiResponse.data!);
      } else {
        return Left(apiResponse.message);
      }
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }
}
