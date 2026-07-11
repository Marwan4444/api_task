import 'package:dio/dio.dart';
import 'exceptions/app_exception.dart';
import 'exceptions/no_internet_exception.dart';
import 'handlers/dio_exception_handler.dart';

enum FailureType {
  unknown,
  timeout,
  forbidden,
  notFound,
  badRequest,
  invalidInput,
  authentication,
  permissionDenied,
  network,
  serv,
  noInternet,
}

class Failure {
  final FailureType type;
  final String message;

  Failure({
    this.type = FailureType.unknown,
    this.message = 'Something went wrong, please try again.',
  });

  factory Failure.fromException(dynamic e) {
    switch (e) {
      case NoInternetConnectionException _:
        return Failure(
          message: 'No internet connection.',
          type: FailureType.noInternet,
        );
      case FailureException _:
        return e.failure;
      case DioException _:
        return DioExceptionHandler.handle(e);
      default:
        return Failure(
          message: e.toString(),
        );
    }
  }
}
