import 'package:flutter/material.dart';

import 'package:jjajwo/common/const/colors.dart';
import 'package:jjajwo/common/error/app_exception.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

enum SnackBarType { positive, negative, info }

/// 공통 SnackBar
/// showCustomSnackBar(context, '메세지', SnackBarType.positive);
void showCustomSnackBar(
  BuildContext context,
  String message, [
  SnackBarType type = SnackBarType.info,
]) {
  final Color backgroundColor = switch (type) {
    SnackBarType.positive => AppColor.Primary,
    SnackBarType.negative => context.colors.danger,
    SnackBarType.info => context.colors.snackBarInfo,
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

/// 에러 SnackBar
/// 어떤 에러든 AppException 으로 변환해 종류별 공통 문구로 보여준다.
/// 요청 취소(CancelledException)는 사용자가 의도한 경우가 많으므로 보여주지 않는다.
///
///   try { await repository.createPost(body); }
///   catch (e) { if (context.mounted) showErrorSnackBar(context, e); }
void showErrorSnackBar(BuildContext context, Object error) {
  final exception = AppException.from(error);
  if (exception is CancelledException) return;

  showCustomSnackBar(
    context,
    exception.message(context.l10n),
    SnackBarType.negative,
  );
}
