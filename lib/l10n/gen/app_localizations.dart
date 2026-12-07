import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @commonRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @tabHome.
  ///
  /// In ko, this message translates to:
  /// **'홈'**
  String get tabHome;

  /// No description provided for @tabSearch.
  ///
  /// In ko, this message translates to:
  /// **'검색'**
  String get tabSearch;

  /// No description provided for @tabMy.
  ///
  /// In ko, this message translates to:
  /// **'마이'**
  String get tabMy;

  /// No description provided for @homeLoadFailed.
  ///
  /// In ko, this message translates to:
  /// **'데이터를 불러오지 못했습니다.'**
  String get homeLoadFailed;

  /// No description provided for @searchHint.
  ///
  /// In ko, this message translates to:
  /// **'검색어를 입력하세요'**
  String get searchHint;

  /// No description provided for @searchEmpty.
  ///
  /// In ko, this message translates to:
  /// **'검색 결과가 여기에 표시됩니다.'**
  String get searchEmpty;

  /// No description provided for @themeTitle.
  ///
  /// In ko, this message translates to:
  /// **'테마'**
  String get themeTitle;

  /// No description provided for @themeChange.
  ///
  /// In ko, this message translates to:
  /// **'테마 변경'**
  String get themeChange;

  /// No description provided for @themeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템'**
  String get themeSystem;

  /// No description provided for @themeSystemSetting.
  ///
  /// In ko, this message translates to:
  /// **'시스템 설정'**
  String get themeSystemSetting;

  /// No description provided for @themeLight.
  ///
  /// In ko, this message translates to:
  /// **'라이트'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ko, this message translates to:
  /// **'다크'**
  String get themeDark;

  /// No description provided for @myLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get myLogout;

  /// No description provided for @loginSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'소셜 계정으로 간편하게 시작하세요.'**
  String get loginSubtitle;

  /// No description provided for @loginWithGoogle.
  ///
  /// In ko, this message translates to:
  /// **'Google로 시작하기'**
  String get loginWithGoogle;

  /// No description provided for @loginWithApple.
  ///
  /// In ko, this message translates to:
  /// **'Apple로 시작하기'**
  String get loginWithApple;

  /// No description provided for @loginWithKakao.
  ///
  /// In ko, this message translates to:
  /// **'카카오로 시작하기'**
  String get loginWithKakao;

  /// No description provided for @loginWithNaver.
  ///
  /// In ko, this message translates to:
  /// **'네이버로 시작하기'**
  String get loginWithNaver;

  /// No description provided for @loginProviderGoogle.
  ///
  /// In ko, this message translates to:
  /// **'Google'**
  String get loginProviderGoogle;

  /// No description provided for @loginProviderApple.
  ///
  /// In ko, this message translates to:
  /// **'Apple'**
  String get loginProviderApple;

  /// No description provided for @loginProviderKakao.
  ///
  /// In ko, this message translates to:
  /// **'카카오'**
  String get loginProviderKakao;

  /// No description provided for @loginProviderNaver.
  ///
  /// In ko, this message translates to:
  /// **'네이버'**
  String get loginProviderNaver;

  /// No description provided for @loginFailed.
  ///
  /// In ko, this message translates to:
  /// **'로그인에 실패했습니다.'**
  String get loginFailed;

  /// No description provided for @loginNotReady.
  ///
  /// In ko, this message translates to:
  /// **'{provider} 로그인은 준비 중입니다.'**
  String loginNotReady(String provider);

  /// No description provided for @notificationTestTitle.
  ///
  /// In ko, this message translates to:
  /// **'알림 테스트'**
  String get notificationTestTitle;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In ko, this message translates to:
  /// **'알림 권한이 꺼져 있어요. 설정에서 허용해 주세요.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationOpenedFromTap.
  ///
  /// In ko, this message translates to:
  /// **'알림을 탭해서 이 화면으로 들어왔어요.'**
  String get notificationOpenedFromTap;

  /// No description provided for @notificationSendNow.
  ///
  /// In ko, this message translates to:
  /// **'지금 알림 보내기'**
  String get notificationSendNow;

  /// No description provided for @notificationTestPushTitle.
  ///
  /// In ko, this message translates to:
  /// **'테스트 알림'**
  String get notificationTestPushTitle;

  /// No description provided for @notificationTestPushBody.
  ///
  /// In ko, this message translates to:
  /// **'탭하면 알림 테스트 화면으로 이동합니다.'**
  String get notificationTestPushBody;

  /// No description provided for @notificationScheduleIn10s.
  ///
  /// In ko, this message translates to:
  /// **'10초 뒤 알림 예약'**
  String get notificationScheduleIn10s;

  /// No description provided for @notificationScheduledTitle.
  ///
  /// In ko, this message translates to:
  /// **'예약 알림'**
  String get notificationScheduledTitle;

  /// No description provided for @notificationScheduledBody.
  ///
  /// In ko, this message translates to:
  /// **'10초 전에 예약한 알림입니다.'**
  String get notificationScheduledBody;

  /// No description provided for @notificationScheduledSnack.
  ///
  /// In ko, this message translates to:
  /// **'10초 뒤 알림이 와요. 앱을 백그라운드로 보내 확인해 보세요.'**
  String get notificationScheduledSnack;

  /// No description provided for @notificationCancelAll.
  ///
  /// In ko, this message translates to:
  /// **'모든 알림 취소'**
  String get notificationCancelAll;

  /// No description provided for @notificationCancelledAll.
  ///
  /// In ko, this message translates to:
  /// **'모든 알림을 취소했어요.'**
  String get notificationCancelledAll;

  /// No description provided for @notificationAndroidDelayNote.
  ///
  /// In ko, this message translates to:
  /// **'Android 는 배터리 최적화를 위해 예약 알림이 수 초~수 분 늦게 올 수 있어요.'**
  String get notificationAndroidDelayNote;

  /// No description provided for @updateRequiredTitle.
  ///
  /// In ko, this message translates to:
  /// **'업데이트가 필요해요'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In ko, this message translates to:
  /// **'지금 버전은 더 이상 사용할 수 없어요.\n스토어에서 최신 버전으로 업데이트해 주세요.'**
  String get updateRequiredMessage;

  /// No description provided for @updateVersionInfo.
  ///
  /// In ko, this message translates to:
  /// **'현재 버전 {current} · 필요한 버전 {required} 이상'**
  String updateVersionInfo(String current, String required);

  /// No description provided for @updateOptionalTitle.
  ///
  /// In ko, this message translates to:
  /// **'새 버전이 나왔어요'**
  String get updateOptionalTitle;

  /// No description provided for @updateOptionalMessage.
  ///
  /// In ko, this message translates to:
  /// **'{version} 버전으로 업데이트하면 더 나아진 앱을 사용할 수 있어요.'**
  String updateOptionalMessage(String version);

  /// No description provided for @updateNow.
  ///
  /// In ko, this message translates to:
  /// **'업데이트'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get updateLater;

  /// No description provided for @permissionCamera.
  ///
  /// In ko, this message translates to:
  /// **'카메라'**
  String get permissionCamera;

  /// No description provided for @permissionPhotos.
  ///
  /// In ko, this message translates to:
  /// **'사진'**
  String get permissionPhotos;

  /// No description provided for @permissionMicrophone.
  ///
  /// In ko, this message translates to:
  /// **'마이크'**
  String get permissionMicrophone;

  /// No description provided for @permissionLocation.
  ///
  /// In ko, this message translates to:
  /// **'위치'**
  String get permissionLocation;

  /// No description provided for @permissionNotification.
  ///
  /// In ko, this message translates to:
  /// **'알림'**
  String get permissionNotification;

  /// No description provided for @permissionRationaleTitle.
  ///
  /// In ko, this message translates to:
  /// **'{permission} 권한이 필요해요'**
  String permissionRationaleTitle(String permission);

  /// No description provided for @permissionSettingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'{permission} 권한이 꺼져 있어요'**
  String permissionSettingsTitle(String permission);

  /// No description provided for @permissionSettingsMessage.
  ///
  /// In ko, this message translates to:
  /// **'이 기능을 쓰려면 설정에서 {permission} 권한을 허용해 주세요.'**
  String permissionSettingsMessage(String permission);

  /// No description provided for @permissionContinue.
  ///
  /// In ko, this message translates to:
  /// **'계속'**
  String get permissionContinue;

  /// No description provided for @permissionOpenSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정으로 이동'**
  String get permissionOpenSettings;

  /// No description provided for @permissionTestTitle.
  ///
  /// In ko, this message translates to:
  /// **'권한 테스트'**
  String get permissionTestTitle;

  /// No description provided for @permissionTestDescription.
  ///
  /// In ko, this message translates to:
  /// **'항목을 누르면 공통 권한 요청 흐름(설명 → OS 팝업 → 설정 안내)이 실행돼요.'**
  String get permissionTestDescription;

  /// No description provided for @permissionTestRationale.
  ///
  /// In ko, this message translates to:
  /// **'권한 요청 흐름을 확인하기 위해 {permission} 권한을 요청해요.'**
  String permissionTestRationale(String permission);

  /// No description provided for @permissionStatusGranted.
  ///
  /// In ko, this message translates to:
  /// **'허용됨'**
  String get permissionStatusGranted;

  /// No description provided for @permissionStatusDenied.
  ///
  /// In ko, this message translates to:
  /// **'허용 안 됨'**
  String get permissionStatusDenied;

  /// No description provided for @permissionStatusPermanentlyDenied.
  ///
  /// In ko, this message translates to:
  /// **'설정에서 꺼짐'**
  String get permissionStatusPermanentlyDenied;

  /// No description provided for @permissionStatusRestricted.
  ///
  /// In ko, this message translates to:
  /// **'기기에서 제한됨'**
  String get permissionStatusRestricted;

  /// No description provided for @permissionStatusLimited.
  ///
  /// In ko, this message translates to:
  /// **'일부 허용'**
  String get permissionStatusLimited;

  /// No description provided for @permissionStatusProvisional.
  ///
  /// In ko, this message translates to:
  /// **'임시 허용'**
  String get permissionStatusProvisional;

  /// No description provided for @paginationEmpty.
  ///
  /// In ko, this message translates to:
  /// **'표시할 항목이 없어요.'**
  String get paginationEmpty;

  /// No description provided for @paginationFetchMoreFailed.
  ///
  /// In ko, this message translates to:
  /// **'더 불러오지 못했어요.'**
  String get paginationFetchMoreFailed;

  /// No description provided for @networkOffline.
  ///
  /// In ko, this message translates to:
  /// **'인터넷 연결이 끊겼어요.'**
  String get networkOffline;

  /// No description provided for @errorNetwork.
  ///
  /// In ko, this message translates to:
  /// **'인터넷 연결을 확인해 주세요.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In ko, this message translates to:
  /// **'응답이 늦어지고 있어요. 잠시 후 다시 시도해 주세요.'**
  String get errorTimeout;

  /// No description provided for @errorBadRequest.
  ///
  /// In ko, this message translates to:
  /// **'요청을 처리할 수 없어요.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 만료됐어요. 다시 로그인해 주세요.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In ko, this message translates to:
  /// **'접근 권한이 없어요.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In ko, this message translates to:
  /// **'요청한 정보를 찾을 수 없어요.'**
  String get errorNotFound;

  /// No description provided for @errorServer.
  ///
  /// In ko, this message translates to:
  /// **'서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In ko, this message translates to:
  /// **'알 수 없는 오류가 발생했어요.'**
  String get errorUnknown;

  /// No description provided for @formationTitle.
  ///
  /// In ko, this message translates to:
  /// **'포메이션'**
  String get formationTitle;

  /// No description provided for @formationAutoAssign.
  ///
  /// In ko, this message translates to:
  /// **'자동 배치'**
  String get formationAutoAssign;

  /// No description provided for @formationQuarter.
  ///
  /// In ko, this message translates to:
  /// **'{quarter}쿼터'**
  String formationQuarter(int quarter);

  /// No description provided for @formationOurTeam.
  ///
  /// In ko, this message translates to:
  /// **'우리팀'**
  String get formationOurTeam;

  /// No description provided for @formationMercenary.
  ///
  /// In ko, this message translates to:
  /// **'용병'**
  String get formationMercenary;

  /// No description provided for @formationPlayed.
  ///
  /// In ko, this message translates to:
  /// **'{quarters}쿼터'**
  String formationPlayed(String quarters);

  /// No description provided for @formationDragHint.
  ///
  /// In ko, this message translates to:
  /// **'선수를 길게 눌러 그라운드 자리에 놓으면 교체돼요.'**
  String get formationDragHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
