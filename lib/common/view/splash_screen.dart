import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/view/optional_update_dialog.dart';
import 'package:jjajwo/common/const/colors.dart';

/// Splash 화면
/// 화면 자체는 UI 만 담당하고, 화면 전환은 RouterGuard 가 담당한다.
///   AuthBloc 의 AuthStarted 처리 시 splashDuration(3초) 대기
///   → 로그인 정보 없음(null) → redirect '/login'
///
/// 업데이트 확인(AppUpdateCubit)이 끝날 때까지 Splash 에 머무르고,
/// 권장 업데이트(AppUpdateOptional)면 여기서 다이얼로그를 띄운다.
class SplashScreen extends StatefulWidget {
  static String get routeName => 'splash';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // 화면이 뜨기 전에 확인이 끝났을 수도 있어서 현재 상태부터 확인한다.
    final status = context.read<AppUpdateCubit>().state;
    if (status is AppUpdateOptional) _showDialog(status);
  }

  void _showDialog(AppUpdateOptional status) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showOptionalUpdateDialog(context, status);
    });
  }

  @override
  Widget build(BuildContext context) {
    // 이후 권장 업데이트로 바뀌면 다이얼로그
    return BlocListener<AppUpdateCubit, AppUpdateStatus>(
      listenWhen: (previous, next) =>
          next is AppUpdateOptional && previous is! AppUpdateOptional,
      listener: (_, status) => _showDialog(status as AppUpdateOptional),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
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
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
