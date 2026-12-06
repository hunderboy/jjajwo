import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';

/// 페이지네이션 이벤트 -------------------------------------------------------------------
sealed class PaginationEvent {
  const PaginationEvent();
}

/// 첫 페이지 요청 (처음 진입 시 자동 / 에러 화면에서 다시 시도)
class PaginationFetched extends PaginationEvent {
  const PaginationFetched();
}

/// 다음 페이지 요청 (리스트 끝에 가까워지면 PaginationListView 가 전달)
class PaginationFetchedMore extends PaginationEvent {
  const PaginationFetchedMore();
}

/// 새로고침 (Pull to refresh)
/// [completer] 로 끝난 시점과 실패를 돌려받는다. (RefreshIndicator 대기 / 실패 스낵바)
class PaginationRefreshed extends PaginationEvent {
  final Completer<void>? completer;

  const PaginationRefreshed({this.completer});
}

/// 공통 커서 페이지네이션 Bloc
///
/// 목록마다 Repository 만 넣어서 만든다. 생성되면 첫 페이지를 바로 요청한다.
///
/// ```dart
/// BlocProvider(
///   create: (_) => PaginationBloc<PostModel>(repository: getIt<IBasePaginationRepository<PostModel>>()),
///   child: PaginationListView<PostModel>(itemBuilder: ...),
/// )
/// ```
class PaginationBloc<T extends IModelWithId>
    extends Bloc<PaginationEvent, CursorPaginationBase> {
  /// 데이터를 가져올 Repository
  final IBasePaginationRepository<T> repository;

  /// 한 번에 가져올 개수
  final int fetchCount;

  /// 요청 번호 : 새로고침 중에 이전 요청(다음 페이지 등)의 응답이 늦게 도착하면 무시하기 위해 사용
  int _requestId = 0;

  PaginationBloc({required this.repository, this.fetchCount = 20})
    : super(CursorPaginationLoading()) {
    on<PaginationFetched>(_onFetched);
    on<PaginationFetchedMore>(_onFetchedMore);
    on<PaginationRefreshed>(_onRefreshed);

    add(const PaginationFetched());
  }

  /// 첫 페이지 요청
  Future<void> _onFetched(
    PaginationFetched event,
    Emitter<CursorPaginationBase> emit,
  ) async {
    final id = ++_requestId;
    emit(CursorPaginationLoading());

    try {
      final resp = await repository.paginate(
        params: PaginationParams(count: fetchCount),
      );
      if (id == _requestId) emit(resp);
    } catch (e) {
      if (id == _requestId) emit(CursorPaginationError(e));
    }
  }

  /// 새로고침 : 기존 데이터를 보여준 채 첫 페이지를 다시 받는다.
  /// 실패하면 기존 데이터를 그대로 두고 completer 로 에러를 전달한다. (화면에서 스낵바로 알림)
  Future<void> _onRefreshed(
    PaginationRefreshed event,
    Emitter<CursorPaginationBase> emit,
  ) async {
    final current = state;
    if (current is! CursorPagination<T>) {
      await _onFetched(const PaginationFetched(), emit);
      event.completer?.complete();
      return;
    }

    final id = ++_requestId;
    try {
      final resp = await repository.paginate(
        params: PaginationParams(count: fetchCount),
      );
      if (id == _requestId) emit(resp);
      event.completer?.complete();
    } catch (e, stack) {
      if (id == _requestId) {
        emit(CursorPagination<T>(meta: current.meta, data: current.data));
      }
      event.completer?.completeError(e, stack);
    }
  }

  /// 다음 페이지 요청
  /// 이미 불러오는 중이거나, 다음 페이지가 없으면 무시한다.
  Future<void> _onFetchedMore(
    PaginationFetchedMore event,
    Emitter<CursorPaginationBase> emit,
  ) async {
    final current = state;
    if (current is! CursorPagination<T> ||
        current is CursorPaginationFetchingMore<T> ||
        !current.meta.hasMore ||
        current.data.isEmpty) {
      return;
    }

    final id = ++_requestId;
    emit(
      CursorPaginationFetchingMore<T>(meta: current.meta, data: current.data),
    );

    try {
      final resp = await repository.paginate(
        params: PaginationParams(
          after: current.data.last.id.toString(),
          count: fetchCount,
        ),
      );
      if (id == _requestId) {
        emit(
          CursorPagination<T>(
            meta: resp.meta,
            data: [...current.data, ...resp.data],
          ),
        );
      }
    } catch (e) {
      if (id == _requestId) {
        emit(
          CursorPaginationFetchMoreError<T>(
            meta: current.meta,
            data: current.data,
            error: e,
          ),
        );
      }
    }
  }
}
