import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/repo_model.dart';
import '../../data/repositories/repo_repository.dart';
import 'repo_state.dart';

class RepoCubit extends Cubit<RepoState> {
  final RepoRepository repoRepository;

  RepoCubit({required this.repoRepository}) : super(const RepoState());

  /// Fetches repositories from the Repository (which coordinates cache & remote).
  ///
  /// If [isRefresh] is true:
  /// - It requests page 1 and forces cache clear on the remote server fetch.
  /// - Resets pagination indices.
  ///
  /// If it is subsequent page fetching (infinite scrolling):
  /// - Appends the new page items to the existing repository list.
  Future<void> fetchRepos({bool isRefresh = false}) async {
    // Prevent concurrent loads
    if (state.status == RepoStatus.loading || state.isRefreshing) return;
    if (!isRefresh && state.hasReachedMax) return;

    final int targetPage = isRefresh ? 1 : state.currentPage;

    if (isRefresh) {
      emit(state.copyWith(
        isRefreshing: true,
        status: RepoStatus.loading,
      ));
    } else {
      emit(state.copyWith(
        status: RepoStatus.loading,
      ));
    }

    try {
      final List<RepoModel> newRepos = await repoRepository.getRepos(
        page: targetPage,
        limit: 10,
        forceRefresh: isRefresh,
      );

      final List<RepoModel> updatedAllRepos =
          isRefresh ? newRepos : [...state.allRepos, ...newRepos];

      final bool reachedMax = newRepos.length < 10;
      final int nextPage = targetPage + (reachedMax ? 0 : 1);

      // Apply current search query filter if user is already searching
      final filteredRepos = _applyFilter(updatedAllRepos, state.searchQuery);

      emit(state.copyWith(
        status: RepoStatus.success,
        allRepos: updatedAllRepos,
        displayedRepos: filteredRepos,
        currentPage: nextPage,
        hasReachedMax: reachedMax,
        isRefreshing: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: RepoStatus.failure,
        errorMessage: e.toString(),
        isRefreshing: false,
      ));
    }
  }

  /// Filters the loaded repositories in-memory based on the search query.
  void filterRepos(String query) {
    final filteredRepos = _applyFilter(state.allRepos, query);
    emit(state.copyWith(
      searchQuery: query,
      displayedRepos: filteredRepos,
    ));
  }

  /// Internal helper to filter repository list by name or description.
  List<RepoModel> _applyFilter(List<RepoModel> repos, String query) {
    if (query.trim().isEmpty) return repos;

    final lowercaseQuery = query.toLowerCase();
    return repos.where((repo) {
      final nameMatches = repo.name.toLowerCase().contains(lowercaseQuery);
      final descMatches =
          repo.description.toLowerCase().contains(lowercaseQuery);
      return nameMatches || descMatches;
    }).toList();
  }
}
