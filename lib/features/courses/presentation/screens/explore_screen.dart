import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../domain/entities/course_category.dart';
import '../viewmodels/courses_viewmodel.dart';
import '../widgets/course_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _scroll = ScrollController();
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
      ref.read(coursesViewModelProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refresh the clear (x) button
    _debounce?.cancel();
    // Wait until the user stops typing, so we don't call the API per key.
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(coursesViewModelProvider.notifier).setSearch(value.trim());
    });
  }

  void _clearSearchOnly() {
    _searchController.clear();
    setState(() {});
    ref.read(coursesViewModelProvider.notifier).setSearch('');
  }

  void _clearAllFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(coursesViewModelProvider.notifier).clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(coursesViewModelProvider);
    final notifier = ref.read(coursesViewModelProvider.notifier);
    final categories =
        ref.watch(categoriesProvider).value ?? const <CourseCategory>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search courses',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearchOnly,
                      ),
              ),
            ),
          ),
          if (categories.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: state.categoryId == null,
                      onSelected: (_) => notifier.setCategory(null),
                    ),
                  ),
                  for (final c in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: state.categoryId == c.id,
                        onSelected: (_) => notifier.setCategory(
                          state.categoryId == c.id ? null : c.id,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          // ---- result count, clear filters and sort
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    state.status == CoursesStatus.ready
                        ? '${state.total} ${state.total == 1 ? 'course' : 'courses'}'
                        : '',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: scheme.outline),
                  ),
                ),
                if (state.hasFilters)
                  TextButton.icon(
                    onPressed: _clearAllFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: const Text('Clear'),
                  ),
                PopupMenuButton<CourseSort>(
                  tooltip: 'Sort',
                  initialValue: state.sort,
                  onSelected: notifier.setSort,
                  itemBuilder: (_) => [
                    for (final s in CourseSort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sort_rounded,
                            size: 20, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          state.sort.label,
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: scheme.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(state, notifier)),
        ],
      ),
    );
  }

  Widget _buildBody(CoursesState state, CoursesViewModel notifier) {
    switch (state.status) {
      case CoursesStatus.loading:
        return const LoadingView(
          message: 'Loading courses...\nThe server may take a moment to wake up.',
        );
      case CoursesStatus.error:
        return ErrorView(
          message: state.errorMessage ?? 'Could not load courses.',
          onRetry: () => notifier.refresh(),
        );
      case CoursesStatus.ready:
        if (state.items.isEmpty) {
          return EmptyView(
            icon: Icons.search_off_rounded,
            title: 'No courses found',
            message: state.hasFilters
                ? 'Try a different search or category.'
                : 'Check back soon for new courses.',
            actionLabel: state.hasFilters ? 'Clear filters' : null,
            onAction: state.hasFilters ? _clearAllFilters : null,
          );
        }
        return RefreshIndicator(
          onRefresh: notifier.refresh,
          child: ListView.separated(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              if (i >= state.items.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final course = state.items[i];
              return CourseCard(
                course: course,
                onTap: () => context.push(AppRoutes.courseDetails(course.id)),
              );
            },
          ),
        );
    }
  }
}