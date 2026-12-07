import 'package:jjajwo/common/app_update/model/app_version_info.dart';

/// 업데이트 확인 결과
///   AppUpdateChecking : 확인 중 (Splash 유지)
///   AppUpdateNone     : 업데이트 불필요 / 확인 실패 / 권장 업데이트를 "나중에"로 넘김 → 평소대로 진행
///   AppUpdateOptional : 권장 업데이트 (Splash 에서 다이얼로그, 선택 후 진행)
///   AppUpdateRequired : 강제 업데이트 (업데이트 화면에서 더 진행 불가)
sealed class AppUpdateStatus {
  const AppUpdateStatus();
}

class AppUpdateChecking extends AppUpdateStatus {
  const AppUpdateChecking();
}

class AppUpdateNone extends AppUpdateStatus {
  const AppUpdateNone();
}

/// 권장 / 강제 업데이트 공통 정보
sealed class AppUpdateAvailable extends AppUpdateStatus {
  /// 현재 설치된 앱 버전
  final String currentVersion;
  final AppVersionInfo info;

  /// 이동할 스토어 주소
  final String storeUrl;

  const AppUpdateAvailable({
    required this.currentVersion,
    required this.info,
    required this.storeUrl,
  });
}

class AppUpdateOptional extends AppUpdateAvailable {
  const AppUpdateOptional({
    required super.currentVersion,
    required super.info,
    required super.storeUrl,
  });
}

class AppUpdateRequired extends AppUpdateAvailable {
  const AppUpdateRequired({
    required super.currentVersion,
    required super.info,
    required super.storeUrl,
  });
}
