import 'package:dio/dio.dart';
import '../../services/logs/log.dart';

class AuthInterceptor extends Interceptor {
  /// GitHub Personal Access Token (PAT) placeholder.
  /// If your API rate limit is exceeded, place your token here.
  static const String _personalAccessToken = '';

  AuthInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    Log.debug('API Request: ${options.method} ${options.baseUrl}${options.path}');
    if (_personalAccessToken.isNotEmpty) {
      options.headers['Authorization'] = 'token $_personalAccessToken';
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    Log.debug('API Response: [${response.statusCode}] on ${response.requestOptions.path}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    Log.error('API Error: ${err.message} on ${err.requestOptions.path}');
    super.onError(err, handler);
  }
}
