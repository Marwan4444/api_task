import '../sources/local/repo_local_data_source.dart';
import '../sources/remote/repo_remote_data_source.dart';
import '../models/repo_model.dart';

class RepoRepository {
  final RepoRemoteDataSource remoteDataSource;
  final RepoLocalDataSource localDataSource;

  RepoRepository({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  /// Fetches a paginated list of repositories.
  ///
  /// If [forceRefresh] is true:
  /// - It fetches page 1 directly from the remote API.
  /// - If successful, it clears the local cache database (only on page 1) and caches the fresh data.
  /// - If the API call fails, it falls back to the existing cache data.
  ///
  /// If [forceRefresh] is false:
  /// - It first checks the local database cache for this specific page.
  /// - If cached data is present, it returns it immediately (offline support).
  /// - If cache is empty for this page, it fetches from the remote API and caches the results.
  Future<List<RepoModel>> getRepos({
    required int page,
    required int limit,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) {
      try {
        final remoteRepos = await remoteDataSource.getRepos(page: page, limit: limit);
        if (page == 1) {
          await localDataSource.clearCache();
        }
        await localDataSource.cacheRepos(remoteRepos);
        return remoteRepos;
      } catch (e) {
        // Fallback to cache on refresh failure
        final localRepos = await localDataSource.getRepos(page: page, limit: limit);
        if (localRepos.isNotEmpty) {
          return localRepos;
        }
        rethrow;
      }
    }

    // Try to load cached data for this page first
    final localRepos = await localDataSource.getRepos(page: page, limit: limit);
    if (localRepos.isNotEmpty) {
      return localRepos;
    }

    // If cache is empty for this page, fetch from network
    try {
      final remoteRepos = await remoteDataSource.getRepos(page: page, limit: limit);
      await localDataSource.cacheRepos(remoteRepos);
      return remoteRepos;
    } catch (e) {
      rethrow;
    }
  }
}
