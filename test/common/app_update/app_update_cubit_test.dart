import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/app_update/model/app_update_status.dart';
import 'package:jjajwo/common/app_update/model/app_version_info.dart';
import 'package:jjajwo/common/app_update/repository/app_version_repository.dart';
import 'package:jjajwo/common/const/data.dart';

class FakeAppVersionRepository implements IAppVersionRepository {
  AppVersionInfo info;
  Object? error;
  int calls = 0;

  FakeAppVersionRepository(this.info);

  @override
  Future<AppVersionInfo> fetchVersionInfo(String platform) async {
    calls++;
    if (error != null) throw error!;
    return info;
  }
}

PackageInfo _packageInfo(String version) => PackageInfo(
  appName: 'Test',
  packageName: 'com.example.test',
  version: version,
  buildNumber: '1',
);

void main() {
  late FakeAppVersionRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeAppVersionRepository(
      const AppVersionInfo(minVersion: '1.0.0', latestVersion: '1.0.0'),
    );
  });

  /// [currentVersion] 이 설치된 앱으로 업데이트 확인을 마친 Cubit 을 돌려준다.
  Future<AppUpdateCubit> checkWith(String currentVersion) async {
    final cubit = AppUpdateCubit(
      repository: repository,
      storage: const FlutterSecureStorage(),
      loadPackageInfo: () async => _packageInfo(currentVersion),
    );
    addTearDown(cubit.close);

    await cubit.check();
    return cubit;
  }

  test('현재 버전이 minVersion 보다 낮으면 강제 업데이트', () async {
    repository.info = const AppVersionInfo(
      minVersion: '1.2.0',
      latestVersion: '1.4.0',
      storeUrl: 'https://store.example.com/app',
    );

    final cubit = await checkWith('1.1.9');
    final status = cubit.state;

    expect(status, isA<AppUpdateRequired>());
    status as AppUpdateRequired;
    expect(status.currentVersion, '1.1.9');
    expect(status.storeUrl, 'https://store.example.com/app'); // 서버 주소 우선
  });

  test('minVersion 이상, latestVersion 미만이면 권장 업데이트', () async {
    repository.info = const AppVersionInfo(
      minVersion: '1.2.0',
      latestVersion: '1.4.0',
    );

    final cubit = await checkWith('1.2.0');
    final status = cubit.state;

    expect(status, isA<AppUpdateOptional>());
    // storeUrl 이 없으면 플랫폼 기본 주소 (테스트 환경은 Android)
    expect(
      (status as AppUpdateOptional).storeUrl,
      contains('id=com.example.test'),
    );
  });

  test('latestVersion 이상이면 업데이트 없음', () async {
    repository.info = const AppVersionInfo(
      minVersion: '1.2.0',
      latestVersion: '1.4.0',
    );

    final cubit = await checkWith('1.10.0'); // 문자열 비교였다면 1.4.0 보다 작다고 잘못 판단

    expect(cubit.state, isA<AppUpdateNone>());
  });

  test('"나중에" 를 누르면 진행하고, 같은 버전은 다시 묻지 않는다', () async {
    repository.info = const AppVersionInfo(
      minVersion: '1.0.0',
      latestVersion: '1.4.0',
    );

    final first = await checkWith('1.2.0');
    await first.skipOptionalUpdate();

    expect(first.state, isA<AppUpdateNone>());
    expect(
      await const FlutterSecureStorage().read(key: SKIPPED_UPDATE_VERSION_KEY),
      '1.4.0',
    );

    // 다음 실행 : 같은 최신 버전이면 묻지 않음
    final second = await checkWith('1.2.0');
    expect(second.state, isA<AppUpdateNone>());

    // 더 새 버전이 나오면 다시 안내
    repository.info = const AppVersionInfo(
      minVersion: '1.0.0',
      latestVersion: '1.5.0',
    );
    final third = await checkWith('1.2.0');
    expect(third.state, isA<AppUpdateOptional>());
  });

  test('"나중에" 로 넘긴 버전이라도 minVersion 보다 낮으면 강제 업데이트', () async {
    await const FlutterSecureStorage().write(
      key: SKIPPED_UPDATE_VERSION_KEY,
      value: '1.4.0',
    );
    repository.info = const AppVersionInfo(
      minVersion: '1.3.0',
      latestVersion: '1.4.0',
    );

    final cubit = await checkWith('1.2.0');

    expect(cubit.state, isA<AppUpdateRequired>());
  });

  test('버전 정보를 못 가져오면 사용자를 막지 않고 진행한다', () async {
    repository.error = Exception('network');

    final cubit = await checkWith('1.0.0');

    expect(cubit.state, isA<AppUpdateNone>());
  });

  test('서버 버전 형식이 잘못되어도 진행한다', () async {
    repository.info = const AppVersionInfo(
      minVersion: 'abc',
      latestVersion: '1.0.0',
    );

    final cubit = await checkWith('1.0.0');

    expect(cubit.state, isA<AppUpdateNone>());
  });
}
