import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/dashboard/presentation/widgets/dashboard_responsive_container.dart';
import 'package:keeply/features/search/presentation/bloc/search_bloc.dart';
import 'package:keeply/features/search/presentation/widgets/loading/search_results_skeleton.dart';
import 'package:keeply/features/search/presentation/widgets/search_animation_specs.dart';
import 'package:keeply/features/search/presentation/widgets/search_error_view.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/presentation/widgets/search_filter_chips.dart';
import 'package:keeply/features/search/presentation/widgets/search_header.dart';
import 'package:keeply/features/search/presentation/widgets/search_initial_empty_view.dart';
import 'package:keeply/features/search/presentation/widgets/search_no_results_view.dart';
import 'package:keeply/features/search/presentation/widgets/search_results_list.dart';
import 'package:keeply/shared/widgets/app_background_pattern.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() => setState(() {});

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return Scaffold(
      backgroundColor: AppTheme.tokens.colors.primaryLight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppBackgroundPattern(
            variant: AppBackgroundPatternVariant.dashboard,
          ),
          SafeArea(
            child: DashboardResponsiveContainer(
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BlocSelector<SearchBloc, SearchState, _HeaderData>(
                      selector: (state) => _HeaderData(
                        queryText: state.queryText,
                        showClear: state.queryText.isNotEmpty,
                      ),
                      builder: (context, header) {
                        if (_controller.text != header.queryText) {
                          _controller.value = _controller.value.copyWith(
                            text: header.queryText,
                            selection: TextSelection.collapsed(
                              offset: header.queryText.length,
                            ),
                          );
                        }
                        return SearchHeader(
                          controller: _controller,
                          focusNode: _focusNode,
                          onBack: () => context.pop(),
                          onChanged: (text) => context.read<SearchBloc>().add(
                            QueryChanged(text),
                          ),
                          onSubmitted: () => context.read<SearchBloc>().add(
                            const SearchSubmitted(),
                          ),
                          onClear: () {
                            _controller.clear();
                            context.read<SearchBloc>().add(const QueryCleared());
                          },
                          showClear: header.showClear,
                        )
                            .animate()
                            .fadeIn(duration: SearchAnimationSpecs.pageEntryDuration)
                            .slideY(
                              begin: -0.05,
                              end: 0,
                              duration: SearchAnimationSpecs.pageEntryDuration,
                            );
                      },
                    ),
                    SizedBox(height: spacing.md),
                    BlocSelector<SearchBloc, SearchState, SearchFilter>(
                      selector: (state) => state.filter,
                      builder: (context, filter) {
                        return SearchFilterChips(
                          selected: filter,
                          onSelected: (value) => context.read<SearchBloc>().add(
                            FilterChanged(value),
                          ),
                        )
                            .animate()
                            .fadeIn(
                              duration: SearchAnimationSpecs.pageEntryDuration,
                              delay: SearchAnimationSpecs.pageEntryStagger,
                            )
                            .slideY(
                              begin: -0.05,
                              end: 0,
                              duration: SearchAnimationSpecs.pageEntryDuration,
                              delay: SearchAnimationSpecs.pageEntryStagger,
                            );
                      },
                    ),
                    SizedBox(height: spacing.lg),
                    Expanded(
                      child: BlocBuilder<SearchBloc, SearchState>(
                        buildWhen: (prev, next) => prev.runtimeType != next.runtimeType ||
                            (prev is SearchLoaded && next is SearchLoaded &&
                                (prev.data != next.data ||
                                    prev.isLoadingMore != next.isLoadingMore)),
                        builder: (context, state) {
                          return AnimatedSwitcher(
                            duration: SearchAnimationSpecs.switcherDuration,
                            child: _buildContent(context, state),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, SearchState state) {
    return switch (state) {
      SearchInitial() => SearchInitialEmptyView(
        key: const ValueKey('search-initial'),
        recentSearches: state.recentSearches,
        onRecentTapped: (query) => context.read<SearchBloc>().add(
          RecentSearchTapped(query),
        ),
        onRecentDeleted: (query) => context.read<SearchBloc>().add(
          RecentSearchDeleted(query),
        ),
      ),
      SearchLoading() => const SearchResultsSkeleton(
        key: ValueKey('search-loading'),
      ),
      SearchLoaded() => SearchResultsList(
        key: ValueKey('search-loaded-${state.data.query}-${state.data.filter}'),
        results: state.data.results,
        hasMore: state.data.hasMore,
        isLoadingMore: state.isLoadingMore,
        onLoadMore: () => context.read<SearchBloc>().add(
          const LoadMoreRequested(),
        ),
      ),
      SearchEmpty() => const SearchNoResultsView(
        key: ValueKey('search-empty'),
      ),
      SearchError() => SearchErrorView(
        key: const ValueKey('search-error'),
        message: state.message,
        onRetry: () => context.read<SearchBloc>().add(const RetryRequested()),
      ),
    };
  }
}

class _HeaderData {
  const _HeaderData({required this.queryText, required this.showClear});
  final String queryText;
  final bool showClear;
}
