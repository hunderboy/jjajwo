import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/common/notification/local_notification_service.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/common/view_component/toast/custom_snack_bar.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 로컬 알림 테스트 화면 (마이 탭 → 알림 테스트)
/// 알림을 탭하면 payload('/notification-test?from=notification') 로 이 화면에 다시 진입한다.
class NotificationTestScreen extends StatelessWidget {
  static String get routeName => 'notificationTest';

  /// 알림 payload 로 사용할 경로
  static const String tapPayload = '/notification-test?from=notification';

  const NotificationTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = getIt<LocalNotificationService>();
    final fromNotification =
        GoRouterState.of(context).uri.queryParameters['from'] == 'notification';
    final colors = context.colors;
    final l10n = context.l10n;

    Future<bool> ensurePermission() async {
      final granted = await service.requestPermission();
      if (!granted && context.mounted) {
        showCustomSnackBar(
          context,
          l10n.notificationPermissionDenied,
          SnackBarType.negative,
        );
      }
      return granted;
    }

    return DefaultLayout(
      title: l10n.notificationTestTitle,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (fromNotification)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.notificationOpenedFromTap)),
                ],
              ),
            ),
          FilledButton.icon(
            icon: const Icon(Icons.notifications_rounded),
            label: Text(l10n.notificationSendNow),
            onPressed: () async {
              if (!await ensurePermission()) return;
              await service.show(
                title: l10n.notificationTestPushTitle,
                body: l10n.notificationTestPushBody,
                payload: tapPayload,
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule_rounded),
            label: Text(l10n.notificationScheduleIn10s),
            onPressed: () async {
              if (!await ensurePermission()) return;
              await service.schedule(
                title: l10n.notificationScheduledTitle,
                body: l10n.notificationScheduledBody,
                after: const Duration(seconds: 10),
                payload: tapPayload,
              );
              if (context.mounted) {
                showCustomSnackBar(
                  context,
                  l10n.notificationScheduledSnack,
                  SnackBarType.positive,
                );
              }
            },
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () async {
              await service.cancelAll();
              if (context.mounted)
                showCustomSnackBar(context, l10n.notificationCancelledAll);
            },
            child: Text(
              l10n.notificationCancelAll,
              style: TextStyle(color: colors.danger),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.notificationAndroidDelayNote,
            style: TextStyle(fontSize: 13, color: colors.textTertiary),
          ),
        ],
      ),
    );
  }
}
