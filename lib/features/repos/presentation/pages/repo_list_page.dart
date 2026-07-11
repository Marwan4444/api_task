import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/main_di.dart';
import '../cubit/repo_cubit.dart';
import '../cubit/repo_state.dart';
import '../widgets/repo_item_widget.dart';

class RepoListPage extends StatelessWidget {
  const RepoListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<RepoCubit>(),
      child: const RepoListView(),
    );
  }
}

class RepoListView extends StatefulWidget {
  const RepoListView({super.key});

  @override
  State<RepoListView> createState() => _RepoListViewState();
}

class _RepoListViewState extends State<RepoListView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Initial fetch on widget load
    context.read<RepoCubit>().fetchRepos();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<RepoCubit>().fetchRepos();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    // Trigger when user is within 150 pixels of the bottom of the list
    return currentScroll >= (maxScroll - 150);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Square Repositories",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Search bar on top
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                context.read<RepoCubit>().filterRepos(value);
              },
              decoration: InputDecoration(
                hintText: 'Search by name or description...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          context.read<RepoCubit>().filterRepos('');
                          FocusScope.of(context).unfocus();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.green, width: 1.5),
                ),
              ),
            ),
          ),
          // Repository List
          Expanded(
            child: BlocBuilder<RepoCubit, RepoState>(
              builder: (context, state) {
                // If it is the first load, show fullscreen loading indicator
                if (state.status == RepoStatus.initial ||
                    (state.status == RepoStatus.loading &&
                        state.allRepos.isEmpty)) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }

                // If loading failed and cache is empty, show error screen
                if (state.status == RepoStatus.failure &&
                    state.allRepos.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi_off_rounded,
                              size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          const Text(
                            'Oops! Failed to retrieve repos',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.errorMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              context
                                  .read<RepoCubit>()
                                  .fetchRepos(isRefresh: true);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // If filtered list is empty, show placeholder
                if (state.displayedRepos.isEmpty) {
                  return const Center(
                    child: Text(
                      'No matching repositories found.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: Colors.green,
                  onRefresh: () async {
                    await context.read<RepoCubit>().fetchRepos(isRefresh: true);
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: state.displayedRepos.length +
                        (state.hasReachedMax ? 0 : 1),
                    itemBuilder: (context, index) {
                      if (index >= state.displayedRepos.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child:
                                CircularProgressIndicator(color: Colors.green),
                          ),
                        );
                      }

                      final repo = state.displayedRepos[index];
                      return RepoItemWidget(repo: repo);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
