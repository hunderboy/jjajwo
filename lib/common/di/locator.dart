import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/repository/app_version_repository.dart';
import 'package:jjajwo/common/const/data.dart';
import 'package:jjajwo/common/dio/dio.dart';
import 'package:jjajwo/common/dio/sample/sample_post_model.dart';
import 'package:jjajwo/common/dio/sample/sample_post_pagination.dart';
import 'package:jjajwo/common/dio/sample/sample_repository.dart';
import 'package:jjajwo/common/network/connectivity_cubit.dart';
import 'package:jjajwo/common/notification/local_notification_service.dart';
import 'package:jjajwo/common/notification/notification_tap_handler.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';
import 'package:jjajwo/common/permission/permission_service.dart';
import 'package:jjajwo/common/route/app_router.dart';
import 'package:jjajwo/common/route/router_guard.dart';
import 'package:jjajwo/common/theme/theme_mode_cubit.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';

/// 앱 전역 서비스 로케이터
/// 서비스 / Repository / 앱 전역 Bloc·Cubit 을 한 곳에서 등록하고 `getIt<T>()` 로 꺼내 쓴다.
final getIt = GetIt.instance;

/// main() 에서 runApp 전에 1회 호출한다.
/// 모두 lazy 로 등록하므로 처음 꺼낼 때 만들어진다.
///
/// 테스트에서는 setupLocator() 후 바꿀 대상만 unregister → 가짜 객체를 register 한다.
/// (getIt.reset() 으로 등록을 초기화하고, Bloc / Cubit 은 dispose 에서 close 된다)
void setupLocator() {
  getIt
    // 서비스 -----------------------------------------------------------------------
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<PermissionService>(() => const PermissionService())
    ..registerLazySingleton<LocalNotificationService>(
      () => LocalNotificationService.instance,
    )
    ..registerLazySingleton<Dio>(
      () => createDio(
        storage: getIt(),
        onLogout: () => getIt<AuthBloc>().add(const AuthLogoutRequested()),
      ),
    )
    // Repository -------------------------------------------------------------------
    ..registerLazySingleton<SampleRepository>(
      () => SampleRepository(getIt(), baseUrl: sampleServerIP),
    )
    ..registerLazySingleton<IBasePaginationRepository<SamplePostModel>>(
      () => SamplePostPaginationRepository(getIt()),
    )
    ..registerLazySingleton<IAppVersionRepository>(
      () => AppVersionRepository(getIt(), baseUrl: serverIP),
    )
    // 앱 전역 Bloc / Cubit (main.dart 의 App 에서 BlocProvider.value 로 위젯 트리에 연결) ----
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(storage: getIt())..add(const AuthStarted()),
      dispose: (bloc) => bloc.close(),
    )
    ..registerLazySingleton<AppUpdateCubit>(
      () => AppUpdateCubit(repository: getIt(), storage: getIt())..check(),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<ThemeModeCubit>(
      () => ThemeModeCubit(storage: getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<ConnectivityCubit>(
      () => ConnectivityCubit(),
      dispose: (cubit) => cubit.close(),
    )
    // 라우팅 -----------------------------------------------------------------------
    ..registerLazySingleton<RouterGuard>(
      () => RouterGuard(
        authBloc: getIt(),
        appUpdateCubit: getIt(),
        // 임시 : Splash 후 로그인 없이 포메이션 화면으로 (지우면 Login → Lobby 기본 흐름)
        fixedLocation: '/formation',
      ),
      dispose: (guard) => guard.dispose(),
    )
    ..registerLazySingleton<GoRouter>(
      () => createRouter(getIt()),
      dispose: (router) => router.dispose(),
    )
    ..registerLazySingleton<NotificationTapHandler>(
      () => NotificationTapHandler(
        service: getIt(),
        authBloc: getIt(),
        router: getIt(),
      ),
      dispose: (handler) => handler.dispose(),
    );
}
