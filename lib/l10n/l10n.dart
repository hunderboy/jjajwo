import 'package:flutter/widgets.dart';

import 'package:jjajwo/l10n/gen/app_localizations.dart';

export 'package:jjajwo/l10n/gen/app_localizations.dart';

/// 다국어 문자열 접근 : context.l10n.tabHome
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
