@Deprecated('Do not use this file directly. Use core.dart instead.')
library;

class ApiResponse<T> {
  final bool success;
  final String message;
  final String? messageCode;
  final T? data;
  final DateTime timestamp;

  ApiResponse({
    required this.success,
    required this.message,
    required this.messageCode,
    this.data,
    required this.timestamp,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic)? fromJson,
  }) {
    return ApiResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      messageCode: json['messageCode'] as String?,
      data: json['data'] != null && fromJson != null
          ? fromJson(json['data'])
          : json['data'] as T?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson(Object? Function(T?)? toJson) {
    return {
      'success': success,
      'message': message,
      'messageCode': messageCode,
      'data': data != null && toJson != null ? toJson(data) : data,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
