# CLAUDE.md
이 문서는 Claude Code(claude.ai/code)가 Flutter Start Pack 저장소에서 작업할 때 따를 지침입니다(공통 기준: `AI-Rules.md`).

## 응답 언어
**한국어로 답변해주세요.** 이 프로젝트에서 작업할 때는 모든 응답을 한국어로 제공해주시기 바랍니다.

## 작업 완료 응답
기능 개발을 마친 뒤 시뮬레이터나 에뮬레이터에서 화면을 확인해 볼지 먼저 묻거나 제안하지 마세요. 사용자가 화면 확인을 요청하면 요청에 따라 진행하세요.

## 코드 작업 원칙
- **코딩 전에 먼저 생각하기**: 요구사항이 불분명하면 멋대로 정하지 말고 먼저 질문합니다.
- **단순함**: 문제를 푸는 가장 짧은 코드로 작성하고, 요청하지 않은 기능은 넣지 않습니다.
- **필요한 부분만 수정**: 지금 요청과 상관없는 코드는 건드리지 않습니다.
- **검증 가능한 목표**: 성공 기준을 먼저 정하고, 통과할 때까지 반복합니다.

## 프로젝트 개요
Flutter Start Pack은 새 Flutter 앱을 시작할 때 매번 만드는 기본 구조를 미리 갖춰둔 스타트 팩입니다(패키지 이름 `jjajwo`, 버전은 `pubspec.yaml`의 `version` 참고). 특정 서비스 앱이 아니라 템플릿이므로, 새 기능은 다른 프로젝트에서도 그대로 쓸 수 있게 범용으로 만듭니다.

- 로그인 흐름: 구글 / 애플 / 카카오 / 네이버 버튼과 상태 전환(현재 구글만 Fake 로그인, 실제 SDK 연동은 TODO)
- 로그인 상태에 따른 Splash → Login → Lobby 자동 화면 전환(RouterGuard)
- Dio + Retrofit 네트워크, 토큰 자동 주입, 401 시 토큰 재발급 후 재전송(동시 요청 대응)
- 공통 에러 처리(`AppException`)와 네트워크 끊김 배너(connectivity_plus)
- 커서 기반 페이지네이션(`PaginationBloc` + `PaginationListView` 무한스크롤)
- 라이트 / 다크 / 시스템 테마, 다국어(한국어 / 영어, ARB)
- 로컬 알림(즉시 / 예약, 알림 탭 시 payload 경로로 이동)
- Flavor(dev / staging / prod) 환경 분리, 앱 아이콘과 네이티브 스플래시
- 강제 / 권장 업데이트 체크(앱 시작 시 최소 / 최신 버전 비교)
- 권한 처리(permission_handler + 설명 / 설정 이동 공통 다이얼로그)
- 축구 11:11 포메이션 자동 배치(4쿼터 공평 출전, 선호 포지션, 드래그 교체). 지금은 임시로 Splash 후 바로 포메이션 화면으로 이동(`RouterGuard.fixedLocation`)

## 개발 명령어

### Flutter
```bash
# 앱 실행 (--flavor 없이 실행하면 pubspec.yaml 의 default-flavor 인 dev)
flutter run

# 다른 Flavor 로 실행
flutter run --flavor staging

# 서버 주소만 잠깐 바꿔서 실행 (Flavor 설정보다 우선)
flutter run --dart-define=SERVER_URL=http://10.0.2.2:3000

# 모델, Retrofit 리포지토리 코드 생성 (*.g.dart)
dart run build_runner build --delete-conflicting-outputs

# 다국어 코드 생성 (lib/l10n/gen, flutter run / pub get 시에도 자동 생성)
flutter gen-l10n

# 테스트 실행
flutter test

# 코드 정적 분석
flutter analyze

# 코드 서식 정리
dart format .
```

### 배포 빌드
```bash
flutter build appbundle --flavor prod   # 플레이스토어용 AAB
flutter build ipa --flavor prod         # 앱스토어용 IPA
```

- Makefile, fastlane 같은 배포 자동화는 아직 없습니다.

### 앱 아이콘 / 네이티브 스플래시
원본 이미지는 `asset/app/`, 설정은 `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml`에 있습니다.

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

