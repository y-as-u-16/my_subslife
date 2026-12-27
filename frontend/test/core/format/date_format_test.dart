import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';

import '../../support/localized_app.dart';

void main() {
  final date = DateTime(2025, 6, 8, 18, 5);
  final ja = lookupAppLocalizations(japanese);
  final en = lookupAppLocalizations(english);

  setUpAll(() async {
    await initializeDateFormatting('ja');
    await initializeDateFormatting('en');
  });

  // 時刻の AM/PM の前には、普通の空白ではなく幅の狭い空白が入る。
  String time(AppLocalizations l10n, {required bool is24HourDevice}) => l10n
      .dateTimeLabel(date, is24HourDevice: is24HourDevice)
      .replaceAll('\u202f', ' ');

  test('日本語の日付は、これまでと同じ形', () {
    expect(ja.monthLabel(date), '6月');
    expect(ja.shortMonthLabel(date), '6月');
    expect(ja.yearMonthLabel(date), '2025年6月');
    expect(ja.dateLabel(date), '2025年6月8日');
    expect(ja.weekdayDateLabel(date), '6月8日(日)');
    expect(time(ja, is24HourDevice: false), '2025年6月8日 18:05');
  });

  test('英語の日付は、英語の並びになる', () {
    expect(en.monthLabel(date), 'June');
    expect(en.shortMonthLabel(date), 'Jun');
    expect(en.yearMonthLabel(date), 'June 2025');
    expect(en.dateLabel(date), 'Jun 8, 2025');
    expect(en.weekdayDateLabel(date), 'Sun, Jun 8');
  });

  test('英語の時刻は、端末の 24 時間表示に従う', () {
    expect(time(en, is24HourDevice: false), 'Jun 8, 2025 6:05 PM');
    expect(time(en, is24HourDevice: true), 'Jun 8, 2025 18:05');
  });
}
