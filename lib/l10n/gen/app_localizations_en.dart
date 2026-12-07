// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get tabHome => 'Home';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabMy => 'My';

  @override
  String get homeLoadFailed => 'Couldn\'t load data.';

  @override
  String get searchHint => 'Enter a search term';

  @override
  String get searchEmpty => 'Search results will appear here.';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeChange => 'Change theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeSystemSetting => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get myLogout => 'Log out';

  @override
  String get loginSubtitle => 'Get started with your social account.';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get loginWithApple => 'Continue with Apple';

  @override
  String get loginWithKakao => 'Continue with Kakao';

  @override
  String get loginWithNaver => 'Continue with Naver';

  @override
  String get loginProviderGoogle => 'Google';

  @override
  String get loginProviderApple => 'Apple';

  @override
  String get loginProviderKakao => 'Kakao';

  @override
  String get loginProviderNaver => 'Naver';

  @override
  String get loginFailed => 'Login failed.';

  @override
  String loginNotReady(String provider) {
    return '$provider login is coming soon.';
  }

  @override
  String get notificationTestTitle => 'Notification test';

  @override
  String get notificationPermissionDenied =>
      'Notifications are turned off. Please allow them in Settings.';

  @override
  String get notificationOpenedFromTap =>
      'You opened this screen by tapping a notification.';

  @override
  String get notificationSendNow => 'Send notification now';

  @override
  String get notificationTestPushTitle => 'Test notification';

  @override
  String get notificationTestPushBody =>
      'Tap to open the notification test screen.';

  @override
  String get notificationScheduleIn10s => 'Schedule in 10 seconds';

  @override
  String get notificationScheduledTitle => 'Scheduled notification';

  @override
  String get notificationScheduledBody =>
      'This notification was scheduled 10 seconds ago.';

  @override
  String get notificationScheduledSnack =>
      'A notification will arrive in 10 seconds. Send the app to the background to see it.';

  @override
  String get notificationCancelAll => 'Cancel all notifications';

  @override
  String get notificationCancelledAll => 'All notifications cancelled.';

  @override
  String get notificationAndroidDelayNote =>
      'On Android, scheduled notifications may arrive a few seconds to minutes late due to battery optimization.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version is no longer supported.\nPlease update to the latest version from the store.';

  @override
  String updateVersionInfo(String current, String required) {
    return 'Current version $current · Requires $required or later';
  }

  @override
  String get updateOptionalTitle => 'A new version is available';

  @override
  String updateOptionalMessage(String version) {
    return 'Update to version $version for the best experience.';
  }

  @override
  String get updateNow => 'Update';

  @override
  String get updateLater => 'Later';

  @override
  String get permissionCamera => 'Camera';

  @override
  String get permissionPhotos => 'Photos';

  @override
  String get permissionMicrophone => 'Microphone';

  @override
  String get permissionLocation => 'Location';

  @override
  String get permissionNotification => 'Notifications';

  @override
  String permissionRationaleTitle(String permission) {
    return '$permission permission needed';
  }

  @override
  String permissionSettingsTitle(String permission) {
    return '$permission permission is off';
  }

  @override
  String permissionSettingsMessage(String permission) {
    return 'To use this feature, allow $permission permission in Settings.';
  }

  @override
  String get permissionContinue => 'Continue';

  @override
  String get permissionOpenSettings => 'Open Settings';

  @override
  String get permissionTestTitle => 'Permission test';

  @override
  String get permissionTestDescription =>
      'Tap an item to run the common permission flow (explanation → system prompt → settings guide).';

  @override
  String permissionTestRationale(String permission) {
    return 'Requesting $permission permission to check the permission flow.';
  }

  @override
  String get permissionStatusGranted => 'Allowed';

  @override
  String get permissionStatusDenied => 'Not allowed';

  @override
  String get permissionStatusPermanentlyDenied => 'Off in Settings';

  @override
  String get permissionStatusRestricted => 'Restricted on device';

  @override
  String get permissionStatusLimited => 'Limited';

  @override
  String get permissionStatusProvisional => 'Provisional';

  @override
  String get paginationEmpty => 'Nothing to show yet.';

  @override
  String get paginationFetchMoreFailed => 'Couldn\'t load more.';

  @override
  String get networkOffline => 'You\'re offline.';

  @override
  String get errorNetwork => 'Please check your internet connection.';

  @override
  String get errorTimeout =>
      'The server is taking too long. Please try again later.';

  @override
  String get errorBadRequest => 'The request couldn\'t be processed.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please log in again.';

  @override
  String get errorForbidden => 'You don\'t have permission.';

  @override
  String get errorNotFound => 'The requested item couldn\'t be found.';

  @override
  String get errorServer =>
      'Something went wrong on the server. Please try again later.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get formationTitle => 'Formation';

  @override
  String get formationAutoAssign => 'Auto assign';

  @override
  String formationQuarter(int quarter) {
    return 'Q$quarter';
  }

  @override
  String get formationOurTeam => 'Our team';

  @override
  String get formationMercenary => 'Guest players';

  @override
  String formationPlayed(String quarters) {
    return '$quarters Q';
  }

  @override
  String get formationDragHint =>
      'Long-press a player and drop onto the pitch to swap.';
}
