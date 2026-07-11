import '../../../../../../core/dio/restful_api_handler.dart';
import '../../models/repo_model.dart';

abstract class RepoRemoteDataSource {
  Future<List<RepoModel>> getRepos({required int page, required int limit});
}

class RepoRemoteDataSourceImpl implements RepoRemoteDataSource {
  final RestfulApiHandler apiHandler;

  RepoRemoteDataSourceImpl({required this.apiHandler});

  @override
  Future<List<RepoModel>> getRepos({required int page, required int limit}) async {
    try {
      final response = await apiHandler.get(
        endpoint: 'users/square/repos',
        params: {
          'page': page,
          'per_page': limit,
        },
      );

      if (response.data is List) {
        final List<dynamic> list = response.data as List<dynamic>;
        return list
            .map((json) => RepoModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Invalid remote data response format');
      }
    } catch (e) {
      rethrow;
    }
  }
}
