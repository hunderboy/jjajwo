# Common 도메인 설명

Common은 앱 전체에서 공통으로 사용하는 상수, 네트워크, 라우팅, 레이아웃, UI 컴포넌트를 담당합니다.
특정 도메인에 속하지 않는 재사용 가능한 코드들이 이 폴더에 위치합니다.

---

## 의존성 주입 (get_it)

`di/locator.dart` 의 `setupLocator()` 가 아래 항목을 lazy singleton 으로 등록합니다. (`main()` 에서 1회 호출)
꺼낼 때는 `getIt<T>()` 를 쓰고, 앱 전역 Bloc / Cubit 은 `main.dart` 의 `App` 에서 `BlocProvider.value` 로 위젯 트리에 연결되어 화면에서 `context.read<T>()` / `context.watch<T>()` 로도 씁니다.

| 등록 타입 | 역할 |
|----------|------|
| `GoRouter` | 라우팅 설정 (`route/app_router.dart` 의 `createRouter`) |
| `RouterGuard` | redirect 로직 (AuthBloc · AppUpdateCubit 상태 변경 시 GoRouter 갱신) |
| `Dio` | 공용 Dio (PrettyDioLogger + 토큰 자동 주입 인터셉터, `dio.dart` 의 `createDio`) |
| `FlutterSecureStorage` | 토큰 / 설정 저장 |
| `SampleRepository` | Retrofit Repository 예시 |
| `IBasePaginationRepository<SamplePostModel>` | 홈 탭 페이지네이션 예시 Repository |
| `IAppVersionRepository` | 버전 정보 API (Remote Config 로 바꿀 때 이 등록만 교체) |
| `LocalNotificationService` | 로컬 알림 (즉시 / 예약 / 취소 / 권한 요청) |
| `NotificationTapHandler` | 알림 탭 시 payload 경로로 화면 이동 (로그인 전이면 로그인 후 이동, `main()` 에서 `start()`) |
| `PermissionService` | permission_handler 래퍼 (테스트에서 가짜로 교체) |
| `ConnectivityCubit` | 네트워크 연결 상태 (끊기면 모든 화면 상단에 OfflineBanner 표시) |
| `ThemeModeCubit` | 시스템 / 라이트 / 다크 전환 + 저장 |
| `AppUpdateCubit` | 앱 시작 시 강제 / 권장 업데이트 확인 (RouterGuard 가 결과로 화면 결정) |
| `AuthBloc` | 로그인 상태 (`lib/user/README.md`) |

## 라우팅 흐름

화면에서 직접 `context.go()` 하지 않고 `AuthBloc` 에 이벤트만 보내면
`RouterGuard.redirectLogic` 이 화면을 결정합니다.

```
업데이트 Required           → /update (강제 업데이트, 다른 화면으로 못 감)
업데이트 Checking / Optional → /splash 유지 (Optional 이면 Splash 에서 다이얼로그)
UserModelLoading  → /splash 유지 (로그인 진행 중이면 /login 유지)
null / Error      → /login
UserModel         → /  (Lobby)
```

## 네트워크 (dio)

- `@Headers({'accessToken': 'true'})` 를 붙이면 `CustomInterceptor` 가 저장된 토큰으로 `authorization: Bearer ...` 를 주입합니다.
- 401 응답 시 refreshToken 으로 재발급 후 원래 요청을 재전송합니다.
  - `QueuedInterceptor` 라서 여러 요청이 동시에 401 을 받아도 재발급은 한 번만 하고, 나머지는 새 토큰으로 재전송합니다.
  - 재발급 API 가 401 / 403 이면 로그아웃, 그 밖의 오류(네트워크, 500 등)는 로그아웃 없이 에러만 전달합니다.
- 새 Repository 는 `dio/sample/sample_repository.dart` 를 복사해서 시작합니다.
- 모델 / Repository 수정 후 코드 생성 : `dart run build_runner build`

## 에러 처리

- `AppException.from(error)` 로 어떤 에러든 앱 전용 예외로 바꿉니다.

