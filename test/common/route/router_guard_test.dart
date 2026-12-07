import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/model/app_version_info.dart';
import 'package:jjajwo/common/app_update/repository/app_version_repository.dart';
import 'package:jjajwo/common/app_update/view/force_update_screen.dart';
import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/dio/sample/sample_post_model.dart';
import 'package:jjajwo/common/pagination/model/cursor_pagination_model.dart';
import 'package:jjajwo/common/pagination/model/pagination_params.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';
import 'package:jjajwo/common/route/router_guard.dart';
import 'package:jjajwo/common/view/splash_screen.dart';
import 'package:jjajwo/formation/view/formation_screen.dart';
import 'package:jjajwo/lobby/lobby_screen.dart';
import 'package:jjajwo/main.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';
import 'package:jjajwo/user/model/user_model.dart';
import 'package:jjajwo/user/view/social_login_screen.dart';

/// Splash 대기(AuthStarted) 없이 상태를 직접 바꿀 수 있는 테스트용 Bloc
class FakeAuthBloc extends AuthBloc {
  FakeAuthBloc() : super(storage: const FlutterSecureStorage());

  void setUser(UserModelBase? user) => emit(user);
}

/// 버전 확인 없이 업데이트 상태를 직접 바꿀 수 있는 테스트용 Cubit
class FakeAppUpdateCubit extends AppUpdateCubit {
  FakeAppUpdateCubit()
    : super(
        repository: _NoVersionRepository(),
        storage: const FlutterSecureStorage(),
      ) {
    emit(const AppUpdateNone());
  }

  @override
  Future<void> check() async {}

  void setStatus(AppUpdateStatus status) => emit(status);
}

class _NoVersionRepository implements IAppVersionRepository {
  @override
  Future<AppVersionInfo> fetchVersionInfo(String platform) =>
      throw UnimplementedError();
}

const _versionInfo = AppVersionInfo(
  minVersion: '1.2.0',
  latestVersion: '1.4.0',
);

/// Lobby 홈 탭이 실제 API 를 호출하지 않도록 빈 목록을 돌려주는 Repository
class _EmptyPostRepository
    implements IBasePaginationRepository<SamplePostModel> {
  @override
  Future<CursorPagination<SamplePostModel>> paginate({
    PaginationParams params = const PaginationParams(),
  }) async =>
      CursorPagination(meta: CursorPaginationMeta(hasMore: false), data: []);
}

final _dummyUser = UserModel(
  id: 1,
  name: '테스트',
  email: 'test@example.com',
  loginType: SocialLoginType.google,
);

void main() {
  late FakeAuthBloc authBloc;
  late FakeAppUpdateCubit appUpdate;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await getIt.reset();
    setupLocator();

    authBloc = FakeAuthBloc();
    appUpdate = FakeAppUpdateCubit();
    await getIt.unregister<AuthBloc>();
    await getIt.unregister<AppUpdateCubit>();
    await getIt.unregister<IBasePaginationRepository<SamplePostModel>>();
    await getIt.unregister<RouterGuard>();
    getIt
      ..registerSingleton<AuthBloc>(authBloc, dispose: (bloc) => bloc.close())
      ..registerSingleton<AppUpdateCubit>(
        appUpdate,
        dispose: (cubit) => cubit.close(),
      )
      ..registerSingleton<IBasePaginationRepository<SamplePostModel>>(
        _EmptyPostRepository(),
      )
      // 기본 흐름(Splash → Login → Lobby)을 확인하기 위해 임시 고정 화면 없이 만든다.
      ..registerSingleton<RouterGuard>(
        RouterGuard(authBloc: authBloc, appUpdateCubit: appUpdate),
        dispose: (guard) => guard.dispose(),
      );
  });

  tearDown(() => getIt.reset());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pump();
  }

  /// Splash 의 CircularProgressIndicator 때문에 pumpAndSettle 대신 몇 프레임만 진행한다.
  Future<void> changeUser(WidgetTester tester, UserModelBase? user) async {
    authBloc.setUser(user);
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

  testWidgets('로그인하면(UserModel) Lobby 로, 로그아웃하면 다시 로그인 화면으로 이동한다', (
    tester,
  ) async {
    await pumpApp(tester);
    await changeUser(tester, null);
    await changeUser(tester, _dummyUser);

    expect(find.byType(LobbyScreen), findsOneWidget);

    await changeUser(tester, null);

    expect(find.byType(SocialLoginScreen), findsOneWidget);
  });

  testWidgets('고정 화면(fixedLocation)을 지정하면 Splash 후 로그인 상태와 상관없이 그 화면으로 간다', (
    tester,
  ) async {
    await getIt.unregister<RouterGuard>();
    getIt.registerSingleton<RouterGuard>(
      RouterGuard(
        authBloc: authBloc,
        appUpdateCubit: appUpdate,
        fixedLocation: '/formation',
      ),
      dispose: (guard) => guard.dispose(),
    );

    await pumpApp(tester);
    expect(find.byType(SplashScreen), findsOneWidget);

    await changeUser(tester, null);
    expect(find.byType(FormationScreen), findsOneWidget);
    expect(find.byType(SocialLoginScreen), findsNothing);
  });

  test('구글 로그인 중 AuthBloc 이 닫히면 로그인 결과를 버린다', () async {
    final bloc = AuthBloc(storage: const FlutterSecureStorage());
    bloc.add(const AuthLoginRequested(SocialLoginType.google));
    await pumpEventQueue();
    expect(bloc.state, isA<UserModelLoading>());

    await bloc.close(); // 진행 중인 로그인(1초)이 끝날 때까지 기다린 뒤 닫힌다

    expect(bloc.state, isA<UserModelLoading>()); // 닫힌 뒤 도착한 로그인 결과는 반영되지 않음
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
      const AppUpdateRequired(
        currentVersion: '1.0.0',
        info: _versionInfo,
        storeUrl: 'https://store',
      ),
    );

    expect(find.byType(ForceUpdateScreen), findsOneWidget);
    expect(find.textContaining('1.2.0'), findsOneWidget); // 필요한 버전 표시

    await changeUser(tester, _dummyUser);

    expect(find.byType(ForceUpdateScreen), findsOneWidget);
    expect(find.byType(LobbyScreen), findsNothing);
  });

  testWidgets('권장 업데이트면 Splash 에서 다이얼로그를 띄우고, "나중에" 를 누르면 진행한다', (
    tester,
  ) async {
    await pumpApp(tester);
    await changeUpdate(
      tester,
      const AppUpdateOptional(
        currentVersion: '1.2.0',
        info: _versionInfo,
        storeUrl: 'https://store',
      ),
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
