import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/features/expense/model/expense_api_models.dart';
import 'package:tracivo/features/expense/model/expense_type_item.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class ExpenseApiRepository {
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

  /// Get list of Expenses API call
  EitherSuccess<List<ExpenseApiItem>> getExpensesAPI({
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
        url: ApiEndpoint.getExpense,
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
                    (item) => ExpenseApiItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <ExpenseApiItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Expense Type API call
  EitherSuccess<List<ExpenseTypeItem>> getExpenseTypesAPI() async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.getExpenseTypes,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .whereType<Map>()
                  .map(
                    (item) => ExpenseTypeItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <ExpenseTypeItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Save Expense Data to Server
  EitherSuccess<Map<String, dynamic>> addEditExpenseAPI({
    String? expenseId,
    required String expenseTypeId,
    required String title,
    required String transportMode,
    required String startKm,
    required String endKm,
    required String remark,
    required String expenseDatetime,
    required String amount,
    required List<File> expenseImages,
    required List<Map<String, dynamic>> location,
    required String userId,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (expenseId != null && expenseId.trim().isNotEmpty)
          "expense_id": expenseId.trim(),
        "expense_type_id": expenseTypeId,
        "title": title,
        "transport_mode": transportMode,
        "start_km": startKm,
        "end_km": endKm,
        "remark": remark,
        "expense_datetime": expenseDatetime,
        "amount": amount,
        "location": jsonEncode(location),
        "user_id": userId,
      });
      for (final file in expenseImages) {
        if (file.path.isEmpty) continue;
        final fileName = file.path.split('/').last;
        formData.files.add(
          MapEntry(
            "expense_images[]",
            await MultipartFile.fromFile(file.path, filename: fileName),
          ),
        );
      }

      final response = await apiService.postRequest(
        url: ApiEndpoint.saveExpense,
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

  /// Delete Expense Data to Server
  EitherSuccess<Map<String, dynamic>> deleteExpenseAPI({
    required String expenseId,
    required String userId,
  }) async {
    try {
      final formData = FormData.fromMap({
        "expense_id": expenseId,
        "user_id": userId,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.deleteExpense,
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
}
