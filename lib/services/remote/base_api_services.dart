import 'package:dio/dio.dart';

abstract class BaseApiServices {
  ///
  Future<Response> getRequest({
    required String url,
    Map<String, String>? headers,
  });

  ///
  Future<Response> postRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  });

  ///
  Future<Response> putRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  });

  ///
  Future<Response> deleteRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  });

  ///
  Future<Response> patchRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  });
}
