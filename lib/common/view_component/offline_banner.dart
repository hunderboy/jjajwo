import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/network/connectivity_cubit.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 네트워크가 끊기면 화면 최상단에 "인터넷 연결이 끊겼어요" 배너를 띄운다.
/// main.dart 의 MaterialApp.builder 에서 앱 전체를 감싸므로 모든 화면에 적용된다.
class OfflineBanner extends StatelessWidget {
  final Widget child;

  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: isOnline
              ? const SizedBox(width: double.infinity)
              : Material(
                  color: context.colors.danger,
                  child: Padding(
                    // 배너가 상태바 영역을 차지하므로, 아래 화면에서는 top padding 을 제거한다.
                    padding: EdgeInsets.fromLTRB(16, topPadding + 6, 16, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.l10n.networkOffline,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !isOnline,
            child: child,
          ),
        ),
      ],
    );
  }
}
