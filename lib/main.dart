import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/const/env.dart';
import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/network/connectivity_cubit.dart';
import 'package:jjajwo/common/notification/local_notification_service.dart';
import 'package:jjajwo/common/notification/notification_tap_handler.dart';
import 'package:jjajwo/common/theme/app_theme.dart';
import 'package:jjajwo/common/theme/theme_mode_cubit.dart';
import 'package:jjajwo/common/view_component/offline_banner.dart';
import 'package:jjajwo/l10n/l10n.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Flutter 엔진과 위젯 바인딩을 먼저 초기화

  /// 화면 세로 고정
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  /// 로컬 알림 초기화 (권한 요청은 필요한 화면에서 requestPermission() 호출)
  await LocalNotificationService.instance.init();

  // TODO: 소셜 로그인 SDK / Firebase 등 초기화는 이곳에서 진행
  // KakaoSdk.init(nativeAppKey: '...');
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  /// 서비스 / Repository / 앱 전역 Bloc·Cubit 등록 (common/di/locator.dart)
  setupLocator();

  /// 알림 탭 시 payload 경로로 화면 이동
  getIt<NotificationTapHandler>().start();

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    /// 앱 전역 Bloc / Cubit 을 위젯 트리에 연결 (생성 / close 는 getIt 이 담당)
    /// 화면에서는 context.read<AuthBloc>() / context.watch<ThemeModeCubit>() 처럼 꺼내 쓴다.
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<AuthBloc>()),
        BlocProvider.value(value: getIt<AppUpdateCubit>()),
        BlocProvider.value(value: getIt<ThemeModeCubit>()),
        BlocProvider.value(value: getIt<ConnectivityCubit>()),
      ],
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        builder: (context, themeMode) => _buildApp(themeMode),
      ),
    );
  }

  Widget _buildApp(ThemeMode themeMode) {
    return MaterialApp.router(
      title: 'Flutter Start Pack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: getIt<GoRouter>(),

      /// 모든 화면 공통
      ///   - 네트워크 끊김 배너
      ///   - dev / staging 실행 시 우측 상단에 Flavor 표시 (prod 에서는 숨김)
      builder: (context, child) {
        final app = OfflineBanner(child: child ?? const SizedBox.shrink());
        if (Env.isProd) return app;

        return Banner(
          message: Env.flavor.name.toUpperCase(),
          location: BannerLocation.topEnd,
          color: Env.flavor == Flavor.dev ? Colors.green : Colors.orange,
          child: app,
        );
      },

      /// 다국어 : 기기 언어(ko / en)를 따르고, 지원하지 않는 언어면 supportedLocales 의 첫 번째(en)로 표시
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
