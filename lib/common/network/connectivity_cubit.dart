import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 네트워크 연결 상태 (true : 연결됨 / false : 끊김)
///
/// Wi-Fi / 모바일 데이터 같은 "연결 수단"이 있는지만 확인한다.
/// (Wi-Fi 에 붙어 있지만 실제 인터넷이 안 되는 경우는 감지하지 못하므로,
///  그런 경우는 API 요청 실패 시 NetworkException 으로 처리된다.)
///
/// 연결 상태를 아직 모르거나 확인에 실패하면 연결된 것으로 본다. (오프라인 배너 오탐 방지, 자동 재시도 없음)
///   `final isOnline = context.watch<ConnectivityCubit>().state;`
class ConnectivityCubit extends Cubit<bool> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  ConnectivityCubit({Connectivity? connectivity}) : super(true) {
    _start(connectivity ?? Connectivity());
  }

  Future<void> _start(Connectivity connectivity) async {
    _subscription = connectivity.onConnectivityChanged.listen(
      (results) => _update(results),
      onError: (_) {}, // 확인 실패 → 현재 값 유지
    );

    try {
      _update(await connectivity.checkConnectivity());
    } catch (_) {
      // 확인 실패 → 연결된 것으로 본다
    }
  }

  void _update(List<ConnectivityResult> results) {
    if (isClosed) return;
    emit(results.any((result) => result != ConnectivityResult.none));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