- `flutter_launcher_icons` 0.14.4는 `ios/Runner.xcodeproj/project.pbxproj`의 `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`를 `AppIcon`으로 잘못 바꿉니다. 실행 후 `YES`로 되돌리세요.

### iOS
```bash
cd ios && pod install
open ios/Runner.xcworkspace
```

- 터미널 인코딩 때문에 `pod install`이 Unicode 에러로 실패하면 `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 pod install`로 실행합니다.
- Xcode에서 실행할 때는 `Runner` 대신 `dev` / `staging` / `prod` scheme을 선택합니다.

## 아키텍처

### 코드 구조
```
lib/
├── main.dart     # 세로 고정, 로컬 알림 초기화, setupLocator(get_it), MultiBlocProvider, MaterialApp.router(테마, 다국어, OfflineBanner, Flavor 리본)
├── common/       # 공통 상수, DI(get_it), Dio, 에러, 페이지네이션, 라우터, 테마, 알림, 공통 UI
├── user/         # 소셜 로그인, 로그인 상태(AuthBloc)
├── lobby/        # 로그인 후 메인 화면(하단 탭: 홈 / 검색 / 마이)
├── formation/    # 축구 포메이션 자동 배치(선수, 포메이션, 4쿼터 배치 LineupPlanner, FormationCubit)
└── l10n/         # 다국어 ARB 파일, context.l10n 확장, 생성 코드(gen/)
```

기능 폴더마다 `README.md`(common, lobby, user, formation)가 있으니 해당 영역을 수정하기 전에 먼저 읽어 보세요. 각 기능 폴더는 `model/`, `bloc/` 또는 `cubit/`, `repository/`(필요할 때), `view/`, `view_component/`로 나뉩니다. 화면은 `view/`의 스크린이 `view_component/ui_<screen_name>/` 아래 위젯으로 쪼개지는 구조입니다(예: `lobby/view_component/ui_lobby_screen/`).

### 상태 관리
- **flutter_bloc**(9.x)으로 상태를 관리합니다. 단순한 상태는 `Cubit`, 이벤트가 여러 개이고 처리 순서 제어가 필요한 상태(인증, 페이지네이션)는 `Bloc`을 씁니다. 새 상태는 `Cubit`을 우선 사용하세요.
- **get_it**(9.x)으로 의존성을 주입합니다. `lib/common/di/locator.dart`의 `setupLocator()`에서 서비스(`FlutterSecureStorage`, `Dio`, `PermissionService`, `LocalNotificationService`), 리포지토리, 앱 전역 Bloc/Cubit(`AuthBloc`, `AppUpdateCubit`, `ThemeModeCubit`, `ConnectivityCubit`), `RouterGuard`, `GoRouter`를 lazy singleton으로 등록하고 `getIt<T>()`로 꺼냅니다.
- 앱 전역 Bloc/Cubit은 `main.dart`의 `App`에서 `BlocProvider.value`로 위젯 트리에 연결합니다. 화면에서는 `context.watch<T>().state` / `context.read<T>()` / `BlocListener`를 쓰고, 화면 하나에서만 쓰는 Bloc은 `BlocProvider(create: ...)`로 만듭니다(예: 홈 탭의 `PaginationBloc`).
- Cubit은 `await` 뒤에 `emit`하기 전에 `isClosed`를 확인합니다(닫힌 뒤 `emit`하면 예외). Bloc 핸들러의 `emit`은 닫힌 뒤 무시됩니다.
- 인증 상태는 `lib/user/bloc/auth_bloc.dart`의 `AuthBloc`(`Bloc<AuthEvent, UserModelBase?>`)에서 관리합니다. 이벤트는 `AuthStarted`(앱 진입, locator에서 전달), `AuthLoginRequested(SocialLoginType)`, `AuthLogoutRequested`입니다. 연동된 소셜 로그인 종류는 `AuthBloc.supportedLoginTypes`에 둡니다.
  - `null`: 로그아웃, `UserModelLoading`: Splash 또는 로그인 처리 중, `UserModelError`: 실패, `UserModel`: 로그인 완료
  - `UserModelBase`는 sealed class입니다. 새 상태 모델도 sealed class + switch 패턴을 사용합니다.

