import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jjajwo/common/const/env.dart';
import 'package:jjajwo/common/notification/local_notification_service.dart';
import 'package:jjajwo/common/notification/notification_tap_handler.dart';
import 'package:jjajwo/common/provider/route/go_router.dart';
import 'package:jjajwo/common/theme/app_theme.dart';
import 'package:jjajwo/common/theme/theme_mode_provider.dart';
import 'package:jjajwo/common/view_component/offline_banner.dart';
import 'package:jjajwo/l10n/l10n.dart';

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

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // routerProvider 생성과 동시에 GoRouter 객체를 반환 받는다.
    final router = ref.watch(routerProvider);

    // 알림 탭 시 payload 경로로 화면 이동
    ref.watch(notificationTapHandlerProvider);

    return MaterialApp.router(
      title: 'Flutter Start Pack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,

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
