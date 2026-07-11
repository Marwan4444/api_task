import '../failure.dart';

class FailureException implements Exception {
  final Failure failure;

  FailureException(this.failure);

  @override
  String toString() {
    return 'AppException{message: ${failure.message}, type: ${failure.type}}';
  }
}