### 라우팅
- `lib/common/route/app_router.dart`: `createRouter()`(GoRouter, 시작 경로 `/splash`). locator에 `GoRouter`로 등록합니다.
- `lib/common/route/app_routes.dart`: 전체 경로 정의(`/` Lobby 하위에 `notification-test` 등). 새 화면은 여기에 `GoRoute`를 추가하고, 화면 클래스에 `static String get routeName => '...'`을 둡니다.
- `lib/common/route/router_guard.dart`: `RouterGuard`(ChangeNotifier)가 `AuthBloc` / `AppUpdateCubit` 상태 변화를 듣고 `redirectLogic`(`/splash` ↔ `/login` ↔ `/`)을 다시 실행시킵니다.
- 업데이트 확인 결과(`AppUpdateCubit`)가 로그인 상태보다 먼저 적용됩니다. 확인 중이거나 권장 업데이트면 `/splash`에 머무르고, 강제 업데이트면 `/update`로 보냅니다.
- 로그인 / 로그아웃 시 화면에서 직접 `context.go()` 하지 말고 `AuthBloc`에 이벤트만 보내세요. RouterGuard가 화면을 결정합니다.

### 데이터 계층
- **API**: Retrofit(`@RestApi`) + Dio. 리포지토리는 `getIt<Dio>()`를 주입받아 만들고 `locator.dart`에 등록합니다. 새 리포지토리는 `lib/common/dio/sample/sample_repository.dart`를 참고합니다.
- **서버 주소**: `lib/common/const/env.dart`의 `Env.serverUrl`(Flavor별 주소, `--dart-define=SERVER_URL`이 있으면 우선). `lib/common/const/data.dart`의 `serverIP`가 이 값을 씁니다. 샘플 API는 `sampleServerIP`(jsonplaceholder)입니다.
- **Dio 인터셉터**(`lib/common/dio/dio.dart`의 `createDio()`)
  - `CustomInterceptor`(`QueuedInterceptor`): `@Headers({'accessToken': 'true'})`가 붙은 요청에 저장된 토큰으로 `authorization: Bearer ...`를 넣습니다. 저장된 토큰이 없으면 `UnauthorizedException`으로 reject합니다.
  - 401이면 리프레시 토큰으로 재발급(`refreshPath`) 후 재전송합니다. 동시에 여러 요청이 401을 받아도 재발급은 한 번만 합니다.
  - 재발급 API가 401/403이면 로그아웃, 그 밖의 오류는 로그아웃 없이 에러만 전달합니다.
  - 재발급과 재전송은 각각 별도의 Dio(`_refreshDio`, `_retryDio`)로 보냅니다. 같은 Dio로 보내면 큐가 서로를 기다리며 멈출 수 있으니 유지하세요.
- **저장소**: `getIt<FlutterSecureStorage>()`. 토큰(`ACCESS_TOKEN_KEY`, `REFRESH_TOKEN_KEY`)과 테마 설정(`THEME_MODE_KEY`)을 저장합니다. 키 상수는 `data.dart`에 있습니다.

### 에러 처리
- `lib/common/error/app_exception.dart`의 `AppException.from(error)`로 어떤 에러든 앱 전용 예외(`NetworkException`, `RequestTimeoutException`, `BadRequestException`, `UnauthorizedException`, `ServerException`, `CancelledException` 등)로 바꿉니다.
- 화면에서는 `showErrorSnackBar(context, e)`(`lib/common/view_component/toast/custom_snack_bar.dart`)로 종류별 공통 문구를 띄우고, 문구만 필요하면 `AppException.from(error).message(context.l10n)`을 씁니다.
- 네트워크 연결 상태는 `ConnectivityCubit`(`lib/common/network/`, 확인 실패 시 연결됨으로 봄)이며, 끊기면 `OfflineBanner`가 모든 화면 상단에 표시됩니다.
- Crashlytics 등 외부 에러 수집은 아직 연동하지 않았습니다(`main.dart`의 TODO).

