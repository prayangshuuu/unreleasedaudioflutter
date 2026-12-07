import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/paginated.dart';
import '../api/api_exception.dart';
import '../theme/ua_tokens.dart';
import 'empty_state.dart';
import 'error_state.dart';
import 'loading_state.dart';
import 'ua_loader.dart';

/// Self-contained infinite-scroll + pull-to-refresh list.
class PaginatedListView<T> extends StatefulWidget {
  final Future<Paginated<T>> Function(int page) fetchPage;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget? Function(BuildContext context, int index)? separatorBuilder;
  final String emptyTitle;
  final String? emptySubtitle;
  final IconData emptyIcon;
  final Widget? emptyAction;
  final EdgeInsetsGeometry? padding;
  final Widget? header;
  final SliverGridDelegate? gridDelegate;

  const PaginatedListView({
    super.key,
    required this.fetchPage,
    required this.itemBuilder,
    this.separatorBuilder,
    this.emptyTitle = 'Nothing here yet.',
    this.emptySubtitle,
    this.emptyIcon = LucideIcons.inbox,
    this.emptyAction,
    this.padding,
    this.header,
    this.gridDelegate,
  });

  @override
  State<PaginatedListView<T>> createState() => PaginatedListViewState<T>();
}

class PaginatedListViewState<T> extends State<PaginatedListView<T>> {
  final _scrollController = ScrollController();
  Paginated<T>? _paginated;
  bool _isLoadingMore = false;
  bool _initialLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_paginated == null || _isLoadingMore || !_paginated!.hasMore) return;
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      _loadMore();
    }
  }

  Future<void> _load() async {
    setState(() {
      _initialLoading = true;
      _error = null;
    });
    try {
      final result = await widget.fetchPage(1);
      if (!mounted) return;
      setState(() {
        _paginated = result;
        _initialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _initialLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_paginated == null) return;
    setState(() => _isLoadingMore = true);
    try {
      final next = await widget.fetchPage(_paginated!.currentPage + 1);
      if (!mounted) return;
      setState(() {
        _paginated = _paginated!.appending(next);
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> refresh() => _load();

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final tokens = context.ua;
    final listPadding = widget.padding ??
        EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase);

    if (_initialLoading) {
      return const KeyedSubtree(key: ValueKey('loading'), child: LoadingState());
    }

    if (_error != null && _paginated == null) {
      return KeyedSubtree(
        key: const ValueKey('error'),
        child: ErrorState(
          message: _error is ApiException ? (_error as ApiException).message : 'Couldn\'t load this. Try again.',
          onRetry: _load,
        ),
      );
    }

    final items = _paginated?.items ?? const [];

    if (items.isEmpty) {
      return RefreshIndicator(
        key: const ValueKey('empty'),
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (widget.header != null) widget.header!,
            SizedBox(
              height: 400,
              child: EmptyState(
                icon: widget.emptyIcon,
                title: widget.emptyTitle,
                subtitle: widget.emptySubtitle,
                action: widget.emptyAction,
              ),
            ),
          ],
        ),
      );
    }

    if (widget.gridDelegate != null) {
      return RefreshIndicator(
        key: const ValueKey('grid'),
        onRefresh: _load,
        child: GridView.builder(
          controller: _scrollController,
          padding: listPadding,
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate: widget.gridDelegate!,
          itemCount: items.length,
          itemBuilder: (context, index) => widget.itemBuilder(context, items[index]),
        ),
      );
    }

    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: _load,
      child: ListView.separated(
        controller: _scrollController,
        padding: listPadding,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: items.length + (widget.header != null ? 1 : 0) + 1,
        separatorBuilder: (context, index) =>
            widget.separatorBuilder?.call(context, index) ?? SizedBox(height: tokens.spaceMd),
        itemBuilder: (context, index) {
          final headerOffset = widget.header != null ? 1 : 0;

          if (widget.header != null && index == 0) return widget.header!;

          final itemIndex = index - headerOffset;

          if (itemIndex >= items.length) {
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: _isLoadingMore
                  ? Padding(
                      key: const ValueKey('loadingMore'),
                      padding: EdgeInsets.symmetric(vertical: tokens.spaceBase),
                      child: const Center(child: UAInlineLoader()),
                    )
                  : const SizedBox.shrink(key: ValueKey('loadingMoreDone')),
            );
          }

          return widget.itemBuilder(context, items[itemIndex]);
        },
      ),
    );
  }
}
