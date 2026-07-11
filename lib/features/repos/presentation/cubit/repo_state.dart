import '../../data/models/repo_model.dart';

enum RepoStatus { initial, loading, success, failure }

class RepoState {
  final RepoStatus status;
  final List<RepoModel> allRepos;
  final List<RepoModel> displayedRepos;
  final int currentPage;
  final bool hasReachedMax;
  final String errorMessage;
  final String searchQuery;
  final bool isRefreshing;

  const RepoState({
    this.status = RepoStatus.initial,
    this.allRepos = const [],
    this.displayedRepos = const [],
    this.currentPage = 1,
    this.hasReachedMax = false,
    this.errorMessage = '',
    this.searchQuery = '',
    this.isRefreshing = false,
  });

  RepoState copyWith({
    RepoStatus? status,
    List<RepoModel>? allRepos,
    List<RepoModel>? displayedRepos,
    int? currentPage,
    bool? hasReachedMax,
    String? errorMessage,
    String? searchQuery,
    bool? isRefreshing,
  }) {
    return RepoState(
      status: status ?? this.status,
      allRepos: allRepos ?? this.allRepos,
      displayedRepos: displayedRepos ?? this.displayedRepos,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepoState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          allRepos == other.allRepos &&
          displayedRepos == other.displayedRepos &&
          currentPage == other.currentPage &&
          hasReachedMax == other.hasReachedMax &&
          errorMessage == other.errorMessage &&
          searchQuery == other.searchQuery &&
          isRefreshing == other.isRefreshing;

  @override
  int get hashCode =>
      status.hashCode ^
      allRepos.hashCode ^
      displayedRepos.hashCode ^
      currentPage.hashCode ^
      hasReachedMax.hashCode ^
      errorMessage.hashCode ^
      searchQuery.hashCode ^
      isRefreshing.hashCode;
}
