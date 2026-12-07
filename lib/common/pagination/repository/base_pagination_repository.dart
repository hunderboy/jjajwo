import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';

/// 페이지네이션을 지원하는 Repository 가 구현하는 인터페이스
///
/// 서버가 CursorPagination 형식으로 응답하면 Retrofit Repository 가 바로 구현할 수 있다.
///
/// ```dart
/// @RestApi()
/// abstract class PostRepository implements IBasePaginationRepository<PostModel> {
///   factory PostRepository(Dio dio, {String? baseUrl}) = _PostRepository;
///
///   @override
///   @GET('/posts')
///   Future<CursorPagination<PostModel>> paginate({
///     @Queries() PaginationParams params = const PaginationParams(),
///   });
/// }
/// ```
///
/// 응답 형식이 다르면 sample/sample_post_pagination.dart 처럼 변환하는 클래스를 만든다.
abstract interface class IBasePaginationRepository<T extends IModelWithId> {
  Future<CursorPagination<T>> paginate({
    PaginationParams params = const PaginationParams(),
  });
}
