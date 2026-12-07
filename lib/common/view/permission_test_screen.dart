import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/common/permission/app_permission.dart';
import 'package:jjajwo/common/permission/permission_request.dart';
import 'package:jjajwo/common/permission/permission_service.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 권한 테스트 화면 (마이 탭 → 권한 테스트)
/// 각 권한의 현재 상태를 보여주고, 누르면 requestAppPermission 흐름을 실행한다.
/// 설정 화면에서 권한을 바꾸고 돌아오면 상태를 다시 읽는다.
class PermissionTestScreen extends StatefulWidget {
  static String get routeName => 'permissionTest';

  const PermissionTestScreen({super.key});

  @override
  State<PermissionTestScreen> createState() => _PermissionTestScreenState();
}

class _PermissionTestScreenState extends State<PermissionTestScreen>
    with WidgetsBindingObserver {
  final Map<AppPermission, PermissionStatus> _statuses = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatuses();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// 설정 앱에서 돌아오면 상태 새로 읽기
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadStatuses();
  }

  Future<void> _loadStatuses() async {
    final service = getIt<PermissionService>();
    for (final appPermission in AppPermission.values) {
      final status = await service.status(appPermission.permission);
      if (!mounted) return;
      setState(() => _statuses[appPermission] = status);
    }
  }

  Future<void> _request(AppPermission appPermission) async {
    final l10n = context.l10n;
    await requestAppPermission(
      context,
      appPermission,
      rationale: l10n.permissionTestRationale(appPermission.label(l10n)),
    );
    await _loadStatuses();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return DefaultLayout(
      title: l10n.permissionTestTitle,
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              l10n.permissionTestDescription,
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          for (final appPermission in AppPermission.values) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(appPermission.icon),
              title: Text(appPermission.label(l10n)),
              trailing: Text(
                _statusLabel(l10n, _statuses[appPermission]),
                style: TextStyle(
                  color: _statuses[appPermission]?.isGranted == true
                      ? colors.navSelected
                      : colors.textTertiary,
                ),
              ),
              onTap: () => _request(appPermission),
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, PermissionStatus? status) =>
      switch (status) {
        null => '',
        PermissionStatus.granted => l10n.permissionStatusGranted,
        PermissionStatus.denied => l10n.permissionStatusDenied,
        PermissionStatus.permanentlyDenied =>
          l10n.permissionStatusPermanentlyDenied,
        PermissionStatus.restricted => l10n.permissionStatusRestricted,
        PermissionStatus.limited => l10n.permissionStatusLimited,
        PermissionStatus.provisional => l10n.permissionStatusProvisional,
      };
}
