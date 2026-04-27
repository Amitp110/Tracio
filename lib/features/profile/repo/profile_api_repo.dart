import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/features/profile/model/profile_response.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class ProfileApiRepository {
  final NetworkApiServices apiService = NetworkApiServices.getInstance;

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
    return 'Something went wrong. Please try again later.';
  }

  EitherSuccess<ProfileData> getProfileDataAPI({required String userId}) async {
    try {
      final formData = FormData.fromMap({'user_id': userId});

      final response = await apiService.postRequest(
        url: ApiEndpoint.getProfile,
        formData: formData,
      );

      log("URL --> ${ApiEndpoint.getProfile}");
      log("Body --> $formData");

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      log("Data --> $data");
      if (success) {
        final payload = data is Map && data['data'] is Map
            ? ProfileData.fromJson(
                Map<String, dynamic>.from(data['data'] as Map),
              )
            : null;
        if (payload != null) {
          return Right(payload);
        }
        return Left('User data missing in response.');
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (_) {
      return Left('Something went wrong. Please try again later.');
    }
  }

  EitherSuccess<String> changeProfileAPI({
    required String userId,
    required File profileImage,
  }) async {
    try {
      final fileName = profileImage.path.split('/').last;
      final formData = FormData.fromMap({
        'user_id': userId,
        'profile_image': await MultipartFile.fromFile(
          profileImage.path,
          filename: fileName,
        ),
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.changeProfile,
        formData: formData,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final profileUrl = data is Map
            ? (data['data'] is Map
                  ? (data['data'] as Map)['profile_pic']?.toString()
                  : null)
            : null;

        if (profileUrl != null && profileUrl.trim().isNotEmpty) {
          return Right(profileUrl.trim());
        }
        return Left('Profile image missing in response.');
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (_) {
      return Left('Something went wrong. Please try again later.');
    }
  }

  EitherSuccess<Map<String, dynamic>> changePassword({
    required String userId,
    required String newPassword,
  }) async {
    try {
      final body = {"user_id": userId, "password": newPassword};

      final response = await apiService.postRequest(
        url: ApiEndpoint.changePassword,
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
}
