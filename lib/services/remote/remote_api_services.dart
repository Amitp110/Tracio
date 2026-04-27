import 'dart:io' as io;

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:tracivo/services/remote/base_api_services.dart';
import 'package:tracivo/services/remote/src/app_exceptions.dart';

import '../../resource/resource.dart';

class NetworkApiServices extends BaseApiServices {
  ///
  static final Map<String, String> _globalHeaders = {
    "Accept": "application/json",
    "Content-Type": "application/json",
  };
  var connectionTimeOut = 30;
  var receiveTimeout = 30;
  var sendTimeout = 30;

  late Logger logger;
  late Dio dio;
  late BaseOptions baseOptions;

  static NetworkApiServices get getInstance => NetworkApiServices._();

  NetworkApiServices._() {
    ///
    baseOptions = BaseOptions(
      baseUrl: ApiEndpoint.baseUrl,
      headers: _globalHeaders,
      connectTimeout: Duration(seconds: connectionTimeOut),
      sendTimeout: Duration(seconds: sendTimeout),
      receiveTimeout: Duration(seconds: receiveTimeout),
    );

    ///
    logger = Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 0,
        colors: false,
        printEmojis: true,
      ),
    );

    ///
    dio = Dio(baseOptions);
  }

  static void setGlobalHeaders(Map<String, String> headers) {
    _globalHeaders
      ..clear()
      ..addAll(headers);
  }

  static void addGlobalHeaders(Map<String, String> headers) {
    _globalHeaders.addAll(headers);
  }

  static void removeGlobalHeader(String key) {
    _globalHeaders.remove(key);
  }

  static Map<String, String> _buildHeaders(Map<String, String>? extraHeaders) {
    final headers = <String, String>{..._globalHeaders};

    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    return headers;
  }

  static String _extractMessageFromResponse(dynamic data) {
    if (data is Map) {
      final message = data['message'] ?? data['msg'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    return 'Something went wrong. Please try again later.';
  }

  Never _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw FetchDataException('Connection timeout. Please try again.');
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        final data = e.response?.data;
        final message = _extractMessageFromResponse(data);
        if (status == 401 || status == 403) {
          throw UnauthorisedException(message);
        }
        if (status == 400 || status == 422) {
          throw BadRequestException(message);
        }
        throw ServerException(message);
      case DioExceptionType.cancel:
        throw RequestCancelledException('Request cancelled');
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        throw FetchDataException('No Internet Connection');
    }
  }

  @override
  Future<Response> getRequest({
    required String url,
    Map<String, String>? headers,
  }) async {
    try {
      ///
      final mergedHeaders = _buildHeaders(headers);

      Response response = await dio.get(
        url,
        options: Options(headers: mergedHeaders),
      );

      ///
      return response;
    } on io.SocketException {
      throw FetchDataException('No Internet Connection');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<Response> postRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  }) async {
    final mergedHeaders = _buildHeaders(headers);
    if (formData != null) {
      mergedHeaders[Headers.contentTypeHeader] =
          Headers.multipartFormDataContentType;
      mergedHeaders[Headers.contentLengthHeader] = (formData).length.toString();
    }

    try {
      ///
      Response response = await dio.post(
        url,
        data: formData ?? data,
        options: Options(headers: mergedHeaders),
      );

      ///
      return response;
    } on io.SocketException {
      throw FetchDataException('No Internet Connection');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<Response> putRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  }) async {
    final mergedHeaders = _buildHeaders(headers);
    if (formData != null) {
      mergedHeaders[Headers.contentTypeHeader] =
          Headers.multipartFormDataContentType;
      mergedHeaders[Headers.contentLengthHeader] = (formData).length.toString();
    }

    try {
      ///
      Response response = await dio.put(
        url,
        data: formData ?? data,
        options: Options(headers: mergedHeaders),
      );

      ///
      return response;
    } on io.SocketException {
      throw FetchDataException('No Internet Connection');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<Response> deleteRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  }) async {
    final mergedHeaders = _buildHeaders(headers);
    if (formData != null) {
      mergedHeaders[Headers.contentTypeHeader] =
          Headers.multipartFormDataContentType;
      mergedHeaders[Headers.contentLengthHeader] = (formData).length.toString();
    }

    try {
      ///
      Response response = await dio.delete(
        url,
        data: formData ?? data,
        options: Options(headers: mergedHeaders),
      );

      ///
      return response;
    } on io.SocketException {
      throw FetchDataException('No Internet Connection');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<Response> patchRequest({
    required String url,
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, String>? headers,
  }) async {
    final mergedHeaders = _buildHeaders(headers);
    if (formData != null) {
      mergedHeaders[Headers.contentTypeHeader] =
          Headers.multipartFormDataContentType;
      mergedHeaders[Headers.contentLengthHeader] = (formData).length.toString();
    }

    try {
      ///
      Response response = await dio.patch(
        url,
        data: formData ?? data,
        options: Options(headers: mergedHeaders),
      );

      ///
      return response;
    } on io.SocketException {
      throw FetchDataException('No Internet Connection');
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }
}
