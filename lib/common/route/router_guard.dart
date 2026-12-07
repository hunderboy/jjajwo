import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';
import 'package:jjajwo/user/model/user_model.dart';

/// GoRouter 의 refreshListenable / redirect 를 담당하는 RouterGuard
/// AuthBloc 과 AppUpdateCubit 상태가 바뀌면 notifyListeners() 로 redirectLogic 을 다시 실행시킨다.
class RouterGuard extends ChangeNotifier {
  final AuthBloc authBloc;
  final AppUpdateCubit appUpdateCubit;

  /// 임시 고정 화면 : 지정하면 Splash 이후 로그인 상태와 상관없이 이 경로로만 보낸다.
  /// (로그인 흐름을 쓰지 않고 특정 화면을 먼저 개발할 때 locator.dart 에서 지정, null 이면 기본 흐름)
  final String? fixedLocation;

  late final StreamSubscription<UserModelBase?> _authSubscription;
  late final StreamSubscription<AppUpdateStatus> _updateSubscription;

  RouterGuard({
    required this.authBloc,
    required this.appUpdateCubit,
    this.fixedLocation,
  }) {
    /// 유저 상태 변화 감지 (Bloc 은 같은 상태를 다시 내보내지 않으므로 변경 시에만 호출된다)
    var previousUser = authBloc.state;
    _authSubscription = authBloc.stream.listen((next) {
      if (kDebugMode) {
        debugPrint(
          '🔄 RouterGuard: AuthBloc 변경 (${previousUser.runtimeType} -> ${next.runtimeType})',
        );
      }
      previousUser = next;
      notifyListeners(); // GoRouter 의 refreshListenable 로 연결되어 redirectLogic 이 실행됨
    });

    /// 업데이트 확인 결과 감지 (종류가 바뀔 때만)
    var previousUpdate = appUpdateCubit.state;
    _updateSubscription = appUpdateCubit.stream.listen((next) {
      if (previousUpdate.runtimeType == next.runtimeType) return;
      if (kDebugMode) {
        debugPrint(
          '🔄 RouterGuard: AppUpdateCubit 변경 (${previousUpdate.runtimeType} -> ${next.runtimeType})',
        );
      }
      previousUpdate = next;
      notifyListeners();
    });
  }

  /// 업데이트 확인 결과와 AuthBloc 상태에 따라 이동할 화면을 결정한다.
  ///   (업데이트) Required           → 강제 업데이트 화면 (다른 화면으로 못 감)
  ///   (업데이트) Checking / Optional → Splash 유지 (Optional 이면 Splash 에서 다이얼로그)
  ///   UserModelLoading → Splash 유지 (로그인 화면에서 로그인 중이면 그대로 유지)
  ///   fixedLocation 지정 → 그 화면 (로그인 상태 무시)
  ///   null / Error     → Login
  ///   UserModel        → Lobby
  String? redirectLogic(BuildContext context, GoRouterState state) {
    final UserModelBase? user = authBloc.state;
    final location = state.matchedLocation;

    final isLoginScreen = location == '/login';
    final isSplashScreen = location == '/splash';
    final isUpdateScreen = location == '/update';
    final update = appUpdateCubit.state;

    String? result;

    if (update is AppUpdateRequired) {
      result = isUpdateScreen ? null : '/update';
    } else if (update is AppUpdateChecking || update is AppUpdateOptional) {
      result = isSplashScreen ? null : '/splash';
    } else if (user is UserModelLoading) {
      // 로딩 중에는 Splash / Login 화면에만 머무르게 한다.
      result = (isLoginScreen || isSplashScreen) ? null : '/splash';
    } else if (fixedLocation != null) {
      result = location == fixedLocation ? null : fixedLocation;
    } else if (user == null || user is UserModelError) {
      // 로그아웃 상태 또는 에러 → 로그인 화면으로
      result = isLoginScreen ? null : '/login';
    } else if (user is UserModel) {
      // 로그인 완료 → Splash / Login / 업데이트 화면에 있다면 Lobby 로
      result = (isLoginScreen || isSplashScreen || isUpdateScreen) ? '/' : null;
    }

    if (kDebugMode) {
      debugPrint(
        '🚀 redirect : $location (${update.runtimeType}, ${user.runtimeType}) → ${result ?? '유지'}',
      );
    }
    return result;
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _updateSubscription.cancel();
    super.dispose();
  }
}
