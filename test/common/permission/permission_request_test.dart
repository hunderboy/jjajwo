import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/permission/app_permission.dart';
import 'package:jjajwo/common/permission/permission_request.dart';
import 'package:jjajwo/common/permission/permission_service.dart';
import 'package:jjajwo/common/theme/app_theme.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// OS 팝업 없이 권한 상태와 요청 결과를 정할 수 있는 가짜 서비스
class FakePermissionService implements PermissionService {
  PermissionStatus currentStatus;
  PermissionStatus requestResult;
  int requestCalls = 0;
  int openSettingsCalls = 0;

  FakePermissionService({
    required this.currentStatus,
    this.requestResult = PermissionStatus.granted,
  });

  @override
  Future<PermissionStatus> status(Permission permission) async => currentStatus;

  @override
  Future<PermissionStatus> request(Permission permission) async {
    requestCalls++;
    currentStatus = requestResult;
    return requestResult;
  }

  @override
  Future<bool> openSettings() async {
    openSettingsCalls++;
    return true;
  }
}

void main() {
  late FakePermissionService service;
  bool? result;

  /// 버튼을 누르면 requestAppPermission 을 실행하는 화면
  Future<void> pumpAndRequest(WidgetTester tester, {String? rationale}) async {
    result = null;
    await getIt.reset();
    getIt.registerSingleton<PermissionService>(service);
    addTearDown(getIt.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await requestAppPermission(
                  context,
                  AppPermission.camera,
                  rationale: rationale,
                );
              },
              child: const Text('request'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('request'));
    await tester.pumpAndSettle();
  }

  testWidgets('이미 허용됐으면 다이얼로그 / 요청 없이 true', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.granted);

    await pumpAndRequest(tester, rationale: '이유');

    expect(result, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(service.requestCalls, 0);
  });

  testWidgets('일부 허용(limited)도 허용으로 본다', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.limited);

    await pumpAndRequest(tester);

    expect(result, isTrue);
  });

  testWidgets('아직 안 물어봤으면 OS 팝업으로 요청하고 결과를 돌려준다', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.denied);

    await pumpAndRequest(tester);

    expect(result, isTrue);
    expect(service.requestCalls, 1);
  });

  testWidgets('설명(rationale)이 있으면 OS 팝업 전에 설명 다이얼로그를 띄운다', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.denied);

    await pumpAndRequest(tester, rationale: '사진을 찍으려면 필요해요.');

    expect(find.text('카메라 권한이 필요해요'), findsOneWidget);
    expect(find.text('사진을 찍으려면 필요해요.'), findsOneWidget);
    expect(service.requestCalls, 0);

    await tester.tap(find.text('계속'));
    await tester.pumpAndSettle();

    expect(service.requestCalls, 1);
    expect(result, isTrue);
  });

  testWidgets('설명 다이얼로그에서 취소하면 요청하지 않고 false', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.denied);

    await pumpAndRequest(tester, rationale: '이유');
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(service.requestCalls, 0);
    expect(result, isFalse);
  });

  testWidgets('OS 팝업에서 거부(denied)하면 다이얼로그 없이 false', (tester) async {
    service = FakePermissionService(
      currentStatus: PermissionStatus.denied,
      requestResult: PermissionStatus.denied,
    );

    await pumpAndRequest(tester);

    expect(result, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('요청 결과가 permanentlyDenied 면 설정 다이얼로그를 띄운다 (Android "다시 묻지 않음")', (
    tester,
  ) async {
    service = FakePermissionService(
      currentStatus: PermissionStatus.denied,
      requestResult: PermissionStatus.permanentlyDenied,
    );

    await pumpAndRequest(tester);

    expect(find.text('카메라 권한이 꺼져 있어요'), findsOneWidget);

    await tester.tap(find.text('설정으로 이동'));
    await tester.pumpAndSettle();

    expect(service.openSettingsCalls, 1);
    expect(result, isFalse);
  });

  testWidgets('설정에서 꺼져 있으면 설정 다이얼로그를 띄우고, 이동을 누르면 설정 화면을 연다', (tester) async {
    service = FakePermissionService(
      currentStatus: PermissionStatus.permanentlyDenied,
    );

    await pumpAndRequest(tester);

    expect(find.text('카메라 권한이 꺼져 있어요'), findsOneWidget);
    expect(service.requestCalls, 0); // OS 팝업은 다시 띄울 수 없음

    await tester.tap(find.text('설정으로 이동'));
    await tester.pumpAndSettle();

    expect(service.openSettingsCalls, 1);
    expect(result, isFalse);
  });

  testWidgets('설정 다이얼로그에서 취소하면 설정 화면을 열지 않는다', (tester) async {
    service = FakePermissionService(
      currentStatus: PermissionStatus.permanentlyDenied,
    );

    await pumpAndRequest(tester);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    expect(service.openSettingsCalls, 0);
    expect(result, isFalse);
  });

  testWidgets('기기에서 제한(restricted)되면 다이얼로그 없이 false', (tester) async {
    service = FakePermissionService(currentStatus: PermissionStatus.restricted);

    await pumpAndRequest(tester);

    expect(result, isFalse);
    expect(find.byType(AlertDialog), findsNothing);
    expect(service.requestCalls, 0);
  });
}
