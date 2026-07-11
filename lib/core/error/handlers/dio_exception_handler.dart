import 'package:dio/dio.dart';
import '../failure.dart';

abstract class DioExceptionHandler {
  static Failure handle(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout:
        return Failure(
          type: FailureType.timeout,
          message: 'Connection timed out. Please try again.',
        );

      case DioExceptionType.badCertificate:
        return Failure(type: FailureType.timeout, message: 'Bad SSL Certificate.');
      case DioExceptionType.connectionError:
        return Failure(type: FailureType.network, message: 'Connection error occurred.');
      case DioExceptionType.unknown:
        return Failure(
          message: exception.message ?? 'Something went wrong, please try again.',
        );
      case DioExceptionType.badResponse:
        return _handleBadResponse(exception);
      default:
        return Failure();
    }
  }

  static Failure _handleBadResponse(DioException exception) {
    try {
      return Failure(
        type: _statusCodeToFailureType(exception.response?.statusCode ?? 0),
        message: exception.response?.data['message'] ??
            exception.response?.data['error']?['message'] ??
            'Something went wrong, please try again.',
      );
    } catch (e) {
      return Failure(
        type: FailureType.unknown,
        message: 'Something went wrong, please try again.',
      );
    }
  }

  static FailureType _statusCodeToFailureType(int statusCode) {
    switch (statusCode) {
      case 404:
        return FailureType.notFound;
      case 401:
        return FailureType.authentication;
      case 400:
        return FailureType.badRequest;
      default:
        return FailureType.unknown;
    }
  }
}
