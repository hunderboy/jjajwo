import 'package:json_annotation/json_annotation.dart';

part 'cursor_pagination_model.g.dart';

/// 페이지네이션 상태 (PaginationBloc 의 state)
///
/// ```
/// CursorPaginationLoading          : 첫 페이지 불러오는 중
/// CursorPaginationError            : 첫 페이지 실패 (데이터 없음)
/// CursorPagination<T>              : 데이터 있음
///   ├ CursorPaginationFetchingMore : 다음 페이지 불러오는 중 (기존 데이터 유지)
///   └ CursorPaginationFetchMoreError : 다음 페이지 실패 (기존 데이터 유지, 리스트 하단에 다시 시도)
/// ```
sealed class CursorPaginationBase {}

class CursorPaginationLoading extends CursorPaginationBase {}

class CursorPaginationError extends CursorPaginationBase {
  final Object error;

  CursorPaginationError(this.error);
}

/// 서버 응답 형식
///   { "meta": { "hasMore": true, "count": 20 }, "data": [ ... ] }
///
/// TODO: 서버 응답 형식이 다르면 이 모델(또는 Repository 에서 변환)을 맞춘다.
@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class CursorPagination<T> extends CursorPaginationBase {
  final CursorPaginationMeta meta;
  final List<T> data;

  CursorPagination({required this.meta, required this.data});

  CursorPagination<T> copyWith({CursorPaginationMeta? meta, List<T>? data}) {
    return CursorPagination<T>(
      meta: meta ?? this.meta,
      data: data ?? this.data,
    );
  }

  factory CursorPagination.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$CursorPaginationFromJson(json, fromJsonT);
}

@JsonSerializable(createToJson: false)
class CursorPaginationMeta {
  /// 다음 페이지가 있는지
  final bool hasMore;

  /// 이번 응답의 개수
  final int? count;

  CursorPaginationMeta({required this.hasMore, this.count});

  factory CursorPaginationMeta.fromJson(Map<String, dynamic> json) =>
      _$CursorPaginationMetaFromJson(json);
}

/// 다음 페이지 불러오는 중
class CursorPaginationFetchingMore<T> extends CursorPagination<T> {
  CursorPaginationFetchingMore({required super.meta, required super.data});
}

/// 다음 페이지 불러오기 실패
class CursorPaginationFetchMoreError<T> extends CursorPagination<T> {
  final Object error;

  CursorPaginationFetchMoreError({
    required super.meta,
    required super.data,
    required this.error,
  });
}
