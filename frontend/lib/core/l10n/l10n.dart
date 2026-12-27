import 'package:flutter/widgets.dart';
import 'package:subslife/core/l10n/generated/app_localizations.dart';

export 'package:subslife/core/l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  /// 今の表示言語の文言。言語が変わると、使った部品が描き直される。
  AppLocalizations get l10n => AppLocalizations.of(this);
}
