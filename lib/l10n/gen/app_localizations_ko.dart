// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonCancel => '취소';

  @override
  String get tabHome => '홈';

  @override
  String get tabSearch => '검색';

  @override
  String get tabMy => '마이';

  @override
  String get homeLoadFailed => '데이터를 불러오지 못했습니다.';

  @override
  String get searchHint => '검색어를 입력하세요';

  @override
  String get searchEmpty => '검색 결과가 여기에 표시됩니다.';

  @override
  String get themeTitle => '테마';

  @override
  String get themeChange => '테마 변경';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeSystemSetting => '시스템 설정';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get myLogout => '로그아웃';

  @override
  String get loginSubtitle => '소셜 계정으로 간편하게 시작하세요.';

  @override
  String get loginWithGoogle => 'Google로 시작하기';

  @override
  String get loginWithApple => 'Apple로 시작하기';

  @override
  String get loginWithKakao => '카카오로 시작하기';

  @override
  String get loginWithNaver => '네이버로 시작하기';

  @override
  String get loginProviderGoogle => 'Google';

  @override
  String get loginProviderApple => 'Apple';

  @override
  String get loginProviderKakao => '카카오';

  @override
  String get loginProviderNaver => '네이버';

  @override
  String get loginFailed => '로그인에 실패했습니다.';

  @override
  String loginNotReady(String provider) {
    return '$provider 로그인은 준비 중입니다.';
  }

  @override
  String get notificationTestTitle => '알림 테스트';

  @override
  String get notificationPermissionDenied => '알림 권한이 꺼져 있어요. 설정에서 허용해 주세요.';

  @override
  String get notificationOpenedFromTap => '알림을 탭해서 이 화면으로 들어왔어요.';

  @override
  String get notificationSendNow => '지금 알림 보내기';

  @override
  String get notificationTestPushTitle => '테스트 알림';

  @override
  String get notificationTestPushBody => '탭하면 알림 테스트 화면으로 이동합니다.';

  @override
  String get notificationScheduleIn10s => '10초 뒤 알림 예약';

  @override
  String get notificationScheduledTitle => '예약 알림';

  @override
  String get notificationScheduledBody => '10초 전에 예약한 알림입니다.';

  @override
  String get notificationScheduledSnack =>
      '10초 뒤 알림이 와요. 앱을 백그라운드로 보내 확인해 보세요.';

  @override
  String get notificationCancelAll => '모든 알림 취소';

  @override
  String get notificationCancelledAll => '모든 알림을 취소했어요.';

  @override
  String get notificationAndroidDelayNote =>
      'Android 는 배터리 최적화를 위해 예약 알림이 수 초~수 분 늦게 올 수 있어요.';

  @override
  String get updateRequiredTitle => '업데이트가 필요해요';

  @override
  String get updateRequiredMessage =>
      '지금 버전은 더 이상 사용할 수 없어요.\n스토어에서 최신 버전으로 업데이트해 주세요.';

  @override
  String updateVersionInfo(String current, String required) {
    return '현재 버전 $current · 필요한 버전 $required 이상';
  }

  @override
  String get updateOptionalTitle => '새 버전이 나왔어요';

  @override
  String updateOptionalMessage(String version) {
    return '$version 버전으로 업데이트하면 더 나아진 앱을 사용할 수 있어요.';
  }

  @override
  String get updateNow => '업데이트';

  @override
  String get updateLater => '나중에';

  @override
  String get permissionCamera => '카메라';

  @override
  String get permissionPhotos => '사진';

  @override
  String get permissionMicrophone => '마이크';

  @override
  String get permissionLocation => '위치';

  @override
  String get permissionNotification => '알림';

  @override
  String permissionRationaleTitle(String permission) {
    return '$permission 권한이 필요해요';
  }

  @override
  String permissionSettingsTitle(String permission) {
    return '$permission 권한이 꺼져 있어요';
  }

  @override
  String permissionSettingsMessage(String permission) {
    return '이 기능을 쓰려면 설정에서 $permission 권한을 허용해 주세요.';
  }

  @override
  String get permissionContinue => '계속';

  @override
  String get permissionOpenSettings => '설정으로 이동';

  @override
  String get permissionTestTitle => '권한 테스트';

  @override
  String get permissionTestDescription =>
      '항목을 누르면 공통 권한 요청 흐름(설명 → OS 팝업 → 설정 안내)이 실행돼요.';

  @override
  String permissionTestRationale(String permission) {
    return '권한 요청 흐름을 확인하기 위해 $permission 권한을 요청해요.';
  }

  @override
  String get permissionStatusGranted => '허용됨';

  @override
  String get permissionStatusDenied => '허용 안 됨';

  @override
  String get permissionStatusPermanentlyDenied => '설정에서 꺼짐';

  @override
  String get permissionStatusRestricted => '기기에서 제한됨';

  @override
  String get permissionStatusLimited => '일부 허용';

  @override
  String get permissionStatusProvisional => '임시 허용';

  @override
  String get paginationEmpty => '표시할 항목이 없어요.';

  @override
  String get paginationFetchMoreFailed => '더 불러오지 못했어요.';

  @override
  String get networkOffline => '인터넷 연결이 끊겼어요.';

  @override
  String get errorNetwork => '인터넷 연결을 확인해 주세요.';

  @override
  String get errorTimeout => '응답이 늦어지고 있어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errorBadRequest => '요청을 처리할 수 없어요.';

  @override
  String get errorUnauthorized => '로그인이 만료됐어요. 다시 로그인해 주세요.';

  @override
  String get errorForbidden => '접근 권한이 없어요.';

  @override
  String get errorNotFound => '요청한 정보를 찾을 수 없어요.';

  @override
  String get errorServer => '서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errorUnknown => '알 수 없는 오류가 발생했어요.';

  @override
  String get formationTitle => '포메이션';

  @override
  String get formationAutoAssign => '자동 배치';

  @override
  String formationQuarter(int quarter) {
    return '$quarter쿼터';
  }

  @override
  String get formationOurTeam => '우리팀';

  @override
  String get formationMercenary => '용병';

  @override
  String formationPlayed(String quarters) {
    return '$quarters쿼터';
  }

  @override
  String get formationDragHint => '선수를 길게 눌러 그라운드 자리에 놓으면 교체돼요.';
}
