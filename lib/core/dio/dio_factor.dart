import 'package:dio/dio.dart';
import '../helper/app_constants.dart';
import 'interceptors/auth_interceptor.dart';

class DioFactory {
  DioFactory._();
  static final instance = DioFactory._();
  Dio? _dio;

  Dio get dio {
    assert(
      _dio != null,
      'Dio must be initialized first. Call `DioFactory.instance.init()` in your main function before `runApp()`.',
    );
    return _dio!;
  }

  void init() {
    _dio = Dio(
      BaseOptions(
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        connectTimeout: const Duration(seconds: 15),
        baseUrl: AppConstants.baseUrl,
        validateStatus: (statusCode) =>
            statusCode != null && statusCode >= 200 && statusCode < 300,
      ),
    );
    _dio!.interceptors.add(AuthInterceptor());
  }
}
