import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/provider/route/router_guard_provider.dart';

/// 앱 전역 GoRouter
/// main.dart 에서 ref.watch(routerProvider) 로 받아 MaterialApp.router 에 연결한다.
final routerProvider = Provider<GoRouter>((ref) {
  final guard = ref.watch(routerGuardProvider);

  final router = GoRouter(
    routes: guard.routes,
    initialLocation: '/splash',
    refreshListenable: guard, // guard.notifyListeners() 시 redirect 재실행
    redirect: guard.redirectLogic,
    debugLogDiagnostics: false,
  );
  ref.onDispose(router.dispose);
  return router;
});
