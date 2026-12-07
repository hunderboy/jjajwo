# Flutter Start Pack

새 Flutter 프로젝트를 시작할 때 매번 만드는 기본 구조(상태관리[bloc / cubit], 의존성 주입[get_it], 라우팅, 네트워크, 로그인 흐름, 테마, 알림)를 미리 갖춰둔 스타트 팩입니다.

## 포함된 기능

| 영역 | 사용 기술 | 내용 |
|------|-----------|------|
| 상태관리 | flutter_bloc 9.x | 단순 상태는 Cubit, 인증 / 페이지네이션은 Bloc (로그인 상태 `AuthBloc`) |
| 의존성 주입 | get_it 9.x | 서비스 / Repository / 앱 전역 Bloc·Cubit 을 `setupLocator()` 에서 등록 |
| 라우팅 | go_router | 로그인 상태에 따라 Splash / Login / Lobby 자동 전환 (RouterGuard) |
| 네트워크 | dio + retrofit + json_serializable | 토큰 자동 주입, 401 시 토큰 재발급 후 재전송 (동시 요청 대응) |
| 저장소 | flutter_secure_storage | 토큰 / 테마 설정 저장 |
| 로그인 | (Fake) | 구글 / 애플 / 카카오 / 네이버 버튼과 흐름 (실제 SDK 연동은 TODO) |
| 테마 | Material 3 + ThemeExtension | 라이트 / 다크 / 시스템 전환, `context.colors.xxx` |
| 알림 | flutter_local_notifications | 즉시 / 예약 알림, 알림 탭 시 payload 경로로 이동 |
| 환경 분리 | Flavor (dev / staging / prod) | 환경별 앱 이름, 번들 ID, 서버 주소 분리 (한 기기에 동시 설치 가능) |
| 에러 처리 | AppException + connectivity_plus | 에러 종류별 공통 문구, 네트워크 끊김 배너 |
| 다국어 | flutter_localizations + intl (ARB) | 한국어 / 영어, `context.l10n.xxx` |
| 페이지네이션 | PaginationBloc + PaginationListView | 커서 기반 무한스크롤, 새로고침, 다음 페이지 실패 시 다시 시도 |
| 아이콘 / 스플래시 | flutter_launcher_icons + flutter_native_splash | 앱 아이콘, Flutter 엔진이 뜨기 전 네이티브 스플래시 |
| 업데이트 체크 | package_info_plus + url_launcher | 앱 시작 시 최소 / 최신 버전과 비교해 강제 / 권장 업데이트 안내 |
| 권한 처리 | permission_handler | 권한 요청 → 설명 다이얼로그 → OS 팝업 → 설정 이동 안내를 한 함수로 |

## 시작하기

Flutter 3.44 이상과 Dart 3.12 이상이 필요합니다. Android 빌드 설정은 Flutter 3.50.1 기준이며 Gradle 9.5.0, AGP 9.3.1의 Built-in Kotlin, JDK 17 이상을 사용합니다.

```bash
flutter pub get
```

```bash
flutter run
```

`--flavor` 없이 실행하면 `dev` 로 실행됩니다. (`pubspec.yaml` 의 `default-flavor`)

### 환경 분리 (Flavor)

| Flavor | 앱 이름 | Android applicationId | iOS Bundle ID | 서버 |
|--------|---------|----------------------|---------------|------|
| dev | Start Pack Dev | `com.steadysprint.jjajwo.dev` | `com.steadysprint.jjajwo.dev` | `https://dev-api.example.com` |
| staging | Start Pack Stg | `com.steadysprint.jjajwo.staging` | `com.steadysprint.jjajwo.staging` | `https://staging-api.example.com` |
| prod | Flutter Start Pack | `com.steadysprint.jjajwo` | `com.steadysprint.jjajwo` | `https://api.example.com` |

```bash
flutter run --flavor staging
```

```bash
flutter build appbundle --flavor prod
```

```bash
flutter build ipa --flavor prod
```

