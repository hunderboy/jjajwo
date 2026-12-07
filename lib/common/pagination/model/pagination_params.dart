import 'package:json_annotation/json_annotation.dart';

part 'pagination_params.g.dart';

/// 페이지네이션 요청 파라미터 (Query String)
///   after : 이 id 다음부터 (첫 페이지는 null)
///   count : 가져올 개수
///
/// Retrofit 에서는 @Queries() 로 그대로 넘긴다.
/// ```dart
/// Future<CursorPagination<PostModel>> paginate({@Queries() PaginationParams params});
/// ```
///
/// TODO: 서버의 파라미터 이름이 다르면 @JsonKey(name: ...) 로 맞춘다. (예 : cursor, size)
@JsonSerializable(includeIfNull: false)
class PaginationParams {
  final String? after;
  final int? count;

  const PaginationParams({this.after, this.count});

  PaginationParams copyWith({String? after, int? count}) {
    return PaginationParams(
      after: after ?? this.after,
      count: count ?? this.count,
    );
  }

  factory PaginationParams.fromJson(Map<String, dynamic> json) =>
      _$PaginationParamsFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationParamsToJson(this);
}