| 예외 | 언제 |
|------|------|
| `NetworkException` | 연결 실패, SocketException |
| `RequestTimeoutException` | 연결 / 응답 시간 초과 |
| `BadRequestException` | 400, 409, 422 등 (서버 메세지를 우선 표시) |
| `UnauthorizedException` | 401 (토큰 재발급까지 실패), 저장된 토큰 없음 |
| `ForbiddenException` / `NotFoundException` | 403 / 404 |
| `ServerException` | 500 이상 (서버 메세지는 숨기고 공통 문구 표시) |
| `CancelledException` | 요청 취소 (스낵바 표시 안 함) |
| `UnknownException` | 그 밖의 에러 |

```dart
try {
  await getIt<SampleRepository>().createPost(body);
} catch (e) {
  if (context.mounted) showErrorSnackBar(context, e); // 종류별 공통 문구로 스낵바
}

// 문구만 필요할 때 (예 : 에러 상태 화면)
Text(AppException.from(error).message(context.l10n));
```

- 네트워크 끊김 : `connectivity_plus` 로 감지해 `OfflineBanner` 가 상단에 표시됩니다. (Wi-Fi 는 연결됐지만 인터넷이 안 되는 경우는 API 실패 시 `NetworkException` 으로 처리)

## 페이지네이션 (커서 기반 무한스크롤)

마지막 아이템의 id 를 커서(`after`)로 다음 페이지를 요청합니다.

```
서버 응답 형식 : { "meta": { "hasMore": true, "count": 20 }, "data": [ ... ] }
요청 파라미터  : ?after=마지막id&count=20   (첫 페이지는 after 없음)
```

새 목록을 만드는 순서

1. 모델에 `implements IModelWithId` (id 를 커서로 사용)
2. Repository 가 `IBasePaginationRepository<T>` 구현 (서버 형식이 같으면 Retrofit 에서 바로 `CursorPagination<T>` 반환)
3. `di/locator.dart` 에 `IBasePaginationRepository<T>` 로 등록
4. 화면에서 `BlocProvider` 로 `PaginationBloc<T>` 를 만들고 그 아래에 `PaginationListView<T>(itemBuilder: ...)`

```dart
BlocProvider(
  create: (_) => PaginationBloc<PostModel>(repository: getIt<IBasePaginationRepository<PostModel>>()),
  child: PaginationListView<PostModel>(
    separatorBuilder: (_, _) => const Divider(height: 1),
    itemBuilder: (context, index, post) => ListTile(title: Text(post.title)),
  ),
);
```

| 이벤트 | 동작 |
|--------|------|
| `PaginationFetched` | 첫 페이지 요청 (Bloc 생성 시 자동 / 에러 화면 다시 시도) |
| `PaginationFetchedMore` | 다음 페이지 요청 (리스트 끝 근처에서 자동 / 하단 다시 시도) |
| `PaginationRefreshed(completer:)` | 당겨서 새로고침 (실패하면 기존 목록 유지 + completer 로 에러 전달) |

| 상태 | 화면 |
|------|------|
| `CursorPaginationLoading` | 가운데 로딩 |
| `CursorPaginationError` | 에러 문구 + 다시 시도 |
| `CursorPagination` | 목록 (빈 목록이면 빈 화면 문구), 당겨서 새로고침 |
| `CursorPaginationFetchingMore` | 목록 + 하단 로딩 |
| `CursorPaginationFetchMoreError` | 목록 + 하단 "다시 시도" (자동 재시도 안 함) |

- 다음 페이지를 불러오는 중에는 중복 요청하지 않고, 새로고침 중 늦게 도착한 이전 응답은 버립니다.
- 예시 : `dio/sample/sample_post_pagination.dart` (jsonplaceholder 응답을 CursorPagination 으로 변환), Lobby 홈 탭

## 강제 / 권장 업데이트 (app_update)

```
앱 시작 → AppUpdateCubit 이 버전 확인 (최대 5초)
  현재 < minVersion     → AppUpdateRequired → /update (ForceUpdateScreen)
  현재 < latestVersion  → AppUpdateOptional → Splash 에서 다이얼로그 (나중에 / 업데이트)
  그 외 / 확인 실패     → AppUpdateNone     → 평소 흐름
```

- 버전 비교는 `AppVersion.parse()` 로 자리별 숫자 비교를 합니다. (`1.10.0 > 1.9.0`, 빌드 번호 `+45` 는 무시)
- "나중에" 를 누르면 그 최신 버전을 SecureStorage(`SKIPPED_UPDATE_VERSION_KEY`)에 저장하고 다시 묻지 않습니다. 더 새 버전이 나오면 다시 안내합니다.
- 버전 정보는 `IAppVersionRepository` 로 가져옵니다. 기본은 서버 API(`GET /app/version?platform=android|ios`)이고, Remote Config 로 바꾸려면 구현체만 교체합니다.
- 스토어 주소 : 서버의 `storeUrl` → 없으면 Android 는 패키지 이름, iOS 는 `data.dart` 의 `appStoreId` 로 만듭니다.

