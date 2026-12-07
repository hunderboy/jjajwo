import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/common/theme/theme_mode_cubit.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 테마 변경 버튼 (시스템 / 라이트 / 다크)
/// AppBar actions 나 화면 우측 상단 등 어디서든 재사용한다.
/// 아이콘은 현재 선택된 테마 모드를 보여준다.
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = [
      (
        mode: ThemeMode.system,
        label: l10n.themeSystemSetting,
        icon: Icons.brightness_auto_rounded,
      ),
      (
        mode: ThemeMode.light,
        label: l10n.themeLight,
        icon: Icons.light_mode_rounded,
      ),
      (
        mode: ThemeMode.dark,
        label: l10n.themeDark,
        icon: Icons.dark_mode_rounded,
      ),
    ];

    final themeMode = context.watch<ThemeModeCubit>().state;
    final current = options.firstWhere((o) => o.mode == themeMode);

    return PopupMenuButton<ThemeMode>(
      key: const Key('theme_mode_button'),
      tooltip: l10n.themeChange,
      initialValue: themeMode,
      icon: Icon(current.icon, color: context.colors.textPrimary),
      onSelected: (mode) => context.read<ThemeModeCubit>().setThemeMode(mode),
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(
            value: option.mode,
            child: Row(
              children: [
                Icon(option.icon, size: 20),
                const SizedBox(width: 12),
                Text(option.label),
              ],
            ),
          ),
      ],
    );
  }
}
