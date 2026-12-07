import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/app_update/view/force_update_screen.dart';
import 'package:jjajwo/common/view/notification_test_screen.dart';
import 'package:jjajwo/common/view/permission_test_screen.dart';
import 'package:jjajwo/common/view/splash_screen.dart';
import 'package:jjajwo/formation/view/formation_screen.dart';
import 'package:jjajwo/lobby/lobby_screen.dart';
import 'package:jjajwo/user/view/social_login_screen.dart';

/// 앱 전체 Route 목록
/// 새로운 화면 추가 시 이곳에 GoRoute 를 추가한다.
///
/// 이동 방법
///   context.goNamed(LobbyScreen.routeName);   // 스택 교체
///   context.pushNamed(SomeScreen.routeName, extra: data); // 스택 추가
List<GoRoute> buildAppRoutes() => [
  GoRoute(
    path: '/',
    name: LobbyScreen.routeName,
    builder: (_, _) => const LobbyScreen(),
    routes: [
      // 로컬 알림 테스트 (알림 탭 payload : '/notification-test?from=notification')
      GoRoute(
        path: 'notification-test',
        name: NotificationTestScreen.routeName,
        builder: (_, _) => const NotificationTestScreen(),
      ),
      // 권한 처리 테스트
      GoRoute(
        path: 'permission-test',
        name: PermissionTestScreen.routeName,
        builder: (_, _) => const PermissionTestScreen(),
      ),
      // Lobby 하위 화면 예시
      // GoRoute(
      //   path: 'setting',
      //   name: SettingScreen.routeName,
      //   builder: (_, _) => const SettingScreen(),
      // ),
    ],
  ),
  GoRoute(
    path: '/splash',
    name: SplashScreen.routeName,
    builder: (_, _) => const SplashScreen(),
  ),
  // 강제 업데이트 (AppUpdateCubit 이 AppUpdateRequired 일 때 RouterGuard 가 이동)
  GoRoute(
    path: '/update',
    name: ForceUpdateScreen.routeName,
    builder: (_, _) => const ForceUpdateScreen(),
  ),
  // 포메이션 자동 배치 (지금은 RouterGuard.fixedLocation 으로 Splash 후 바로 이동)
  GoRoute(
    path: '/formation',
    name: FormationScreen.routeName,
    builder: (_, _) => const FormationScreen(),
  ),
  GoRoute(
    path: '/login',
    name: SocialLoginScreen.routeName,
    builder: (_, _) => const SocialLoginScreen(),
  ),
];
