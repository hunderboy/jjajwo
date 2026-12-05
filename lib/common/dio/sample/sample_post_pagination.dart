import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jjajwo/common/dio/sample/sample_post_model.dart';
import 'package:jjajwo/common/dio/sample/sample_repository.dart';
import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/provider/pagination_notifier.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';

/// 샘플 게시글 페이지네이션 (Lobby 홈 탭에서 사용)
///
/// 실제 서버가 CursorPagination 형식으로 응답하면 이 변환 클래스 없이
/// Retrofit Repository 가 IBasePaginationRepository 를 바로 구현하면 된다.
/// (base_pagination_repository.dart 의 예시 참고)
final samplePostPaginationProvider =
    NotifierProvider<SamplePostPaginationNotifier, CursorPaginationBase>(SamplePostPaginationNotifier.new);

class SamplePostPaginationNotifier extends PaginationNotifier<SamplePostModel> {
  @override
  IBasePaginationRepository<SamplePostModel> get repository => ref.read(samplePostPaginationRepositoryProvider);
}

final samplePostPaginationRepositoryProvider = Provider<IBasePaginationRepository<SamplePostModel>>((ref) {
  return SamplePostPaginationRepository(ref.watch(sampleRepositoryProvider));
});

/// jsonplaceholder 응답(List)을 CursorPagination 으로 변환한다.
/// 게시글 id 가 1 부터 순서대로라서 "after = 마지막 id" 를 "_start = 건너뛸 개수" 로 그대로 쓸 수 있다.
class SamplePostPaginationRepository implements IBasePaginationRepository<SamplePostModel> {
  final SampleRepository api;

  SamplePostPaginationRepository(this.api);

  @override
  Future<CursorPagination<SamplePostModel>> paginate({PaginationParams params = const PaginationParams()}) async {
    final count = params.count ?? 20;
    final start = int.tryParse(params.after ?? '') ?? 0;

    final items = await api.getPostsPage(start, count);

    return CursorPagination(
      meta: CursorPaginationMeta(hasMore: items.length == count, count: items.length),
      data: items,
    );
  }
}
