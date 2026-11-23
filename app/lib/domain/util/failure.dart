import 'package:dio/dio.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
class Failure with _$Failure {
  const Failure._();

  const factory Failure.connectionTimeoutException({required String message}) = ConnectionTimeoutException;
  const factory Failure.socketException({required String message}) = SocketException;
  const factory Failure.serverException({required String message, required int statusCode, dynamic data}) = ServerException;
  const factory Failure.serializationException({required String message}) = SerializationException;
  const factory Failure.unauthorizedException({required String message}) = UnauthorizedException;
  const factory Failure.unknownException({required String message}) = UnknownException;

  static Failure mapDioException(Exception exception) {
    if (exception is DioException) {
      switch (exception.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const Failure.connectionTimeoutException(
            message: 'Server Connection Timeout. The server took too long to respond.',
          );
        case DioExceptionType.badResponse:
          final statusCode = exception.response?.statusCode ?? 500;
          final data = exception.response?.data;
          String msg = '';
          if (data is Map && data.containsKey('message')) {
            msg = data['message'].toString();
          } else if (data is String && data.contains('503 Service Unavailable')) {
            msg = 'Server Error (503 Service Unavailable). The server is temporarily unavailable.';
          } else if (statusCode == 503) {
            msg = 'Server Error (503 Service Unavailable). The server is temporarily unavailable.';
          } else if (statusCode == 502) {
            msg = 'Bad Gateway (502). The server is unable to process requests.';
          } else if (statusCode == 500) {
            msg = 'Internal Server Error (500). Please check server logs.';
          } else {
            msg = 'Server Error ($statusCode)';
          }

          if (statusCode == 401 || statusCode == 403) {
            return Failure.unauthorizedException(message: msg);
          }
          return Failure.serverException(message: msg, statusCode: statusCode, data: data);
        case DioExceptionType.cancel:
          return const Failure.unknownException(message: 'Request was cancelled.');
        case DioExceptionType.badCertificate:
          final errStr = exception.error?.toString() ?? exception.message ?? 'Untrusted or invalid SSL certificate.';
          return Failure.socketException(
            message: 'SSL Certificate Error: $errStr',
          );
        case DioExceptionType.connectionError:
          final errStr = exception.error?.toString() ?? exception.message ?? '';
          return Failure.socketException(
            message: errStr.isNotEmpty
                ? 'Connection Error: $errStr'
                : 'No Internet Connection. Please check your Wi-Fi or mobile data.',
          );
        default:
          final details = exception.error?.toString() ?? exception.message;
          String finalMsg = (details != null && details.trim().isNotEmpty)
              ? details
              : 'An unexpected network error occurred.';
          if (finalMsg.contains('FormatException')) {
            finalMsg = 'Unable to parse server response. Please try again.';
          }
          return Failure.unknownException(message: finalMsg);
      }
    }
    return Failure.unknownException(message: exception.toString());
  }

  static Failure mapParsingException(Exception exception) =>
      const Failure.serializationException(message: 'Failed to parse data payload.');

  @override
  String get message => when(
        connectionTimeoutException: (m) => m,
        socketException: (m) => m,
        serverException: (m, statusCode, data) => m,
        serializationException: (m) => m,
        unauthorizedException: (m) => m,
        unknownException: (m) => m,
      );
}