- 서버 주소는 `lib/common/const/env.dart` 에서 Flavor 별로 관리합니다. 코드에서는 `Env.flavor`, `Env.serverUrl`, `Env.isProd` 로 사용합니다.
- 로컬 서버처럼 잠깐 다른 주소를 쓰려면 `--dart-define=SERVER_URL=http://10.0.2.2:3000` 으로 덮어씁니다.
- dev / staging 은 화면 우측 상단에 `DEV` / `STAGING` 리본이 표시됩니다. (prod 는 숨김)
- 네이티브 설정
  - Android : `android/app/build.gradle.kts` 의 `productFlavors` (앱 이름은 `resValue("string", "app_name", ...)`)
  - iOS : Xcode scheme `dev` / `staging` / `prod`, Build Configuration `Debug-dev` 등 9개, `ios/Flutter/{Configuration}.xcconfig`
    - 앱 이름 / 번들 ID : Runner 타겟 Build Settings 의 `APP_DISPLAY_NAME`, `PRODUCT_BUNDLE_IDENTIFIER`
    - Podfile 의 `project 'Runner', {...}` 에 Configuration 이 모두 등록되어 있어야 합니다.
- Xcode 에서 직접 실행할 때도 `Runner` 대신 `dev` / `staging` / `prod` scheme 을 선택합니다.

### 다국어 (i18n)

- 문자열은 `lib/l10n/app_ko.arb`(기준) 와 `lib/l10n/app_en.arb` 에 추가하고, 화면에서는 `context.l10n.키이름` 으로 사용합니다.
- ARB 를 수정하면 `flutter run` / `flutter pub get` 시 `lib/l10n/gen/` 이 자동 생성됩니다. 바로 생성하려면 아래 명령을 실행합니다.

```bash
flutter gen-l10n
```

- 기기 언어가 한국어 / 영어가 아니면 영어로 표시됩니다.
- 새 언어 추가 : `app_ja.arb` 처럼 파일을 추가하고, iOS `Info.plist` 의 `CFBundleLocalizations` 에도 언어 코드를 추가합니다.

### 앱 아이콘 / 네이티브 스플래시

원본 이미지는 `asset/app/` 에 있고, 설정은 `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` 에 있습니다.
이미지나 색을 바꾼 뒤 아래 명령으로 Android / iOS 파일을 다시 생성합니다.

```bash
dart run flutter_launcher_icons
```

```bash
dart run flutter_native_splash:create
```

| 파일 | 크기 | 용도 |
|------|------|------|
| `app_icon.png` | 1024x1024, 투명 없음 | iOS 아이콘 / Android 기본 아이콘 |
| `app_icon_foreground.png` | 1024x1024, 투명 배경 | Android Adaptive Icon 전경 (가운데 66% 안에 로고) |
| `splash_logo.png` | 320x320, 투명 배경 | 네이티브 스플래시 로고 (80dp) |
| `splash_logo_android12.png` | 1152x1152, 투명 배경 | Android 12+ 스플래시 (가운데 768px 원 안에 로고) |

- 네이티브 스플래시는 Flutter `SplashScreen` 과 같은 배경색(`#146EFF`)과 같은 크기의 로고를 써서 자연스럽게 이어집니다.
- `flutter_launcher_icons` 0.14.4 는 iOS 아이콘을 생성할 때 `project.pbxproj` 의 `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` 를 `AppIcon` 으로 잘못 바꿉니다. 실행 후 `YES` 로 되돌려 주세요.

### 강제 / 권장 업데이트

앱을 켤 때 Splash 에서 서버의 버전 정보와 설치된 앱 버전(`pubspec.yaml` 의 `version`)을 비교합니다.

```
GET /app/version?platform=ios   →   { "minVersion": "1.2.0", "latestVersion": "1.4.0", "storeUrl": "..." }

현재 < minVersion     → 강제 업데이트 화면 (/update, 다른 화면으로 못 감)
현재 < latestVersion  → Splash 에서 권장 업데이트 다이얼로그 ("나중에" 를 누른 버전은 다시 안 물어봄)
그 외 / 확인 실패     → 평소대로 진행 (서버 오류나 5초 시간 초과로 사용자를 막지 않음)
```

