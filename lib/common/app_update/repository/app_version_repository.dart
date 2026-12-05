import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';

import 'package:jjajwo/common/app_update/model/app_version_info.dart';
import 'package:jjajwo/common/const/data.dart';
import 'package:jjajwo/common/dio/dio.dart';

part 'app_version_repository.g.dart';

/// 버전 정보를 가져오는 곳
/// 서버 API 대신 Firebase Remote Config 를 쓰려면 이 인터페이스를 구현해서 Provider 만 바꾼다.
///
/// ```dart
/// class RemoteConfigAppVersionRepository implements IAppVersionRepository {
///   @override
///   Future<AppVersionInfo> fetchVersionInfo(String platform) async {
///     final config = FirebaseRemoteConfig.instance;
///     await config.fetchAndActivate();
///     return AppVersionInfo(
///       minVersion: config.getString('${platform}_min_version'),
///       latestVersion: config.getString('${platform}_latest_version'),
///     );
///   }
/// }
/// ```
abstract interface class IAppVersionRepository {
  /// [platform] : 'android' / 'ios'
  Future<AppVersionInfo> fetchVersionInfo(String platform);
}

final appVersionRepositoryProvider = Provider<IAppVersionRepository>((ref) {
  return AppVersionRepository(ref.watch(dioProvider), baseUrl: serverIP);
});

/// 서버 API 로 버전 정보를 가져오는 Repository
/// TODO: 서버 스펙에 맞게 경로 / 파라미터 / 응답 형식 수정
@RestApi()
abstract class AppVersionRepository implements IAppVersionRepository {
  factory AppVersionRepository(Dio dio, {String? baseUrl}) = _AppVersionRepository;

  @override
  @GET('/app/version')
  Future<AppVersionInfo> fetchVersionInfo(@Query('platform') String platform);
}
