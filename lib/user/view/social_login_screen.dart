import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/const/colors.dart';
import 'package:jjajwo/common/layout/loader_overlay.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/common/view_component/theme_mode_button.dart';
import 'package:jjajwo/common/view_component/toast/custom_snack_bar.dart';
import 'package:jjajwo/user/bloc/auth_bloc.dart';
import 'package:jjajwo/user/model/user_model.dart';
import 'package:jjajwo/user/view_component/ui_social_login_screen/social_login_button.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 소셜 로그인 화면 (구글 / 애플 / 카카오 / 네이버)
/// 로그인 성공 시 AuthBloc 상태가 UserModel 로 변경되고,
/// RouterGuard 가 이를 감지하여 Lobby 화면으로 이동시킨다.
class SocialLoginScreen extends StatelessWidget {
  static String get routeName => 'login';

  const SocialLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state;
    final l10n = context.l10n;

    /// 로그인 요청 (아직 연동되지 않은 소셜 로그인은 "준비 중" 안내)
    void login(SocialLoginType type, String name) {
      if (AuthBloc.supportedLoginTypes.contains(type)) {
        context.read<AuthBloc>().add(AuthLoginRequested(type));
      } else {
        showCustomSnackBar(context, l10n.loginNotReady(name));
      }
    }

    final colors = context.colors;

    /// 로그인 실패 시 SnackBar 표시
    return BlocListener<AuthBloc, UserModelBase?>(
      listenWhen: (_, next) => next is UserModelError,
      listener: (context, _) =>
          showCustomSnackBar(context, l10n.loginFailed, SnackBarType.negative),
      child: Scaffold(
        body: LoaderOverlay(
          isLoading: user is UserModelLoading,
          child: SafeArea(
            child: Column(
              children: [
                /// 우측 상단 테마 변경 버튼
                const Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: EdgeInsets.only(top: 4, right: 8),
                    child: ThemeModeButton(),
                  ),
                ),

                /// 로고 영역
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.rocket_launch_rounded,
                        size: 72,
                        color: AppColor.Primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Flutter Start Pack',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.loginSubtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                /// 소셜 로그인 버튼 색상은 브랜드 가이드에 따라 테마와 무관하게 고정한다.
                /// (테두리만 테마에 맞춰 배경과 구분되도록 처리)

                /// 구글
                SocialLoginButton(
                  key: const Key('google_login_button'),
                  text: l10n.loginWithGoogle,
                  logoAssetPath: 'asset/svg/logo/logo_google.svg',
                  backgroundColor: AppColor.Google_White,
                  textColor: AppColor.Grey_100,
                  borderColor: colors.divider,
                  onPressed: () =>
                      login(SocialLoginType.google, l10n.loginProviderGoogle),
                ),

                /// 애플 : 다크 테마에서는 검은 배경과 구분되도록 테두리 추가
                SocialLoginButton(
                  key: const Key('apple_login_button'),
                  text: l10n.loginWithApple,
                  logoAssetPath: 'asset/svg/logo/logo_apple.svg',
                  backgroundColor: AppColor.Apple_Black,
                  textColor: Colors.white,
                  logoColor: Colors.white,
                  borderColor: context.isDarkMode ? AppColor.Grey_80 : null,
                  onPressed: () =>
                      login(SocialLoginType.apple, l10n.loginProviderApple),
                ),

                /// 카카오
                SocialLoginButton(
                  key: const Key('kakao_login_button'),
                  text: l10n.loginWithKakao,
                  logoAssetPath: 'asset/svg/logo/logo_kakao.svg',
                  backgroundColor: AppColor.Kakao_Yellow,
                  textColor: AppColor.Grey_100,
                  onPressed: () =>
                      login(SocialLoginType.kakao, l10n.loginProviderKakao),
                ),

                /// 네이버
                SocialLoginButton(
                  key: const Key('naver_login_button'),
                  text: l10n.loginWithNaver,
                  logoAssetPath: 'asset/svg/logo/logo_naver.svg',
                  backgroundColor: AppColor.Naver_Green,
                  textColor: Colors.white,
                  onPressed: () =>
                      login(SocialLoginType.naver, l10n.loginProviderNaver),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
