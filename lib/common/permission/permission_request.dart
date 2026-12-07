import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/permission/app_permission.dart';
import 'package:jjajwo/common/permission/permission_service.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 권한이 필요한 기능을 쓰기 직전에 호출한다. 허용되면 true.
///
/// ```dart
/// final granted = await requestAppPermission(
///   context,
///   AppPermission.camera,
///   rationale: '프로필 사진을 찍으려면 카메라 권한이 필요해요.', // (선택) OS 팝업 전에 이유 설명
/// );
/// if (!granted) return;
/// ```
///
/// 흐름
///   허용됨 (granted / limited / provisional) → 바로 true
///   아직 안 물어봄 (denied)                  → [rationale] 이 있으면 설명 다이얼로그 → OS 권한 팝업
///   설정에서 꺼짐 (permanentlyDenied)         → "설정으로 이동" 다이얼로그 → 앱 설정 화면 (false)
///   기기에서 제한 (restricted, iOS 자녀 보호 등) → false (앱에서 바꿀 수 없음)
///
/// OS 팝업 요청 결과가 permanentlyDenied 여도 "설정으로 이동" 다이얼로그를 띄운다.
///   - Android 는 "다시 묻지 않음" 상태여도 status 가 denied 로 나오는 경우가 있고,
///     이때 request() 는 팝업 없이 바로 permanentlyDenied 를 돌려준다. (안내가 없으면 사용자가 아무 반응도 못 봄)
///   - iOS 는 첫 팝업에서 거부해도 permanentlyDenied 라서, 거부 직후 설정 안내가 한 번 나온다.
Future<bool> requestAppPermission(
  BuildContext context,
  AppPermission appPermission, {
  String? rationale,
}) async {
  final service = getIt<PermissionService>();
  final status = await service.status(appPermission.permission);

  switch (status) {
    case PermissionStatus.granted ||
        PermissionStatus.limited ||
        PermissionStatus.provisional:
      return true;

    case PermissionStatus.restricted:
      return false;

    case PermissionStatus.permanentlyDenied:
      if (!context.mounted) return false;
      final openSettings = await _showSettingsDialog(context, appPermission);
      if (openSettings) await service.openSettings();
      return false;

    case PermissionStatus.denied:
      if (rationale != null) {
        if (!context.mounted) return false;
        final agreed = await _showRationaleDialog(
          context,
          appPermission,
          rationale,
        );
        if (!agreed) return false;
      }
      final result = await service.request(appPermission.permission);
      if (result.isPermanentlyDenied && context.mounted) {
        final openSettings = await _showSettingsDialog(context, appPermission);
        if (openSettings) await service.openSettings();
      }
      return result.isGranted || result.isLimited || result.isProvisional;
  }
}

/// OS 팝업 전에 권한이 왜 필요한지 설명 (계속 / 취소)
Future<bool> _showRationaleDialog(
  BuildContext context,
  AppPermission appPermission,
  String rationale,
) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(appPermission.icon),
      title: Text(l10n.permissionRationaleTitle(appPermission.label(l10n))),
      content: Text(rationale),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.permissionContinue),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// 권한이 꺼져 있어 앱에서 다시 물어볼 수 없을 때 설정 화면으로 안내 (설정으로 이동 / 취소)
Future<bool> _showSettingsDialog(
  BuildContext context,
  AppPermission appPermission,
) async {
  final l10n = context.l10n;
  final label = appPermission.label(l10n);
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(appPermission.icon),
      title: Text(l10n.permissionSettingsTitle(label)),
      content: Text(l10n.permissionSettingsMessage(label)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.permissionOpenSettings),
        ),
      ],
    ),
  );
  return result ?? false;
}
