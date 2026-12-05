import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/provider/app_update_provider.dart';
import 'package:jjajwo/common/provider/route/app_routes.dart';
import 'package:jjajwo/user/model/user_model.dart';
import 'package:jjajwo/user/provider/auth_state_provider.dart';

/// GoRouter 사용을 위해
/// 각 Route 정보와 Redirect 로직을 가지고 있는 RouterGuardProvider
final routerGuardProvider = Provider<RouterGuardProvider>((ref) {
  final guard = RouterGuardProvider(ref: ref);
  ref.onDispose(guard.dispose);
  return guard;
});

class RouterGuardProvider extends ChangeNotifier {
  final Ref ref;

  RouterGuardProvider({required this.ref}) {
    /// 유저 상태 변화 감지
    /// listen 시작 시 authStateProvider 인스턴스가 없다면 생성되며, 내부 로직(getMe)도 실행된다.
    ref.listen<UserModelBase?>(authStateProvider, (previous, next) {
      if (previous != next) {
        if (kDebugMode) {
          debugPrint('🔄 RouterGuard: authStateProvider 변경 (${previous.runtimeType} -> ${next.runtimeType})');
        }
        notifyListeners(); // GoRouter 의 refreshListenable 로 연결되어 redirectLogic 이 실행됨
      }
    });

    /// 업데이트 확인 결과 감지 (listen 시작 시 appUpdateProvider 가 생성되며 버전 확인이 시작된다)
    ref.listen<AppUpdateStatus>(appUpdateProvider, (previous, next) {
      if (previous.runtimeType != next.runtimeType) {
        if (kDebugMode) {
          debugPrint('🔄 RouterGuard: appUpdateProvider 변경 (${previous.runtimeType} -> ${next.runtimeType})');
        }
        notifyListeners();
      }
    });
  }

  /// 라우팅은 app_routes.dart 에서 따로 관리
  List<GoRoute> get routes => buildAppRoutes();

  /// 업데이트 확인 결과와 authStateProvider 상태에 따라 이동할 화면을 결정한다.
  ///   (업데이트) Required           → 강제 업데이트 화면 (다른 화면으로 못 감)
  ///   (업데이트) Checking / Optional → Splash 유지 (Optional 이면 Splash 에서 다이얼로그)
  ///   UserModelLoading → Splash 유지 (로그인 화면에서 로그인 중이면 그대로 유지)
  ///   null / Error     → Login
  ///   UserModel        → Lobby
  String? redirectLogic(BuildContext context, GoRouterState state) {
    final UserModelBase? user = ref.read(authStateProvider);
    final location = state.matchedLocation;

    final isLoginScreen = location == '/login';
    final isSplashScreen = location == '/splash';
    final isUpdateScreen = location == '/update';
    final update = ref.read(appUpdateProvider);

    String? result;

    if (update is AppUpdateRequired) {
      result = isUpdateScreen ? null : '/update';
    } else if (update is AppUpdateChecking || update is AppUpdateOptional) {
      result = isSplashScreen ? null : '/splash';
    } else if (user is UserModelLoading) {
      // 로딩 중에는 Splash / Login 화면에만 머무르게 한다.
      result = (isLoginScreen || isSplashScreen) ? null : '/splash';
    } else if (user == null || user is UserModelError) {
      // 로그아웃 상태 또는 에러 → 로그인 화면으로
      result = isLoginScreen ? null : '/login';
    } else if (user is UserModel) {
      // 로그인 완료 → Splash / Login / 업데이트 화면에 있다면 Lobby 로
      result = (isLoginScreen || isSplashScreen || isUpdateScreen) ? '/' : null;
    }

    if (kDebugMode) {
      debugPrint('🚀 redirect : $location (${update.runtimeType}, ${user.runtimeType}) → ${result ?? '유지'}');
    }
    return result;
  }
}