- 코드는 `lib/common/app_update/` 에 있습니다. 화면 전환은 RouterGuard 가 `AppUpdateCubit` 상태를 보고 정합니다.
- 서버 경로와 응답 형식은 `app_version_repository.dart` 에서 맞춥니다. Firebase Remote Config 를 쓰려면 `IAppVersionRepository` 를 구현해서 `lib/common/di/locator.dart` 의 등록만 바꿉니다. (파일 안에 예시 있음)
- 서버가 `storeUrl` 을 주지 않으면 Android 는 패키지 이름으로 플레이스토어 주소를, iOS 는 `lib/common/const/data.dart` 의 `appStoreId` 로 앱스토어 주소를 만듭니다.
- 지금은 서버(`example.com`)가 없어서 확인이 실패하고 그대로 진행됩니다. 실제 서버를 연결하기 전까지는 이 상태가 정상입니다.

### 권한 처리

권한이 필요한 기능을 쓰기 직전에 `requestAppPermission` 을 호출합니다.

```dart
final granted = await requestAppPermission(
  context,
  ref,
  AppPermission.camera,
  rationale: '프로필 사진을 찍으려면 카메라 권한이 필요해요.', // (선택) OS 팝업 전 설명
);
if (!granted) return;
```

```
허용됨 (granted / limited / provisional) → true
아직 안 물어봄 (denied)                  → (rationale 이 있으면) 설명 다이얼로그 → OS 권한 팝업
설정에서 꺼짐 (permanentlyDenied)         → "설정으로 이동" 다이얼로그 → 앱 설정 화면, false
기기에서 제한 (restricted)               → false
```

- OS 팝업 요청 결과가 permanentlyDenied 여도 설정 다이얼로그를 띄웁니다. (Android 는 "다시 묻지 않음" 상태여도 팝업 없이 거부만 돌아오는 경우가 있음)
- 코드는 `lib/common/permission/` 에 있고, 테스트 화면은 마이 탭 → 권한 테스트입니다.
- `permission_handler` 는 12.x 로 고정했습니다. 13.x(permission_handler_android 14.x)는 compileSdk 37이 필요하며 현재 프로젝트는 Flutter 기본 compileSdk 36을 사용합니다.
- 지금은 카메라 / 사진 / 마이크 / 위치 / 알림 5개가 설정되어 있습니다. **쓰지 않는 권한은 세 곳에서 모두 지우세요.** 앱스토어 / 플레이스토어 심사에서 쓰지 않는 권한을 문제 삼을 수 있습니다.
  - `lib/common/permission/app_permission.dart` 의 `AppPermission`
  - Android : `android/app/src/main/AndroidManifest.xml` 의 `<uses-permission>`
  - iOS : `ios/Runner/Info.plist` 의 `NS...UsageDescription` 문구, `ios/Podfile` 의 `PERMISSION_XXX=1`
- 새 권한을 추가할 때도 위 세 곳을 함께 추가합니다. iOS 는 Podfile 을 고친 뒤 `pod install` 을 다시 실행해야 하고, 사용 이유 문구가 없으면 권한을 요청할 때 앱이 종료됩니다.
- iOS 사용 이유 문구(`Info.plist`)는 예시 문구라서 앱에 맞게 바꿔야 합니다.

### 코드 생성

모델(`@JsonSerializable`)이나 Repository(`@RestApi`)를 수정한 뒤에는 코드를 다시 생성합니다.

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 테스트

```bash
flutter test
```

