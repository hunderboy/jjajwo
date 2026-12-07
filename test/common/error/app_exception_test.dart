import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/common/error/app_exception.dart';
import 'package:jjajwo/l10n/gen/app_localizations_ko.dart';

DioException _badResponse(int status, [Object? data]) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

DioException _dioOf(DioExceptionType type, [Object? error]) => DioException(
  requestOptions: RequestOptions(path: '/test'),
  type: type,
  error: error,
);

void main() {
  final l10n = AppLocalizationsKo();

  group('AppException.from : DioException 변환', () {
    test('타임아웃 → RequestTimeoutException', () {
      expect(
        AppException.from(_dioOf(DioExceptionType.connectionTimeout)),
        isA<RequestTimeoutException>(),
      );
      expect(
        AppException.from(_dioOf(DioExceptionType.receiveTimeout)),
        isA<RequestTimeoutException>(),
      );
    });

    test('연결 실패 / SocketException → NetworkException', () {
      expect(
        AppException.from(_dioOf(DioExceptionType.connectionError)),
        isA<NetworkException>(),
      );
      expect(
        AppException.from(
          _dioOf(DioExceptionType.unknown, const SocketException('fail')),
        ),
        isA<NetworkException>(),
      );
      expect(
        AppException.from(const SocketException('fail')),
        isA<NetworkException>(),
      );
    });

    test('취소 → CancelledException', () {
      expect(
        AppException.from(_dioOf(DioExceptionType.cancel)),
        isA<CancelledException>(),
      );
    });

    test('인터셉터가 담아 보낸 AppException 은 그대로 꺼낸다', () {
      final e = _dioOf(DioExceptionType.cancel, const UnauthorizedException());
      expect(AppException.from(e), isA<UnauthorizedException>());
    });

    test('상태 코드별 변환', () {
      expect(AppException.from(_badResponse(400)), isA<BadRequestException>());
      expect(
        AppException.from(_badResponse(401)),
        isA<UnauthorizedException>(),
      );
      expect(AppException.from(_badResponse(403)), isA<ForbiddenException>());
      expect(AppException.from(_badResponse(404)), isA<NotFoundException>());
      expect(AppException.from(_badResponse(409)), isA<BadRequestException>());
      expect(AppException.from(_badResponse(503)), isA<ServerException>());
    });

    test('그 밖의 에러 → UnknownException', () {
      expect(
        AppException.from(const FormatException()),
        isA<UnknownException>(),
      );
    });
  });

  group('message : 화면에 보여줄 문구', () {
    test('400대 요청 오류는 서버 메세지를 우선 보여준다', () {
      final e = AppException.from(
        _badResponse(409, {'message': '이미 사용 중인 닉네임입니다.'}),
      );
      expect(e.serverMessage, '이미 사용 중인 닉네임입니다.');
      expect(e.message(l10n), '이미 사용 중인 닉네임입니다.');
    });

    test('서버 메세지가 없으면 공통 문구를 보여준다', () {
      expect(
        AppException.from(_badResponse(400)).message(l10n),
        l10n.errorBadRequest,
      );
    });

    test('500대 오류는 서버 메세지가 있어도 공통 문구를 보여준다', () {
      final e = AppException.from(
        _badResponse(500, {'message': 'NullPointerException at ...'}),
      );
      expect(e.message(l10n), l10n.errorServer);
    });

    test('네트워크 오류 문구', () {
      expect(const NetworkException().message(l10n), l10n.errorNetwork);
    });
  });
}
