import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/app_update/model/app_version.dart';
import 'package:jjajwo/common/app_update/cubit/app_update_cubit.dart';
import 'package:jjajwo/common/const/data.dart';

void main() {
  group('AppVersion.parse', () {
    test('major.minor.patch 를 읽는다', () {
      expect(AppVersion.parse('1.2.3'), const AppVersion(1, 2, 3));
    });

    test('빠진 자리는 0 으로 채운다', () {
      expect(AppVersion.parse('2'), const AppVersion(2, 0, 0));
      expect(AppVersion.parse('1.4'), const AppVersion(1, 4, 0));
    });

    test('빌드 번호(+)와 pre-release(-)는 무시한다', () {
      expect(AppVersion.parse('1.2.3+45'), const AppVersion(1, 2, 3));
      expect(AppVersion.parse('1.2.3-beta'), const AppVersion(1, 2, 3));
    });

    test('잘못된 형식이면 FormatException', () {
      for (final value in ['', 'abc', '1.x.0', '1.2.3.4', '-1.0.0']) {
        expect(
          () => AppVersion.parse(value),
          throwsFormatException,
          reason: value,
        );
      }
    });
  });

  group('AppVersion 비교', () {
    test('자리별로 숫자 크기를 비교한다 (문자열 비교와 다름)', () {
      expect(AppVersion.parse('1.10.0') > AppVersion.parse('1.9.0'), isTrue);
      expect(AppVersion.parse('2.0.0') > AppVersion.parse('1.99.99'), isTrue);
      expect(AppVersion.parse('1.0.1') < AppVersion.parse('1.0.2'), isTrue);
    });

    test('같은 버전은 같다고 본다', () {
      expect(AppVersion.parse('1.2') == AppVersion.parse('1.2.0+7'), isTrue);
      expect(AppVersion.parse('1.2.0') <= AppVersion.parse('1.2'), isTrue);
      expect(AppVersion.parse('1.2.0') >= AppVersion.parse('1.2'), isTrue);
    });
  });

  group('defaultStoreUrl', () {
    test('Android 는 패키지 이름으로 플레이스토어 주소를 만든다', () {
      expect(
        defaultStoreUrl(TargetPlatform.android, 'com.example.app'),
        'https://play.google.com/store/apps/details?id=com.example.app',
      );
    });

    test('iOS 는 appStoreId 로 앱스토어 주소를 만든다', () {
      expect(
        defaultStoreUrl(TargetPlatform.iOS, 'com.example.app'),
        'https://apps.apple.com/app/id$appStoreId',
      );
    });
  });
}
