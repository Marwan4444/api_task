import 'package:dio/dio.dart';
import 'default_response.dart';
import 'restful_api_handler.dart';
import 'dio_factor.dart';

class RestfulApiHandlerDioImpl implements RestfulApiHandler {
  late final Dio _dio;

  RestfulApiHandlerDioImpl() {
    _dio = DioFactory.instance.dio;
  }

  @override
  Future<DefaultResponse> delete({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? params,
  }) async {
    final response = await _dio.delete(
      endpoint,
      data: body,
      queryParameters: params,
    );
    return DefaultResponse.fromJson(response.data);
  }

  @override
  Future<DefaultResponse> get({
    required String endpoint,
    Map<String, dynamic>? params,
  }) async {
    final response = await _dio.get(endpoint, queryParameters: params);
    return DefaultResponse.fromJson(response.data);
  }

  @override
  Future<DefaultResponse> patch({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? params,
  }) async {
    final response = await _dio.patch(
      endpoint,
      data: body,
      queryParameters: params,
    );
    return DefaultResponse.fromJson(response.data);
  }

  @override
  Future<DefaultResponse> post({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? params,
  }) async {
    final response = await _dio.post(
      endpoint,
      data: body,
      queryParameters: params,
    );
    return DefaultResponse.fromJson(response.data);
  }

  @override
  Future<DefaultResponse> put({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? params,
  }) async {
    final response = await _dio.put(
      endpoint,
      data: body,
      queryParameters: params,
    );
    return DefaultResponse.fromJson(response.data);
  }
}
