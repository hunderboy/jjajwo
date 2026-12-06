# User 도메인 설명

소셜 로그인(구글 / 애플 / 카카오 / 네이버)과 로그인 상태를 담당합니다.

## 상태 관리 구조

`AuthBloc` (`Bloc<AuthEvent, UserModelBase?>`) 이 로그인 상태를 전역으로 관리합니다.
`di/locator.dart` 에 등록되고 `main.dart` 에서 `BlocProvider.value` 로 위젯 트리에 연결됩니다.

    null              → 로그아웃 상태
    UserModelLoading  → 앱 진입 중(Splash) 또는 로그인 처리 중
    UserModelError    → 로그인 실패
    UserModel         → 로그인 완료

| 이벤트 | 동작 |
|--------|------|
| `AuthStarted` | 앱 진입 시 내정보 요청 (Splash 대기 후 자동 로그인 TODO, 없으면 null) |
| `AuthLoginRequested(SocialLoginType)` | 소셜 로그인 |
| `AuthLogoutRequested` | 로그아웃 (마이 탭 / Refresh 토큰 만료 시 Dio 인터셉터) |

```dart
context.read<AuthBloc>().add(const AuthLoginRequested(SocialLoginType.google));
final user = context.watch<AuthBloc>().state;
```

## 현재 구현 상태

| 소셜 | 상태 |
|------|------|
| 구글 | Fake 로그인 (1초 후 더미 유저로 로그인 → Lobby 이동) |
| 애플 / 카카오 / 네이버 | 버튼만 존재 ("준비 중" 안내) |

실제 연동 시 `bloc/auth_bloc.dart` 의 `supportedLoginTypes` 에 종류를 추가하고 `_onLoginRequested` 의 TODO 를 채웁니다.
(`supportedLoginTypes` 에 없는 버튼은 로그인 화면에서 "준비 중" 안내만 띄웁니다.)

```
소셜 SDK 호출 → 플랫폼 토큰 획득
  → 서버에 토큰 전송 → accessToken / refreshToken 수신
  → SecureStorage 에 저장
  → emit(UserModel) (→ Lobby 자동 이동)
```

## 폴더 구조

```
user/
├── model/              # UserModel (sealed UserModelBase)
├── bloc/               # AuthBloc (+ AuthEvent)
├── view/               # SocialLoginScreen
└── view_component/     # SocialLoginButton
```
