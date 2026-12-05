import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/provider/app_update_provider.dart';
import 'package:jjajwo/common/app_update/view/optional_update_dialog.dart';
import 'package:jjajwo/common/const/colors.dart';

/// Splash 화면
/// 화면 자체는 UI 만 담당하고, 화면 전환은 RouterGuardProvider 가 담당한다.
///   authStateProvider 초기화(getMe) 시 splashDuration(3초) 대기
///   → 로그인 정보 없음(null) → redirect '/login'
///
/// 업데이트 확인(appUpdateProvider)이 끝날 때까지 Splash 에 머무르고,
/// 권장 업데이트(AppUpdateOptional)면 여기서 다이얼로그를 띄운다.
class SplashScreen extends ConsumerStatefulWidget {
  static String get routeName => 'splash';

  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // 화면이 뜨기 전에 확인이 끝났을 수도 있어서 fireImmediately 로 현재 상태부터 확인한다.
    ref.listenManual<AppUpdateStatus>(appUpdateProvider, (previous, next) {
      if (next is! AppUpdateOptional || previous is AppUpdateOptional) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showOptionalUpdateDialog(context, next);
      });
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColor.Primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.rocket_launch_rounded, size: 80, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Flutter Start Pack',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 32),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            ),
          ],
        ),
      ),
    );
  }
}
