import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/const/colors.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 강제 업데이트 화면
/// AppUpdateCubit 이 AppUpdateRequired 이면 RouterGuard 가 이 화면으로 보내고, 다른 화면으로는 갈 수 없다.
/// 스토어에서 업데이트하면 앱이 새로 실행되므로 이 화면을 벗어나는 처리는 따로 없다.
class ForceUpdateScreen extends StatelessWidget {
  static String get routeName => 'update';

  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AppUpdateCubit>().state;
    final l10n = context.l10n;
    final colors = context.colors;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Icon(
                  Icons.system_update_rounded,
                  size: 80,
                  color: AppColor.Primary,
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.updateRequiredTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.updateRequiredMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: colors.textSecondary,
                  ),
                ),
                if (status is AppUpdateRequired) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.updateVersionInfo(
                      status.currentVersion,
                      status.info.minVersion,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: colors.textTertiary),
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => context.read<AppUpdateCubit>().openStore(),
                    child: Text(l10n.updateNow),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
