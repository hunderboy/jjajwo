import 'package:json_annotation/json_annotation.dart';

part 'app_version_info.g.dart';

/// 서버(또는 Remote Config)에서 받는 버전 정보
///
/// 서버 응답 예시 (GET /app/version?platform=ios)
/// ```json
/// { "minVersion": "1.2.0", "latestVersion": "1.4.0", "storeUrl": "https://apps.apple.com/app/id123" }
/// ```
///   minVersion    : 이 버전보다 낮으면 강제 업데이트 (앱 사용 불가)
///   latestVersion : 이 버전보다 낮으면 권장 업데이트 ("나중에" 가능)
///   storeUrl      : (선택) 없으면 플랫폼별 기본 스토어 주소를 사용
@JsonSerializable(createToJson: false)
class AppVersionInfo {
  final String minVersion;
  final String latestVersion;
  final String? storeUrl;

  const AppVersionInfo({
    required this.minVersion,
    required this.latestVersion,
    this.storeUrl,
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) =>
      _$AppVersionInfoFromJson(json);
}
