import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/pagination/bloc/pagination_bloc.dart';
import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';
import 'package:jjajwo/common/pagination/view/pagination_list_view.dart';
import 'package:jjajwo/common/theme/app_theme.dart';
import 'package:jjajwo/l10n/l10n.dart';

class Item implements IModelWithId {
  @override
  final int id;

  Item(this.id);
}

/// id 1 ~ total 까지 있는 가짜 서버
class FakeRepository implements IBasePaginationRepository<Item> {
  int total;
  bool fail = false;
  final List<PaginationParams> requests = [];

  /// 설정하면 응답을 직접 완료할 때까지 기다린다. (동시 요청 테스트용)
  Completer<void>? gate;

  FakeRepository({this.total = 50});

  @override
  Future<CursorPagination<Item>> paginate({
    PaginationParams params = const PaginationParams(),
  }) async {
    requests.add(params);
    await (gate?.future ?? Future<void>.value());
    if (fail) throw Exception('fail');

    final after = int.tryParse(params.after ?? '') ?? 0;
    final count = params.count ?? 20;
    final items = [
      for (var id = after + 1; id <= total && id <= after + count; id++)
        Item(id),
    ];

    return CursorPagination(
      meta: CursorPaginationMeta(
        hasMore: after + items.length < total,
        count: items.length,
      ),
      data: items,
    );
  }
}

void main() {
  late FakeRepository repo;
  late PaginationBloc<Item> bloc;

  CursorPaginationBase state() => bloc.state;
  List<int> ids() =>
      (state() as CursorPagination<Item>).data.map((e) => e.id).toList();

  /// 이벤트 처리가 끝날 때까지 대기 (gate 로 막은 요청은 제외)
  Future<void> settle() => pumpEventQueue();

  Future<void> fetchMore() async {
    bloc.add(const PaginationFetchedMore());
    await settle();
  }

  Future<void> refresh() {
    final done = Completer<void>();
    bloc.add(PaginationRefreshed(completer: done));
    return done.future;
  }

  setUp(() => repo = FakeRepository());

  group('PaginationBloc', () {
    setUp(() => bloc = PaginationBloc<Item>(repository: repo));
    tearDown(() => bloc.close());

    test('처음에는 Loading 이고, 첫 페이지 20개를 불러온다', () async {
      expect(bloc.state, isA<CursorPaginationLoading>());

      await settle();

      expect(ids(), List.generate(20, (i) => i + 1));
      expect((state() as CursorPagination).meta.hasMore, isTrue);
      expect(repo.requests.single.after, isNull);
    });

    test('fetchMore 는 마지막 id 를 커서로 다음 페이지를 이어 붙인다', () async {
      await settle();

      await fetchMore();

      expect(repo.requests.last.after, '20');
      expect(ids(), List.generate(40, (i) => i + 1));
    });

    test('마지막 페이지 이후에는 요청하지 않는다', () async {
      await settle();
      await fetchMore(); // 21 ~ 40
      await fetchMore(); // 41 ~ 50 (hasMore = false)
      final requestCount = repo.requests.length;

      await fetchMore();

      expect(ids().length, 50);
      expect((state() as CursorPagination).meta.hasMore, isFalse);
      expect(repo.requests.length, requestCount);
    });

    test('다음 페이지를 불러오는 중에 fetchMore 를 또 호출하면 무시한다', () async {
      await settle();
      repo.gate = Completer<void>();

      bloc.add(const PaginationFetchedMore());
      await settle();
      expect(state(), isA<CursorPaginationFetchingMore<Item>>());
      bloc.add(const PaginationFetchedMore());
      await settle();

      repo.gate!.complete();
      await settle();

      expect(repo.requests.length, 2); // 첫 페이지 + 다음 페이지 1번
      expect(ids().length, 40);
    });

    test('첫 페이지 실패 → Error, paginate 로 다시 시도', () async {
      repo.fail = true;
      await settle();
      expect(state(), isA<CursorPaginationError>());

      repo.fail = false;
      bloc.add(const PaginationFetched());
      await settle();

      expect(ids().length, 20);
    });

    test('다음 페이지 실패 → 기존 데이터를 유지한 채 FetchMoreError, 다시 시도하면 이어 붙인다', () async {
      await settle();
      repo.fail = true;

      await fetchMore();

      expect(state(), isA<CursorPaginationFetchMoreError<Item>>());
      expect(ids().length, 20);

      repo.fail = false;
      await fetchMore();

      expect(state(), isNot(isA<CursorPaginationFetchMoreError<Item>>()));
      expect(ids().length, 40);
    });

    test('refresh 는 첫 페이지로 교체하고, 실패하면 기존 데이터를 유지한 채 에러를 던진다', () async {
      await settle();
      await fetchMore();
      expect(ids().length, 40);

      await refresh();
      expect(ids().length, 20);

      await fetchMore();
      repo.fail = true;
      await expectLater(refresh(), throwsException);
      expect(ids().length, 40);
    });

    test('새로고침 중 늦게 도착한 다음 페이지 응답은 무시한다', () async {
      await settle();
      repo.gate = Completer<void>();

      bloc.add(const PaginationFetchedMore());
      await settle();
      final refreshed = refresh();
      await settle();
      repo.gate!.complete();
      await refreshed;
      await settle();

      expect(ids(), List.generate(20, (i) => i + 1));
    });
  });

  group('PaginationListView', () {
    /// 위젯 테스트는 FakeAsync 안에서 Bloc 을 만들어야 이벤트 처리가 pump 로 진행된다.
    Future<void> pump(WidgetTester tester) async {
      bloc = PaginationBloc<Item>(repository: repo);
      addTearDown(bloc.close);
      await tester.pumpWidget(
        BlocProvider.value(
          value: bloc,
          child: MaterialApp(
            theme: AppTheme.light, // context.colors 사용
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: PaginationListView<Item>(
                itemBuilder: (_, _, item) =>
                    SizedBox(height: 60, child: Text('item ${item.id}')),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('끝까지 스크롤하면 다음 페이지를 불러온다', (tester) async {
      await pump(tester);
      expect(find.text('item 1'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('item 45'), 500);
      await tester.pumpAndSettle();

      expect(find.text('item 45'), findsOneWidget);
      expect(repo.requests.map((r) => r.after), [null, '20', '40']);
    });

    testWidgets('빈 목록이면 빈 화면 문구를 보여준다', (tester) async {
      repo.total = 0;
      await pump(tester);

      expect(find.text('Nothing to show yet.'), findsOneWidget);
    });

    testWidgets('첫 페이지 실패 시 다시 시도 버튼으로 다시 불러온다', (tester) async {
      repo.fail = true;
      await pump(tester);
      expect(find.text('Retry'), findsOneWidget);

      repo.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('item 1'), findsOneWidget);
    });
  });
}
