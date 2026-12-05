import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/model_with_id.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/provider/pagination_notifier.dart';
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
  Future<CursorPagination<Item>> paginate({PaginationParams params = const PaginationParams()}) async {
    requests.add(params);
    await (gate?.future ?? Future<void>.value());
    if (fail) throw Exception('fail');

    final after = int.tryParse(params.after ?? '') ?? 0;
    final count = params.count ?? 20;
    final items = [for (var id = after + 1; id <= total && id <= after + count; id++) Item(id)];

    return CursorPagination(
      meta: CursorPaginationMeta(hasMore: after + items.length < total, count: items.length),
      data: items,
    );
  }
}

final fakeRepositoryProvider = Provider<FakeRepository>((ref) => FakeRepository());

class ItemPaginationNotifier extends PaginationNotifier<Item> {
  @override
  IBasePaginationRepository<Item> get repository => ref.read(fakeRepositoryProvider);
}

final itemPaginationProvider =
    NotifierProvider<ItemPaginationNotifier, CursorPaginationBase>(ItemPaginationNotifier.new);

void main() {
  late FakeRepository repo;
  late ProviderContainer container;

  ItemPaginationNotifier notifier() => container.read(itemPaginationProvider.notifier);
  CursorPaginationBase state() => container.read(itemPaginationProvider);
  List<int> ids() => (state() as CursorPagination<Item>).data.map((e) => e.id).toList();

  /// 첫 페이지 요청이 끝날 때까지 대기
  Future<void> loadFirstPage() async {
    container.read(itemPaginationProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  setUp(() {
    repo = FakeRepository();
    container = ProviderContainer(overrides: [fakeRepositoryProvider.overrideWithValue(repo)]);
  });

  tearDown(() => container.dispose());

  group('PaginationNotifier', () {
    test('처음에는 Loading 이고, 첫 페이지 20개를 불러온다', () async {
      expect(container.read(itemPaginationProvider), isA<CursorPaginationLoading>());

      await loadFirstPage();

      expect(ids(), List.generate(20, (i) => i + 1));
      expect((state() as CursorPagination).meta.hasMore, isTrue);
      expect(repo.requests.single.after, isNull);
    });

    test('fetchMore 는 마지막 id 를 커서로 다음 페이지를 이어 붙인다', () async {
      await loadFirstPage();

      await notifier().fetchMore();

      expect(repo.requests.last.after, '20');
      expect(ids(), List.generate(40, (i) => i + 1));
    });

    test('마지막 페이지 이후에는 요청하지 않는다', () async {
      await loadFirstPage();
      await notifier().fetchMore(); // 21 ~ 40
      await notifier().fetchMore(); // 41 ~ 50 (hasMore = false)
      final requestCount = repo.requests.length;

      await notifier().fetchMore();

      expect(ids().length, 50);
      expect((state() as CursorPagination).meta.hasMore, isFalse);
      expect(repo.requests.length, requestCount);
    });

    test('다음 페이지를 불러오는 중에 fetchMore 를 또 호출하면 무시한다', () async {
      await loadFirstPage();
      repo.gate = Completer<void>();

      final first = notifier().fetchMore();
      expect(state(), isA<CursorPaginationFetchingMore<Item>>());
      final second = notifier().fetchMore();

      repo.gate!.complete();
      await Future.wait([first, second]);

      expect(repo.requests.length, 2); // 첫 페이지 + 다음 페이지 1번
      expect(ids().length, 40);
    });

    test('첫 페이지 실패 → Error, paginate 로 다시 시도', () async {
      repo.fail = true;
      await loadFirstPage();
      expect(state(), isA<CursorPaginationError>());

      repo.fail = false;
      await notifier().paginate();

      expect(ids().length, 20);
    });

    test('다음 페이지 실패 → 기존 데이터를 유지한 채 FetchMoreError, 다시 시도하면 이어 붙인다', () async {
      await loadFirstPage();
      repo.fail = true;

      await notifier().fetchMore();

      expect(state(), isA<CursorPaginationFetchMoreError<Item>>());
      expect(ids().length, 20);

      repo.fail = false;
      await notifier().fetchMore();

      expect(state(), isNot(isA<CursorPaginationFetchMoreError<Item>>()));
      expect(ids().length, 40);
    });

    test('refresh 는 첫 페이지로 교체하고, 실패하면 기존 데이터를 유지한 채 에러를 던진다', () async {
      await loadFirstPage();
      await notifier().fetchMore();
      expect(ids().length, 40);

      await notifier().refresh();
      expect(ids().length, 20);

      await notifier().fetchMore();
      repo.fail = true;
      await expectLater(notifier().refresh(), throwsException);
      expect(ids().length, 40);
    });

    test('새로고침 중 늦게 도착한 다음 페이지 응답은 무시한다', () async {
      await loadFirstPage();
      repo.gate = Completer<void>();

      final more = notifier().fetchMore();
      final refresh = notifier().refresh();
      repo.gate!.complete();
      await Future.wait([more, refresh]);

      expect(ids(), List.generate(20, (i) => i + 1));
    });
  });

  group('PaginationListView', () {
    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light, // context.colors 사용
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: PaginationListView<Item>(
                provider: itemPaginationProvider,
                itemBuilder: (_, _, item) => SizedBox(height: 60, child: Text('item ${item.id}')),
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
