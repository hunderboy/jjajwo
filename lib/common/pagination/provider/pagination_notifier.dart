import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';

/// 공통 커서 페이지네이션 Notifier
///
/// 목록마다 repository 만 지정해서 상속한다.
///
/// ```dart
/// class PostPaginationNotifier extends PaginationNotifier<PostModel> {
///   @override
///   IBasePaginationRepository<PostModel> get repository => ref.read(postRepositoryProvider);
/// }
///
/// final postPaginationProvider =
///     NotifierProvider<PostPaginationNotifier, CursorPaginationBase>(PostPaginationNotifier.new);
/// ```
///
/// 화면에서는 PaginationListView(provider: postPaginationProvider, ...) 로 사용한다.
abstract class PaginationNotifier<T extends IModelWithId> extends Notifier<CursorPaginationBase> {
  /// 데이터를 가져올 Repository
  IBasePaginationRepository<T> get repository;

  /// 한 번에 가져올 개수
  int get fetchCount => 20;

  /// 요청 번호 : 새로고침 중에 이전 요청(다음 페이지 등)의 응답이 늦게 도착하면 무시하기 위해 사용
  int _requestId = 0;

  @override
  CursorPaginationBase build() {
    final buildRef = ref;
    Future.microtask(() async {
      if (buildRef.mounted) await paginate();
    });
    return CursorPaginationLoading();
  }

  /// 첫 페이지 요청 (처음 진입 / 에러 화면에서 다시 시도)
  Future<void> paginate() async {
    final operationRef = ref;
    final id = ++_requestId;
    state = CursorPaginationLoading();

    try {
      final resp = await repository.paginate(params: PaginationParams(count: fetchCount));
      if (operationRef.mounted && id == _requestId) state = resp;
    } catch (e) {
      if (operationRef.mounted && id == _requestId) state = CursorPaginationError(e);
    }
  }

  /// 새로고침 (Pull to refresh)
  /// 기존 데이터를 보여준 채 첫 페이지를 다시 받는다.
  /// 실패하면 기존 데이터를 그대로 두고 에러를 던진다. (화면에서 스낵바로 알림)
  Future<void> refresh() async {
    final current = state;
    if (current is! CursorPagination<T>) return paginate();

    final operationRef = ref;
    final id = ++_requestId;
    try {
      final resp = await repository.paginate(params: PaginationParams(count: fetchCount));
      if (operationRef.mounted && id == _requestId) state = resp;
    } catch (_) {
      if (operationRef.mounted && id == _requestId) state = CursorPagination<T>(meta: current.meta, data: current.data);
      rethrow;
    }
  }

  /// 다음 페이지 요청 (리스트 끝에 가까워지면 PaginationListView 가 호출)
  /// 이미 불러오는 중이거나, 다음 페이지가 없으면 무시한다.
  Future<void> fetchMore() async {
    final current = state;
    if (current is! CursorPagination<T> ||
        current is CursorPaginationFetchingMore<T> ||
        !current.meta.hasMore ||
        current.data.isEmpty) {
      return;
    }

    final operationRef = ref;
    final id = ++_requestId;
    state = CursorPaginationFetchingMore<T>(meta: current.meta, data: current.data);

    try {
      final resp = await repository.paginate(
        params: PaginationParams(after: current.data.last.id.toString(), count: fetchCount),
      );
      if (operationRef.mounted && id == _requestId) {
        state = CursorPagination<T>(meta: resp.meta, data: [...current.data, ...resp.data]);
      }
    } catch (e) {
      if (operationRef.mounted && id == _requestId) {
        state = CursorPaginationFetchMoreError<T>(meta: current.meta, data: current.data, error: e);
      }
    }
  }
}
