import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/common/theme/theme_mode_cubit.dart';
import 'package:jjajwo/common/view/notification_test_screen.dart';
import 'package:jjajwo/common/view/permission_test_screen.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';
import 'package:jjajwo/user/model/user_model.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 마이 탭 : 로그인 유저 정보 + 로그아웃
class MyPageTab extends StatelessWidget {
  const MyPageTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state;
    final themeMode = context.watch<ThemeModeCubit>().state;
    final colors = context.colors;
    final l10n = context.l10n;

    return DefaultLayout(
      title: l10n.tabMy,
      body: ListView(
        children: [
          if (user is UserModel)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: colors.surfaceSubtle,
                child: Icon(Icons.person_rounded, color: colors.textTertiary),
              ),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${user.email} · ${user.loginType.name}'),
            ),
          const Divider(height: 1),

          /// 테마 설정 : 시스템 / 라이트 / 다크
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(
              children: [
                Text(l10n.themeTitle, style: TextStyle(fontSize: 16)),
                const Spacer(),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selected) => context
                      .read<ThemeModeCubit>()
                      .setThemeMode(selected.first),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.notifications_outlined),
            title: Text(l10n.notificationTestTitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.pushNamed(NotificationTestScreen.routeName),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(l10n.permissionTestTitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.pushNamed(PermissionTestScreen.routeName),
          ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(Icons.logout_rounded, color: colors.danger),
            title: Text(l10n.myLogout, style: TextStyle(color: colors.danger)),
            // 로그아웃 이벤트로 상태가 null 이 되면 RouterGuard 가 로그인 화면으로 이동시킨다.
            onTap: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
    );
  }
}
