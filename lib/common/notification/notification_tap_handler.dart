import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/notification/local_notification_service.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';
import 'package:jjajwo/user/model/user_model.dart';

/// 알림 탭 → 화면 이동 처리
/// main.dart 에서 `getIt<NotificationTapHandler>().start()` 로 활성화한다.
///
/// - 알림 payload 가 '/' 로 시작하면 GoRouter 경로로 보고 이동한다.
/// - 로그인 전(Splash / Login)이면 이동을 보류했다가, 로그인 완료(UserModel) 시점에 이동한다.
///   (로그인 전에 이동해도 RouterGuard 가 다시 막기 때문)
/// - 앱 종료 상태에서 알림을 탭해 실행된 경우도 같은 방식으로 처리된다.
class NotificationTapHandler {
  final LocalNotificationService service;
  final AuthBloc authBloc;
  final GoRouter router;

  NotificationTapHandler({
    required this.service,
    required this.authBloc,
    required this.router,
  });

  String? _pendingPath;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  bool _disposed = false;

  void start() {
    if (_subscriptions.isNotEmpty) return;

    // 로그인 완료 시 보류 중인 이동 처리
    _subscriptions.add(
      authBloc.stream.listen((user) {
        final path = _pendingPath;
        if (user is UserModel && path != null) {
          _pendingPath = null;
          _navigate(path);
        }
      }),
    );

    // 종료 상태에서 알림 탭으로 실행된 경우
    _handlePayload(service.consumeLaunchPayload());

    // 실행 중 알림 탭
    _subscriptions.add(service.onTap.listen(_handlePayload));
  }

  void _handlePayload(String? payload) {
    if (payload == null || !payload.startsWith('/')) return;

    if (authBloc.state is UserModel) {
      _navigate(payload);
    } else {
      _pendingPath = payload;
    }
  }

  void _navigate(String path) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed) return;
      if (kDebugMode) debugPrint('🔔 알림 탭 → $path');
      router.go(path);
    });
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}