### 페이지네이션
- `lib/common/pagination/`: 마지막 아이템의 id를 커서(`after`)로 다음 페이지를 요청합니다. 서버 응답 형식은 `{ meta: { hasMore, count }, data: [...] }`(`CursorPagination<T>`)입니다.
- 새 목록 순서: 모델에 `implements IModelWithId` → 리포지토리가 `IBasePaginationRepository<T>` 구현 + `locator.dart`에 등록 → 화면에서 `BlocProvider(create: (_) => PaginationBloc<T>(repository: getIt()), child: PaginationListView<T>(itemBuilder: ...))`. 이벤트는 `PaginationFetched` / `PaginationFetchedMore` / `PaginationRefreshed(completer:)`이며, 생성 시 첫 페이지를 바로 요청합니다.
- 예시는 `lib/common/dio/sample/sample_post_pagination.dart`와 Lobby 홈 탭(`lib/lobby/view/home_tab.dart`)입니다.

### 테마 / 다국어
- 테마: `lib/common/theme/`의 `AppTheme.light` / `AppTheme.dark`(Material 3), 색은 ThemeExtension인 `context.colors.xxx`로 씁니다. 하드코딩한 색 대신 의미 기반 컬러를 추가하세요. 전환과 저장은 `ThemeModeCubit`이 합니다.
- 다국어: 문자열은 `lib/l10n/app_ko.arb`(기준)와 `app_en.arb`에 함께 추가하고 화면에서는 `context.l10n.키이름`으로 씁니다. 화면에 보이는 문구를 하드코딩하지 마세요. 지원하지 않는 기기 언어는 영어로 표시됩니다.

### 환경 분리 (Flavor)
- `lib/common/const/env.dart`의 `Flavor`(dev / staging / prod)와 `Env.flavor`, `Env.serverUrl`, `Env.isProd`를 씁니다. dev / staging에서는 우측 상단에 리본이 표시됩니다.
- Android: `android/app/build.gradle.kts`의 `productFlavors`(앱 이름은 `resValue("string", "app_name", ...)`)
- iOS: scheme `dev` / `staging` / `prod`, Build Configuration 9개(`Debug-dev` 등), `ios/Flutter/{Configuration}.xcconfig`. 앱 이름과 번들 ID는 Runner 타깃의 `APP_DISPLAY_NAME`, `PRODUCT_BUNDLE_IDENTIFIER`입니다. Configuration을 추가하면 `ios/Podfile`의 `project 'Runner', {...}`에도 등록해야 합니다.

### 강제 / 권장 업데이트
- `lib/common/app_update/`: `AppUpdateCubit`이 앱 시작 시(locator에서 생성 직후 `check()`) `IAppVersionRepository`로 `minVersion` / `latestVersion`을 받아 설치된 버전(`PackageInfo`, 테스트에서는 `loadPackageInfo`로 교체)과 비교합니다. 상태는 sealed class `AppUpdateStatus`(Checking / None / Optional / Required)입니다.
- 버전 비교는 문자열이 아니라 `AppVersion.parse()`로 합니다.
- 버전 정보를 못 가져오면(서버 오류, 5초 시간 초과, 형식 오류) 사용자를 막지 않고 `AppUpdateNone`으로 진행합니다. 이 동작은 유지하세요.
- 권장 업데이트 다이얼로그는 `SplashScreen`에서 띄우고, "나중에"를 누른 버전은 SecureStorage(`SKIPPED_UPDATE_VERSION_KEY`)에 저장해 다시 묻지 않습니다.
- Remote Config로 바꿀 때는 `IAppVersionRepository` 구현체를 만들어 `locator.dart`의 등록만 교체합니다.