## 권한 처리 (permission_handler)

```dart
final granted = await requestAppPermission(context, ref, AppPermission.camera, rationale: '...');
```

| 권한 상태 | 동작 |
|-----------|------|
| granted / limited / provisional | 바로 true |
| denied (아직 안 물어봄) | rationale 이 있으면 설명 다이얼로그 → OS 팝업 → 결과 |
| permanentlyDenied (설정에서 꺼짐) | "설정으로 이동" 다이얼로그 → 앱 설정 화면, false |
| restricted (iOS 자녀 보호 등) | false |

- OS 팝업 요청 결과가 permanentlyDenied 여도 설정 다이얼로그를 띄웁니다. (Android "다시 묻지 않음" 상태는 팝업 없이 거부만 돌아올 수 있음)
- `permission_handler` 는 12.x 로 고정 (13.x 는 AGP 9 / compileSdk 37 필요)
- 권한을 추가 / 삭제할 때는 `AppPermission`, `AndroidManifest.xml`, `Info.plist`(사용 이유 문구), `Podfile`(`PERMISSION_XXX=1`) 네 곳을 함께 맞춥니다. Podfile 을 바꾸면 `pod install` 을 다시 실행합니다.
- 테스트 화면 : 마이 탭 → 권한 테스트

## 로컬 알림 (flutter_local_notifications)

- `main.dart` 에서 `LocalNotificationService.instance.init()` 으로 초기화합니다. (권한 팝업은 띄우지 않음)
- 알림을 보내기 전 `requestPermission()` 으로 권한을 요청합니다. (Android 13+ / iOS)
- `payload` 에 GoRouter 경로(`'/...'`)를 넣으면 알림 탭 시 해당 화면으로 이동합니다.
- 예약 알림은 Android 에서 inexact 모드라 수 분 늦을 수 있습니다. 정확한 시각이 필요하면 `SCHEDULE_EXACT_ALARM` 권한을 추가하세요.
- 네이티브 설정 : Android `build.gradle.kts` (desugaring), `AndroidManifest.xml` (예약 알림 receiver), iOS `AppDelegate.swift` (delegate 등록)
- 테스트 화면 : 마이 탭 → 알림 테스트

## 폴더 구조

```
common/
├── app_update/         # 강제 / 권장 업데이트 (model / repository / cubit / view : ForceUpdateScreen, 다이얼로그)
├── di/                # get_it 서비스 로케이터 (locator.dart : setupLocator)
├── const/              # 상수값 (colors, data : 토큰 key / splash 시간, env : Flavor 별 서버 주소)
├── dio/                # Dio + Retrofit + JsonSerializable
│   ├── dio.dart        #   createDio, CustomInterceptor
│   ├── response/       #   ApiResponse (공통 응답 모델)
│   └── sample/         #   Retrofit Repository / JsonSerializable Model 예시
├── error/              # AppException (에러 종류별 공통 처리)
├── layout/             # DefaultLayout, LoaderOverlay (공통 레이아웃)
├── network/            # ConnectivityCubit (네트워크 연결 상태)
├── notification/       # 로컬 알림 서비스 + 알림 탭 라우팅
├── permission/         # 권한 처리 (AppPermission, PermissionService, requestAppPermission)
├── pagination/         # 커서 페이지네이션 (model / repository / bloc / view : PaginationListView)
├── route/              # app_router (GoRouter), router_guard (RouterGuard), app_routes
├── theme/              # 라이트/다크 테마
│   ├── app_colors.dart #   의미 기반 컬러 (ThemeExtension) : context.colors.xxx
│   ├── app_theme.dart  #   AppTheme.light / AppTheme.dark
│   └── theme_mode_cubit.dart # 시스템/라이트/다크 전환 + 저장 (ThemeModeCubit)
├── view/               # SplashScreen, NotificationTestScreen, PermissionTestScreen
└── view_component/     # 공통 UI 컴포넌트 (SnackBar, showErrorSnackBar, OfflineBanner 등)
```
