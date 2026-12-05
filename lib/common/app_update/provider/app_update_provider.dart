import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/model/app_version.dart';
import 'package:jjajwo/common/app_update/model/app_version_info.dart';
import 'package:jjajwo/common/app_update/repository/app_version_repository.dart';
import 'package:jjajwo/common/const/data.dart';
import 'package:jjajwo/common/storage/secure_storage.dart';

/// 설치된 앱 정보 (version 은 pubspec.yaml 의 version 에서 + 앞부분)
/// 앱 시작 시 읽기에 실패하면 바로 업데이트 확인을 건너뛴다.
final packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform(), retry: (_, _) => null);

/// 앱 업데이트 확인 (강제 / 권장)
///
/// 앱 시작 시 한 번 확인하고, RouterGuard 가 결과에 따라 화면을 정한다.
///   Checking / Optional → Splash 유지 (Optional 이면 Splash 에서 다이얼로그)
///   Required            → '/update' (강제 업데이트 화면)
///   None                → 평소 흐름 (Login / Lobby)
///
/// 버전 정보를 못 가져오면(서버 오류, 시간 초과 등) 사용자를 막지 않고 None 으로 진행한다.
final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateStatus>(AppUpdateNotifier.new);

class AppUpdateNotifier extends Notifier<AppUpdateStatus> {
  /// 버전 확인을 기다리는 최대 시간 (넘으면 확인 실패로 보고 진행)
  static const checkTimeout = Duration(seconds: 5);

  @override
  AppUpdateStatus build() {
    final buildRef = ref;
    Future.microtask(() async {
      if (buildRef.mounted) await check();
    });
    return const AppUpdateChecking();
  }

  Future<void> check() async {
    final operationRef = ref;
    state = const AppUpdateChecking();

    try {
      final packageInfo = await ref.read(packageInfoProvider.future);
      if (!operationRef.mounted) return;
      final info = await ref.read(appVersionRepositoryProvider).fetchVersionInfo(_platformName).timeout(checkTimeout);

      if (!operationRef.mounted) return;
      final current = AppVersion.parse(packageInfo.version);
      final storeUrl = info.storeUrl ?? defaultStoreUrl(defaultTargetPlatform, packageInfo.packageName);

      if (current < AppVersion.parse(info.minVersion)) {
        state = AppUpdateRequired(currentVersion: packageInfo.version, info: info, storeUrl: storeUrl);
        return;
      }

      if (current < AppVersion.parse(info.latestVersion)) {
        final skipped = await _isSkipped(info);
        if (!operationRef.mounted) return;
        if (!skipped) {
          state = AppUpdateOptional(currentVersion: packageInfo.version, info: info, storeUrl: storeUrl);
          return;
        }
      }

      state = const AppUpdateNone();
    } catch (error) {
      if (!operationRef.mounted) return;
      if (kDebugMode) debugPrint('⚠️ 업데이트 확인 실패 (그대로 진행) : $error');
      state = const AppUpdateNone();
    }
  }

  /// 권장 업데이트 "나중에" : 같은 최신 버전은 다시 묻지 않는다. (더 새 버전이 나오면 다시 안내)
  Future<void> skipOptionalUpdate() async {
    final current = state;
    if (current is! AppUpdateOptional) return;

    state = const AppUpdateNone();
    await ref.read(secureStorageProvider).write(key: SKIPPED_UPDATE_VERSION_KEY, value: current.info.latestVersion);
  }

  /// 스토어 열기
  /// 권장 업데이트면 스토어로 보낸 뒤 앱은 평소대로 진행하고,
  /// 강제 업데이트면 업데이트 화면에 그대로 남는다.
  Future<void> openStore() async {
    final current = state;
    if (current is! AppUpdateAvailable) return;

    if (current is AppUpdateOptional) state = const AppUpdateNone();

    final opened = await launchUrl(Uri.parse(current.storeUrl), mode: LaunchMode.externalApplication);
    if (!opened && kDebugMode) debugPrint('⚠️ 스토어를 열지 못함 : ${current.storeUrl}');
  }

  Future<bool> _isSkipped(AppVersionInfo info) async {
    final skipped = await ref.read(secureStorageProvider).read(key: SKIPPED_UPDATE_VERSION_KEY);
    return skipped == info.latestVersion;
  }

  String get _platformName => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';
}

/// 서버가 storeUrl 을 주지 않을 때 쓰는 기본 스토어 주소
///   Android : 플레이스토어 (패키지 이름)
///   iOS     : 앱스토어 (data.dart 의 appStoreId)
String defaultStoreUrl(TargetPlatform platform, String packageName) {
  return switch (platform) {
    TargetPlatform.iOS => 'https://apps.apple.com/app/id$appStoreId',
    _ => 'https://play.google.com/store/apps/details?id=$packageName',
  };
}