### 권한 처리
- 권한이 필요한 기능 직전에 `lib/common/permission/permission_request.dart`의 `requestAppPermission(context, AppPermission.xxx, rationale: ...)`을 호출합니다. 화면에서 `permission_handler`를 직접 부르지 마세요.
- 흐름: 허용됨 → true / 아직 안 물어봄 → (설명 다이얼로그) → OS 팝업 / 설정에서 꺼짐 → 설정 이동 다이얼로그, false / 기기 제한 → false. OS 팝업 요청 결과가 permanentlyDenied여도 설정 이동 다이얼로그를 띄웁니다(Android "다시 묻지 않음" 대응).
- 권한을 추가하거나 지울 때는 `AppPermission`, `AndroidManifest.xml`의 `<uses-permission>`, `Info.plist`의 `NS...UsageDescription`, `ios/Podfile`의 `PERMISSION_XXX=1`을 함께 맞춥니다. 하나라도 빠지면 iOS에서 항상 거부되거나 앱이 종료됩니다.
- `permission_handler`는 12.x로 고정했습니다. 13.x는 compileSdk 37이 필요하며 현재 프로젝트는 Flutter 기본 compileSdk 36을 사용합니다. 요청 없이 올리지 마세요.
- `requestAppPermission(context, AppPermission.xxx, rationale: ...)`은 `getIt<PermissionService>()`를 씁니다. 테스트에서는 getIt에 가짜 `PermissionService`를 등록합니다. 확인용 화면은 마이 탭 → 권한 테스트(`PermissionTestScreen`)입니다.

### 로컬 알림
- `lib/common/notification/local_notification_service.dart`(`LocalNotificationService.instance`, `getIt<LocalNotificationService>()`). `main.dart`에서 `init()`만 하고 권한 팝업은 띄우지 않습니다. 알림을 보내기 전에 `requestPermission()`을 호출합니다.
- `payload`에 GoRouter 경로(`'/...'`)를 넣으면 `NotificationTapHandler`(`main.dart`에서 `start()`)가 알림 탭 시 해당 화면으로 이동합니다(로그인 전이면 로그인 후 이동).

## 개발 시 참고 사항

### 코드 생성
다음 항목을 수정하면 build_runner를 실행해 생성 코드(`*.g.dart`)를 갱신하세요.

- `@JsonSerializable` 모델·응답 클래스(`user_model.dart`, `api_response.dart`, `cursor_pagination_model.dart`, `app_version_info.dart`, 샘플 모델 등)
- `@RestApi` 리포지토리(`sample_repository.dart`, `app_version_repository.dart` 등)

ARB 파일을 수정하면 `flutter gen-l10n`으로 `lib/l10n/gen/`을 갱신합니다. 생성 파일은 직접 고치지 마세요.

### 템플릿으로 남겨둔 TODO
아래는 새 프로젝트로 가져갈 때 채우는 부분입니다. 요청 없이 임의의 값으로 채우지 마세요(자세한 목록은 `README.md`의 "새 프로젝트로 가져갈 때 할 일").

- `env.dart`의 Flavor별 서버 주소(현재 `example.com`)
- `dio.dart`의 토큰 재발급 경로(`refreshPath`)와 응답 파싱
- `app_exception.dart`의 서버 에러 메세지 파싱(`_parseServerMessage`)
- `auth_bloc.dart`의 자동 로그인(`AuthStarted` 처리)과 소셜 로그인 SDK 연동(`supportedLoginTypes`에 추가)
- `main.dart`의 소셜 로그인 SDK / Firebase 초기화
- `app_version_repository.dart`의 버전 API 경로와 응답 형식, `data.dart`의 `appStoreId`
- 쓰지 않는 권한 삭제와 `Info.plist`의 권한 사용 이유 문구(현재 예시 문구)

