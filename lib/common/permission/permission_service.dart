import 'package:permission_handler/permission_handler.dart';

/// permission_handler 호출을 감싼 서비스
/// 테스트에서 getIt 에 가짜 PermissionService 를 등록해 OS 권한 팝업 없이 흐름을 확인한다.

class PermissionService {
  const PermissionService();

  /// 현재 권한 상태 (팝업 없음)
  Future<PermissionStatus> status(Permission permission) => permission.status;

  /// OS 권한 팝업 띄우기
  /// 이미 거부했거나 "다시 묻지 않음" 상태면 팝업 없이 결과만 돌아온다.
  Future<PermissionStatus> request(Permission permission) =>
      permission.request();

  /// 앱 설정 화면 열기
  Future<bool> openSettings() => openAppSettings();
}