| 테스트 | 확인 내용 |
|--------|-----------|
| `test/common/dio/custom_interceptor_test.dart` | 토큰 주입, 동시 401 시 재발급 1회, Refresh 만료 시 로그아웃 |
| `test/common/route/router_guard_test.dart` | 유저 상태에 따른 Splash / Login / Lobby 화면 전환, 강제 업데이트 화면 / 권장 업데이트 다이얼로그 |
| `test/common/error/app_exception_test.dart` | DioException → AppException 변환, 화면 문구 선택 |
| `test/common/pagination/pagination_test.dart` | 커서로 다음 페이지 이어 붙이기, 중복 요청 방지, 실패 / 새로고침, 무한스크롤 위젯 |
| `test/common/app_update/` | 버전 비교, 강제 / 권장 / 없음 판단, "나중에" 저장, 확인 실패 시 진행 |
| `test/common/permission/permission_request_test.dart` | 권한 상태별 흐름 (설명 다이얼로그, OS 요청, 설정 이동, 취소) |

## 폴더 구조

기능(도메인) 단위로 폴더를 나누고, 각 폴더의 README 에 자세한 설명이 있습니다.

```
lib/
├── main.dart     # 앱 진입점 (세로 고정, 알림 초기화, setupLocator, MultiBlocProvider)
├── common/       # 공통 : 상수, DI, dio, 라우팅, 테마, 알림, 공통 UI → lib/common/README.md
├── user/         # 소셜 로그인, 로그인 상태(AuthBloc)                   → lib/user/README.md
├── lobby/        # 로그인 후 메인 화면 (탭 : 홈 / 검색 / 마이)       → lib/lobby/README.md
├── formation/    # 축구 11:11 포메이션 자동 배치                     → lib/formation/README.md
└── l10n/         # 다국어 ARB 파일 + 생성 코드(gen/)
```

각 도메인 폴더 안은 아래 규칙을 따릅니다.

```
model/            # 데이터 모델
bloc/ cubit/      # Bloc / Cubit (단순 상태는 Cubit, 이벤트가 여러 개면 Bloc)
repository/       # Retrofit Repository (필요할 때 추가, common/dio/sample 참고)
view/             # 화면
view_component/   # 해당 도메인 전용 UI 컴포넌트
```

## 화면 전환 흐름

화면에서 직접 `context.go()` 하지 않고 `AuthBloc` 에 이벤트만 보내면 `RouterGuard` 가 화면을 결정합니다.

```
앱 실행 → UserModelLoading → /splash
           ├─ null / UserModelError → /login
           └─ UserModel             → /  (Lobby)
로그아웃 → null → /login
```

## 새 프로젝트로 가져갈 때 할 일

- [x] `pubspec.yaml`의 `name`과 Dart import 경로를 `jjajwo`로 변경
- [ ] `pubspec.yaml`의 `description` 변경
- [ ] Android `applicationId` / iOS Bundle Identifier, Flavor 별 앱 이름 변경 (위 "환경 분리" 참고)
- [ ] `lib/common/const/env.dart` 의 Flavor 별 서버 주소 변경
- [ ] `lib/common/error/app_exception.dart` 의 서버 에러 메세지 파싱(`_parseServerMessage`)을 서버 스펙에 맞게 수정
- [ ] `lib/common/dio/dio.dart` 의 토큰 재발급 경로(`refreshPath`)와 응답 파싱을 서버 스펙에 맞게 수정
- [ ] `lib/user/bloc/auth_bloc.dart` 의 자동 로그인(`AuthStarted` 처리), 소셜 로그인 TODO 채우기 (`supportedLoginTypes` 에 추가)
- [ ] `lib/common/pagination/` 의 응답 형식(`CursorPagination`)과 파라미터 이름(`PaginationParams`)을 서버 스펙에 맞게 수정
- [ ] `lib/common/app_update/repository/app_version_repository.dart` 의 버전 API 경로와 응답 형식, `data.dart` 의 `appStoreId` 변경
- [ ] 쓰지 않는 권한 삭제 (`AppPermission`, `AndroidManifest.xml`, `Info.plist`, `Podfile`), iOS 권한 사용 이유 문구 수정
- [ ] `asset/app/` 의 아이콘 / 스플래시 이미지를 교체하고 생성 명령 실행
- [ ] 사용하지 않는 샘플 정리 (`common/dio/sample/`, 알림 / 권한 테스트 화면)
