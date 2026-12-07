import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/error/app_exception.dart';
import 'package:jjajwo/common/pagination/bloc/pagination_bloc.dart';
import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/common/view_component/toast/custom_snack_bar.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 무한스크롤 리스트 (위쪽에서 BlocProvider 로 넣어준 `PaginationBloc<T>` 를 사용)
///
/// ```dart
/// BlocProvider(
///   create: (_) => PaginationBloc<PostModel>(repository: getIt<IBasePaginationRepository<PostModel>>()),
///   child: PaginationListView<PostModel>(
///     itemBuilder: (context, index, post) => ListTile(title: Text(post.title)),
///   ),
/// )
/// ```
///
/// - 첫 로딩 / 첫 페이지 에러(다시 시도) / 빈 목록 화면을 기본으로 보여준다.
/// - 리스트 끝에서 [loadMoreOffset] 픽셀 안쪽으로 스크롤하면 다음 페이지를 요청한다.
/// - 첫 페이지가 화면을 다 채우지 못해도 다음 페이지를 이어서 요청한다.
/// - 아래로 당기면 새로고침 (실패 시 기존 목록 유지 + 에러 스낵바)
/// - 다음 페이지 실패 시 리스트 하단에 "다시 시도" 버튼 (자동으로 계속 재시도하지 않음)
class PaginationListView<T extends IModelWithId> extends StatefulWidget {
  final Widget Function(BuildContext context, int index, T item) itemBuilder;

  /// 아이템 사이 구분선 (예 : (_, _) => const Divider(height: 1))
  final IndexedWidgetBuilder? separatorBuilder;

  /// 빈 목록일 때 보여줄 위젯 (기본 : "표시할 항목이 없어요.")
  final WidgetBuilder? emptyBuilder;

  final EdgeInsetsGeometry? padding;
  final double loadMoreOffset;

  const PaginationListView({
    super.key,
    required this.itemBuilder,
    this.separatorBuilder,
    this.emptyBuilder,
    this.padding,
    this.loadMoreOffset = 300,
  });

  @override
  State<PaginationListView<T>> createState() => _PaginationListViewState<T>();
}

class _PaginationListViewState<T extends IModelWithId>
    extends State<PaginationListView<T>> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_loadMoreIfNeeded);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  PaginationBloc<T> get _bloc => context.read<PaginationBloc<T>>();

  /// 리스트 끝 근처면 다음 페이지 요청
  /// (다음 페이지 실패 상태에서는 사용자가 "다시 시도"를 누를 때까지 요청하지 않는다)
  void _loadMoreIfNeeded() {
    if (!_controller.hasClients) return;
    if (_bloc.state is CursorPaginationFetchMoreError) return;

    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - widget.loadMoreOffset) {
      _bloc.add(const PaginationFetchedMore());
    }
  }

  Future<void> _refresh() async {
    final done = Completer<void>();
    _bloc.add(PaginationRefreshed(completer: done));
    try {
      await done.future;
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PaginationBloc<T>>().state;

    return switch (state) {
      CursorPaginationLoading() => const Center(
        child: CircularProgressIndicator(),
      ),
      CursorPaginationError(:final error) => _ErrorView(
        error: error,
        onRetry: () => _bloc.add(const PaginationFetched()),
      ),
      CursorPagination<T>() => _buildList(state),
      // 다른 타입의 CursorPagination 이 들어오는 경우는 없지만 sealed switch 를 위해 둔다.
      CursorPagination() => const SizedBox.shrink(),
    };
  }

  Widget _buildList(CursorPagination<T> state) {
    final data = state.data;

    // 첫 페이지가 화면을 다 채우지 못한 경우를 위해 그린 뒤 한 번 더 확인
    if (state is! CursorPaginationFetchingMore<T>) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadMoreIfNeeded();
      });
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: data.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                widget.emptyBuilder?.call(context) ??
                    Center(
                      child: Text(
                        context.l10n.paginationEmpty,
                        style: TextStyle(color: context.colors.textTertiary),
                      ),
                    ),
              ],
            )
          : ListView.separated(
              controller: _controller,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: widget.padding,
              itemCount: data.length + 1, // 마지막 1개 : 하단 로딩 / 다시 시도
              separatorBuilder: (context, index) => index < data.length - 1
                  ? (widget.separatorBuilder?.call(context, index) ??
                        const SizedBox.shrink())
                  : const SizedBox.shrink(),
              itemBuilder: (context, index) {
                if (index == data.length) return _buildFooter(state);
                return widget.itemBuilder(context, index, data[index]);
              },
            ),
    );
  }

  Widget _buildFooter(CursorPagination<T> state) {
    if (state is CursorPaginationFetchMoreError<T>) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(
              context.l10n.paginationFetchMoreFailed,
              style: TextStyle(color: context.colors.textTertiary),
            ),
            TextButton(
              onPressed: () => _bloc.add(const PaginationFetchedMore()),
              child: Text(context.l10n.commonRetry),
            ),
          ],
        ),
      );
    }

    if (state.meta.hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return const SizedBox(height: 24); // 마지막 페이지
  }
}

/// 첫 페이지 에러 화면
class _ErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 48,
              color: context.colors.iconSubtle,
            ),
            const SizedBox(height: 12),
            Text(l10n.homeLoadFailed),
            const SizedBox(height: 4),
            Text(
              AppException.from(error).message(l10n),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: context.colors.textTertiary,
              ),
            ),
            TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}
