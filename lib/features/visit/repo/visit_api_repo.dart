import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tracivo/resource/resource.dart';
import 'package:tracivo/features/visit/model/state_item.dart';
import 'package:tracivo/features/visit/model/location_item.dart';
import 'package:tracivo/features/visit/model/todays_visit_response.dart';
import 'package:tracivo/features/visit/model/search_distributor_model.dart';
import 'package:tracivo/features/visit/model/search_farmer_model.dart';
import 'package:tracivo/features/visit/model/search_visit_to_result.dart';
import 'package:tracivo/services/remote/remote_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';
import 'package:tracivo/services/remote/src/error_handler.dart';

class VisitApiRepository {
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
  EitherSuccess<List<SearchVisitToResult>> searchVisitToAPI({
    required String visitFor,
    required String userId,
    required String query,
  }) async {
    try {
      final encodedQuery = Uri.encodeComponent(query);

      var finalurl = "";

      if (visitFor == "Distributor") {
        finalurl = "${ApiEndpoint.searchDistributor}/$userId/$encodedQuery";
      } else if (visitFor == "Farmer") {
        finalurl = "${ApiEndpoint.searchFarmer}$userId/$encodedQuery";
      } else {
        finalurl = "";
      }

      final response = await apiService.getRequest(url: finalurl);

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final raw = data is Map && data['data'] is List
            ? (data['data'] as List)
            : const [];
        final normalizedVisitFor = visitFor.toLowerCase().trim();
        if (normalizedVisitFor == 'farmer') {
          final mapped = raw
              .map(
                (item) =>
                    SearchFarmerModel.fromJson(Map<String, dynamic>.from(item)),
              )
              .map(SearchVisitToResult.fromFarmer)
              .toList();
          return Right(mapped);
        }
        final mapped = raw
            .map(
              (item) => SearchDistributorModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .map(SearchVisitToResult.fromDistributor)
            .toList();
        return Right(mapped);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Visit Type API call
  EitherSuccess<List<LocationItem>> getVisitTypesAPI() async {
    try {
      final response = await apiService.getRequest(url: ApiEndpoint.visitTypes);

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) =>
                        LocationItem.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
            : <LocationItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Save Visit Data to Server
  EitherSuccess<Map<String, dynamic>> saveVisitAPI({
    required String visitFor,
    required String visitTypeId,
    required String visitToId,
    required String visitNotes,
    required String nextFollowUpDate,
    File? visitImage,
    required List<Map<String, dynamic>> location,
    required String userId,
  }) async {
    try {
      final formData = FormData.fromMap({
        "visit_for": visitFor,
        "visit_type_id": visitTypeId,
        "visit_to_id": visitToId,
        "visit_notes": visitNotes,
        "next_followup_date": nextFollowUpDate,
        "location": jsonEncode(location),
        "user_id": userId,
      });
      if (visitImage != null && visitImage.path.isNotEmpty) {
        final fileName = visitImage.path.split('/').last;
        formData.files.add(
          MapEntry(
            "visit_image",
            await MultipartFile.fromFile(visitImage.path, filename: fileName),
          ),
        );
      }

      final response = await apiService.postRequest(
        url: ApiEndpoint.saveVisitData,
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

  /// Upload New Farmer/Distributor to Server
  EitherSuccess<Map<String, dynamic>> uploadLedgerDataAPI({
    required String ledgerType,
    required String ledgerName,
    required String companyName,
    required String contactNo,
    required String altContactNo,
    required String email,
    required String dob,
    required String stateId,
    required String districtId,
    required String tehsilId,
    required String villageId,
    required String address,
    required String pincode,
    required List<Map<String, dynamic>> location,
    required String userId,
  }) async {
    log("TYpe ---> $ledgerType");

    try {
      final formData = FormData.fromMap({
        "type": ledgerType,
        "name": ledgerName,
        "company_name": companyName,
        "contact_no": contactNo,
        "alt_contact_no": altContactNo,
        "email": email,
        "dob": dob,
        "state_id": stateId,
        "district_id": districtId,
        "tehsil_id": tehsilId,
        "village_id": villageId,
        "address": address,
        "pincode": pincode,
        "location": jsonEncode(location),
        "user_id": userId,
      });

      final response = await apiService.postRequest(
        url: ApiEndpoint.addNewLedger,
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

  /// State list API call
  EitherSuccess<List<StateItem>> getStateAPI() async {
    try {
      final response = await apiService.getRequest(url: ApiEndpoint.state);

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) =>
                        StateItem.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
            : <StateItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// District list API call
  EitherSuccess<List<LocationItem>> getDistrictAPI({
    required String stateId,
  }) async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.district + stateId,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) =>
                        LocationItem.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
            : <LocationItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// City list API call
  EitherSuccess<List<LocationItem>> getTehsilAPI({
    required String districtId,
  }) async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.tehsiles + districtId,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) =>
                        LocationItem.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
            : <LocationItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Villages list API call
  EitherSuccess<List<LocationItem>> getVillegeAPI({
    required String tehsilId,
  }) async {
    try {
      final response = await apiService.getRequest(
        url: ApiEndpoint.villages + tehsilId,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .map(
                    (item) =>
                        LocationItem.fromJson(Map<String, dynamic>.from(item)),
                  )
                  .toList()
            : <LocationItem>[];
        return Right(payload);
      }
      return Left(message);
    } on AppException catch (e) {
      return Left(e.message);
    } catch (e) {
      return Left("Something went wrong. Please try again later.");
    }
  }

  /// Get Today's Visits API call
  EitherSuccess<List<TodaysVisitItem>> getVisitsAPI({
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

      log("Body --> ${formData.fields}");

      final response = await apiService.postRequest(
        url: ApiEndpoint.getVisits,
        formData: formData,
      );

      final data = response.data;
      final success = _isSuccess(data);
      final message = _messageFromResponse(data);

      log("Data --> $data");

      if (success) {
        final payload = data is Map && data['data'] is List
            ? (data['data'] as List)
                  .whereType<Map>()
                  .map(
                    (item) => TodaysVisitItem.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList()
            : <TodaysVisitItem>[];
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
