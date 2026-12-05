import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/model/app_version_info.dart';
import 'package:jjajwo/common/app_update/provider/app_update_provider.dart';
import 'package:jjajwo/common/app_update/view/force_update_screen.dart';
import 'package:jjajwo/common/dio/sample/sample_post_model.dart';
import 'package:jjajwo/common/dio/sample/sample_post_pagination.dart';
import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';
import 'package:jjajwo/common/notification/notification_tap_handler.dart';
import 'package:jjajwo/common/view/splash_screen.dart';
import 'package:jjajwo/lobby/lobby_screen.dart';
import 'package:jjajwo/main.dart';
import 'package:jjajwo/user/model/user_model.dart';
import 'package:jjajwo/user/provider/auth_state_provider.dart';
import 'package:jjajwo/user/view/social_login_screen.dart';

/// Splash 대기(getMe) 없이 상태를 직접 바꿀 수 있는 테스트용 Notifier
class FakeAuthStateNotifier extends AuthStateNotifier {
  @override
  Future<void> getMe() async {}

  void setUser(UserModelBase? user) => state = user;
}

/// 버전 확인 없이 업데이트 상태를 직접 바꿀 수 있는 테스트용 Notifier
class FakeAppUpdateNotifier extends AppUpdateNotifier {
  @override
  AppUpdateStatus build() => const AppUpdateNone();

  @override
  Future<void> check() async {}

  void setStatus(AppUpdateStatus status) => state = status;
}

const _versionInfo = AppVersionInfo(minVersion: '1.2.0', latestVersion: '1.4.0');

/// Lobby 홈 탭이 실제 API 를 호출하지 않도록 빈 목록을 돌려주는 Repository
class _EmptyPostRepository implements IBasePaginationRepository<SamplePostModel> {
  @override
  Future<CursorPagination<SamplePostModel>> paginate({PaginationParams params = const PaginationParams()}) async =>
      CursorPagination(meta: CursorPaginationMeta(hasMore: false), data: []);
}

final _dummyUser = UserModel(
  id: 1,
  name: '테스트',
  email: 'test@example.com',
  loginType: SocialLoginType.google,
);

void main() {
  late FakeAuthStateNotifier authNotifier;
  late FakeAppUpdateNotifier appUpdate;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    authNotifier = FakeAuthStateNotifier();
    appUpdate = FakeAppUpdateNotifier();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(() => authNotifier),
          appUpdateProvider.overrideWith(() => appUpdate),
          notificationTapHandlerProvider.overrideWith((ref) {}),
          samplePostPaginationRepositoryProvider.overrideWithValue(_EmptyPostRepository()),
        ],
        child: const App(),
      ),
    );
    await tester.pump();
  }

  /// Splash 의 CircularProgressIndicator 때문에 pumpAndSettle 대신 몇 프레임만 진행한다.
  Future<void> changeUser(WidgetTester tester, UserModelBase? user) async {
    authNotifier.setUser(user);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('앱 진입 시(Loading) Splash 화면을 보여준다', (tester) async {
    await pumpApp(tester);

    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('로그인 정보가 없으면(null) 로그인 화면으로 이동한다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('로그인에 실패하면(Error) 로그인 화면에 머무른다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);
    await changeUser(tester, UserModelError(message: 'fail'));

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('로그인하면(UserModel) Lobby 로, 로그아웃하면 다시 로그인 화면으로 이동한다', (tester) async {
    await pumpApp(tester);
    await changeUser(tester, null);
    await changeUser(tester, _dummyUser);

    expect(find.byType(LobbyScreen), findsOneWidget);

    await changeUser(tester, null);

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('구글 로그인 중 ProviderContainer가 해제되면 로그인 결과를 버린다', (tester) async {
    final container = ProviderContainer(
      overrides: [authStateProvider.overrideWith(() => authNotifier)],
    );
    final login = container.read(authStateProvider.notifier).googleLogin();
    container.dispose();

    await tester.pump(const Duration(seconds: 1));
    expect(await login, isFalse);
  });

  Future<void> changeUpdate(WidgetTester tester, AppUpdateStatus status) async {
    appUpdate.setStatus(status);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('업데이트 확인 중에는 로그인 정보가 없어도 Splash 에 머무른다', (tester) async {
    await pumpApp(tester);
    await changeUpdate(tester, const AppUpdateChecking());
    await changeUser(tester, null);

    expect(find.byType(SplashScreen), findsOneWidget);

    await changeUpdate(tester, const AppUpdateNone());

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('강제 업데이트면 업데이트 화면으로 가고, 로그인해도 벗어나지 못한다', (tester) async {
    await pumpApp(tester);
    await changeUpdate(
      tester,
      const AppUpdateRequired(currentVersion: '1.0.0', info: _versionInfo, storeUrl: 'https://store'),
    );

    expect(find.byType(ForceUpdateScreen), findsOneWidget);
    expect(find.textContaining('1.2.0'), findsOneWidget); // 필요한 버전 표시

    await changeUser(tester, _dummyUser);

    expect(find.byType(ForceUpdateScreen), findsOneWidget);
    expect(find.byType(LobbyScreen), findsNothing);
  });

  testWidgets('권장 업데이트면 Splash 에서 다이얼로그를 띄우고, "나중에" 를 누르면 진행한다', (tester) async {
    await pumpApp(tester);
    await changeUpdate(
      tester,
      const AppUpdateOptional(currentVersion: '1.2.0', info: _versionInfo, storeUrl: 'https://store'),
    );
    await changeUser(tester, null);

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('1.4.0'), findsOneWidget); // 최신 버전 표시

    await tester.tap(find.byType(TextButton)); // 나중에
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SocialLoginScreen), findsOneWidget);
    expect(appUpdate.state, isA<AppUpdateNone>());
  });
}
