import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/provider/app_update_provider.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 권장 업데이트 다이얼로그 (SplashScreen 에서 띄운다)
/// 어느 버튼을 눌러도 appUpdateProvider 가 None 이 되어 RouterGuard 가 다음 화면으로 보낸다.
///   나중에   : 이 버전은 다시 묻지 않음
///   업데이트 : 스토어를 열고 앱은 평소대로 진행
Future<void> showOptionalUpdateDialog(BuildContext context, AppUpdateOptional status) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Consumer(
      builder: (dialogContext, ref, _) {
        final l10n = dialogContext.l10n;
        final notifier = ref.read(appUpdateProvider.notifier);

        return PopScope(
          canPop: false, // 뒤로가기로 닫으면 Splash 에 멈추므로 버튼으로만 닫는다
          child: AlertDialog(
            title: Text(l10n.updateOptionalTitle),
            content: Text(l10n.updateOptionalMessage(status.info.latestVersion)),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  notifier.skipOptionalUpdate();
                },
                child: Text(l10n.updateLater),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  notifier.openStore();
                },
                child: Text(l10n.updateNow),
              ),
            ],
          ),
        );
      },
    ),
  );
}
