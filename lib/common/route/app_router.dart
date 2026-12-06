import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/route/app_routes.dart';
import 'package:jjajwo/common/route/router_guard.dart';

/// 앱 전역 GoRouter
/// locator.dart 에서 한 번 만들어 등록하고, main.dart 에서 `getIt<GoRouter>()` 로 MaterialApp.router 에 연결한다.
GoRouter createRouter(RouterGuard guard) {
  return GoRouter(
    routes: buildAppRoutes(), // 라우팅은 app_routes.dart 에서 따로 관리
    initialLocation: '/splash',
    refreshListenable: guard, // guard.notifyListeners() 시 redirect 재실행
    redirect: guard.redirectLogic,
    debugLogDiagnostics: false,
  );
}
