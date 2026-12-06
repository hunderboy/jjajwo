import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:jjajwo/common/const/data.dart';

/// 앱 테마 모드 (시스템 / 라이트 / 다크)
/// main.dart 에서 `BlocBuilder<ThemeModeCubit, ThemeMode>` 로 MaterialApp.themeMode 에 연결한다.
/// 변경 : `context.read<ThemeModeCubit>().setThemeMode(ThemeMode.dark);`
class ThemeModeCubit extends Cubit<ThemeMode> {
  final FlutterSecureStorage storage;

  ThemeModeCubit({required this.storage}) : super(ThemeMode.system) {
    _load();
  }

  /// 저장된 테마 모드 불러오기 (없으면 시스템 설정을 따른다)
  Future<void> _load() async {
    final saved = await storage.read(key: THEME_MODE_KEY);
    if (isClosed) return;
    final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
    if (mode != null) emit(mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await storage.write(key: THEME_MODE_KEY, value: mode.name);
  }
}