### 테스트
- `test/common/dio/custom_interceptor_test.dart`: 토큰 주입, 동시 401 시 재발급 1회, Refresh 만료 시 로그아웃
- `test/common/route/router_guard_test.dart`: 유저 상태에 따른 Splash / Login / Lobby 화면 전환, 강제 업데이트 화면 / 권장 업데이트 다이얼로그
- `test/common/error/app_exception_test.dart`: DioException → AppException 변환, 화면 문구 선택
- `test/common/pagination/pagination_test.dart`: 커서로 다음 페이지 이어 붙이기, 중복 요청 방지, 실패 / 새로고침, 무한스크롤 위젯
- `test/common/app_update/`(`AppUpdateCubit`): 버전 비교, 강제 / 권장 / 없음 판단, "나중에" 저장, 확인 실패 시 진행
- `test/common/permission/permission_request_test.dart`: 권한 상태별 흐름(설명 다이얼로그, OS 요청, 설정 이동, 취소)
- `test/formation/lineup_planner_test.dart`: 4쿼터 자동 배치(11~22명 공평 출전, 0.5쿼터 교체 표시, 골키퍼 / 선호 포지션), 포메이션 변경 재배치, 드래그 교체, `FormationCubit`
- Bloc/Cubit은 생성자에 가짜 리포지토리를 넣어 직접 만들어 테스트합니다. 앱 전체 위젯 테스트는 `getIt.reset()` → `setupLocator()` 후 바꿀 대상만 `unregister` → 가짜 객체를 `register`합니다. 목 라이브러리(bloc_test 포함)는 쓰지 않습니다.
- 위젯 테스트(FakeAsync)에서 쓰는 Bloc은 테스트 본문 안에서 만들고, Bloc 이벤트 처리는 `pumpEventQueue()`나 `tester.pump()`로 진행시킵니다. 처리 중인 핸들러가 있으면 `close()`가 끝날 때까지 기다리므로 순서에 주의합니다.
- `context.colors`, `context.l10n`을 쓰는 위젯을 테스트할 때는 `MaterialApp`에 `theme: AppTheme.light`와 `localizationsDelegates`를 넣어야 합니다.
- 변경 후에는 `flutter analyze`(이슈 0개 유지)와 `flutter test`를 실행해 확인합니다.

#### 기능 개발 시 TDD

- 새 기능과 버그 수정은 실패 테스트 작성 → 의도한 이유로 실패하는지 확인 → 기능 구현 → 필요 시 리팩토링 순서로 진행합니다.
- 구현 전에 기대 동작을 해당 기능의 테스트에 추가하거나 기존 테스트에 반영합니다. 기존 동작에 영향을 줄 수 있는 경로는 회귀 테스트로 확인합니다.
- 구현 후 대상 테스트를 통과시키고, 작업을 마치기 전에 전체 테스트와 정적 분석을 실행합니다.
- 동작 변경이 없는 문서 수정, 이름 변경, 포맷 정리는 기존 검증 절차를 따릅니다.

### 커밋 메시지
형식은 제목, 본문, 꼬리말을 빈 줄로 나눕니다. 본문과 꼬리말은 필요할 때만 씁니다.

```txt
type: "한국어 제목"

- 무엇을 왜 바꿨는지
- 변경이 여러 개면 목록으로

Resolves: #123
```

- **type**(소문자, 콜론 뒤에만 공백)
  - `feat`: 새로운 기능 추가
  - `fix`: 버그 수정
  - `docs`: 문서 수정
  - `style`: 코드 포맷팅 등 동작 변경이 없는 수정
  - `refactor`: 코드 리팩토링
  - `test`: 테스트 코드 추가·수정
  - `chore`: 빌드, 버전, 패키지 매니저, 설정 수정
- **제목**: 한국어로, 큰따옴표로 감쌉니다. 50자 이내의 짧은 개조식으로 쓰고 마침표는 붙이지 않습니다.
- **본문**: 한 줄 72자 이내로 씁니다. 어떻게 바꿨는지보다 무엇을, 왜 바꿨는지 자세히 적습니다.
- **꼬리말**(선택): 이슈 번호를 적습니다. 여러 개는 쉼표로 구분합니다.
  - `Fixes`: 이슈 수정 중(아직 해결 안 됨)
  - `Resolves`: 이슈 해결
  - `Ref`: 참고할 이슈
  - `Related to`: 관련 이슈(아직 해결 안 됨)
- 예시: `refactor: "Dio 를 QueuedInterceptor 사용하는 방식으로 변경"`

### 문서 함께 맞추기
- 기능이나 구조를 바꾸면 루트 `README.md`와 해당 기능 폴더의 `README.md`도 함께 고칩니다.
- 공통 지침의 기준은 `AI-Rules.md`이고, `AGENTS.md`(Codex), `GEMINI.md`(Gemini CLI)에도 같은 내용이 있습니다. 구조가 바뀌면 `AI-Rules.md`를 먼저 고친 뒤 이 문서와 나머지 파일에 같은 내용을 반영해 주세요.
