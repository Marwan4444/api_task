import '../../models/repo_model.dart';
import '../../../../../../core/services/database_helper.dart';

abstract class RepoLocalDataSource {
  Future<List<RepoModel>> getRepos({required int page, required int limit});
  Future<List<RepoModel>> getAllRepos();
  Future<void> cacheRepos(List<RepoModel> repos);
  Future<void> clearCache();
}

class RepoLocalDataSourceImpl implements RepoLocalDataSource {
  final DatabaseHelper databaseHelper;

  RepoLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<List<RepoModel>> getRepos({required int page, required int limit}) async {
    final offset = (page - 1) * limit;
    return await databaseHelper.getReposPaged(limit, offset);
  }

  @override
  Future<List<RepoModel>> getAllRepos() async {
    return await databaseHelper.getAllRepos();
  }

  @override
  Future<void> cacheRepos(List<RepoModel> repos) async {
    await databaseHelper.insertRepos(repos);
  }

  @override
  Future<void> clearCache() async {
    await databaseHelper.clearRepos();
  }
}
