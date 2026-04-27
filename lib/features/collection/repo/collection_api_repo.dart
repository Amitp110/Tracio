import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/features/collection/model/todays_collection_response.dart';
import 'package:tracivo/features/visit/model/search_distributor_model.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class CollectionApiRepository {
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
    required String visitFor,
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

  /// Save Collection Data to Server
  EitherSuccess<Map<String, dynamic>> saveCollectionAPI({
    required String ledgerId,
    required String amount,
    required String paymode,
    required String remark,
    required File? paymentImage,
    required List<Map<String, dynamic>> location,
    required String userId,
  }) async {
    try {
      final formData = FormData.fromMap({
        "dist_id": ledgerId,
        "amount": amount,
        "paymode": paymode,
        "remark": remark,
        "location": jsonEncode(location),
        "user_id": userId,
      });
      if (paymentImage != null && paymentImage.path.isNotEmpty) {
        final fileName = paymentImage.path.split('/').last;
        formData.files.add(
          MapEntry(
            "collection_image",
            await MultipartFile.fromFile(paymentImage.path, filename: fileName),
          ),
        );
      }

      final response = await apiService.postRequest(
        url: ApiEndpoint.addCollection,
        formData: formData,
        // headers: {Headers.contentTypeHeader: Headers.jsonContentType},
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

  /// Get Today's Collections API call
  EitherSuccess<List<TodaysCollectionItem>> getCollectionsAPI({
    required String userId,
    String? month,
    String? year,
    String? date,
  }) async {
    try {
      final formData = FormData.fromMap({
        "user_id": userId,
        if (date != null && date.trim().isNotEmpty) "date": date.trim(),
        if (date == null || date.trim().isEmpty) "month": month,
        if (date == null || date.trim().isEmpty) "year": year,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.getCollections,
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
                    (item) => TodaysCollectionItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <TodaysCollectionItem>[];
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
