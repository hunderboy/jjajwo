import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:jjajwo/common/const/data.dart';
import 'package:jjajwo/user/model/user_model.dart';

/// 인증 이벤트 ------------------------------------------------------------------------
sealed class AuthEvent {
  const AuthEvent();
}

/// 앱 진입 시 내정보 요청 (locator.dart 에서 AuthBloc 생성 직후 전달)
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// 소셜 로그인 요청 ([AuthBloc.supportedLoginTypes] 에 있는 종류만 처리)
class AuthLoginRequested extends AuthEvent {
  final SocialLoginType type;

  const AuthLoginRequested(this.type);
}

/// 로그아웃 (화면의 로그아웃 버튼 / Refresh 토큰 만료 시 CustomInterceptor)
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// 유저 상태를 관리하는 AuthBloc (UserModelBase? 상태 관리)
///   null             : 로그아웃 상태
///   UserModelLoading : 계정정보 가져오는 중 (Splash / 로그인 진행 중)
///   UserModelError   : 계정정보 가져오는데 에러 발생
///   UserModel        : 로그인 완료
///
/// RouterGuard 가 이 상태를 감시하여 화면을 자동으로 전환한다.
/// (화면에서 직접 context.go 하지 않고, 이벤트만 보내면 된다.)
///   `context.read<AuthBloc>().add(const AuthLoginRequested(SocialLoginType.google));`
class AuthBloc extends Bloc<AuthEvent, UserModelBase?> {
  final FlutterSecureStorage storage;

  /// 연동이 끝난 소셜 로그인 종류
  /// 여기에 없는 버튼은 로그인 화면에서 "준비 중" 안내만 띄운다.
  /// TODO: 소셜 로그인 SDK 를 연동하면 종류를 추가하고 [_onLoginRequested] 에 로그인 처리를 넣는다.
  static const supportedLoginTypes = {SocialLoginType.google};

  AuthBloc({required this.storage}) : super(UserModelLoading()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  /// 내정보 요청 (앱 진입 시) ---------------------------------------------------------
  Future<void> _onStarted(
    AuthStarted event,
    Emitter<UserModelBase?> emit,
  ) async {
    await Future.delayed(splashDuration); // Splash 화면 3초 보여주기

    // TODO: 자동 로그인이 필요하면 아래 주석을 해제하고 서버에 내정보 요청
    // final accessToken = await storage.read(key: ACCESS_TOKEN_KEY);
    // if (accessToken != null) {
    //   emit(await userMeRepository.getMe());
    //   return;
    // }

    emit(null); // 로그인 정보 없음 → 로그인 화면으로 이동
  }

  /// 소셜 로그인 ---------------------------------------------------------------------
  /// Bloc 이 닫힌 뒤에 도착한 결과는 emit 이 무시되므로 따로 확인하지 않는다.
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<UserModelBase?> emit,
  ) async {
    if (!supportedLoginTypes.contains(event.type)) return;

    try {
      emit(UserModelLoading());

      switch (event.type) {
        /// 구글 : 현재는 Fake 로그인 (1초 대기 후 더미 유저로 로그인 처리 → Lobby 화면으로 이동)
        case SocialLoginType.google:
          // TODO: 실제 연동 시 google_sign_in 패키지로 idToken 획득
          //   final googleUser = await GoogleSignIn.instance.authenticate();
          //   final idToken = googleUser.authentication.idToken;
          // TODO: 서버에 idToken 전송 → accessToken / refreshToken 수신 후 저장
          //   await storage.write(key: ACCESS_TOKEN_KEY, value: resp.accessToken);
          //   await storage.write(key: REFRESH_TOKEN_KEY, value: resp.refreshToken);
          await Future.delayed(const Duration(seconds: 1));
          emit(
            UserModel(
              id: 1,
              name: '홍길동',
              email: 'test@gmail.com',
              loginType: SocialLoginType.google,
            ),
          );

        // TODO: 애플   - sign_in_with_apple 패키지로 identityToken 획득 후 서버 로그인
        // TODO: 카카오 - kakao_flutter_sdk_user 패키지로 accessToken 획득 후 서버 로그인
        // TODO: 네이버 - flutter_naver_login 패키지로 accessToken 획득 후 서버 로그인
        case SocialLoginType.apple ||
            SocialLoginType.kakao ||
            SocialLoginType.naver:
          return;
      }
    } catch (error, stack) {
      if (kDebugMode) debugPrint('${event.type.name} 로그인 실패 : $error\n$stack');
      emit(UserModelError(message: '${event.type.name} 로그인 실패: $error'));
    }
  }

  /// 로그아웃 -----------------------------------------------------------------------
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<UserModelBase?> emit,
  ) async {
    emit(null); // → 로그인 화면으로 이동

    await Future.wait([
      storage.delete(key: ACCESS_TOKEN_KEY),
      storage.delete(key: REFRESH_TOKEN_KEY),
    ]);
  }
}
