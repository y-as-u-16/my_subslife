import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/data/currency_repository_impl.dart';

import '../../../support/fake_rates.dart';

void main() {
  late DateTime now;
  late FakeFrankfurter server;

  CurrencyRepositoryImpl create() =>
      CurrencyRepositoryImpl(fetchRates: server.fetch, clock: () => now);

  double? yenOf(CurrencyRepositoryImpl repository) =>
      repository.rates?.perDollar[Currency.jpy];

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2025, 6, 18, 10);
    server = FakeFrankfurter(yenRate(160));
  });

  test('何も保存していなければ、円とレートなしで始まる', () async {
    final repository = create();
    await repository.load();

    expect(repository.totalCurrency, Currency.jpy);
    expect(repository.rates, isNull);
  });

  test('選んだ通貨と取れたレートは、起動し直しても残る', () async {
    final repository = create();
    await repository.setTotalCurrency(Currency.usd);
    await repository.refreshRates();

    final reopened = create();
    await reopened.load();

    expect(reopened.totalCurrency, Currency.usd);
    expect(yenOf(reopened), 160);
    expect(reopened.rates?.date, DateTime(2025, 6, 17));
  });

  test('取りに行くのは 1 日 1 回までで、起動し直しても数える', () async {
    await create().refreshRates();
    final reopened = create();
    await reopened.load();
    now = DateTime(2025, 6, 18, 23, 59);
    await reopened.refreshRates();
    expect(server.fetchCount, 1);

    now = DateTime(2025, 6, 19);
    server.rates = yenRate(150);
    await reopened.refreshRates();
    expect(server.fetchCount, 2);
    expect(yenOf(reopened), 150);
  });

  test('同時に頼まれても、1 回だけ取りに行く', () async {
    final repository = create();
    await Future.wait([repository.refreshRates(), repository.refreshRates()]);

    expect(server.fetchCount, 1);
  });

  test('取れなければ前回のレートを残し、少し空けてからやり直す', () async {
    final repository = create();
    await repository.refreshRates();
    now = DateTime(2025, 6, 19, 10);
    server.rates = null;

    await repository.refreshRates();
    expect(yenOf(repository), 160);

    server.rates = yenRate(150);
    await repository.refreshRates();
    expect(server.fetchCount, 2);

    now = now.add(const Duration(minutes: 1));
    await repository.refreshRates();
    expect(yenOf(repository), 150);
  });

  test('取れたときだけ、画面へ伝える', () async {
    final repository = create();
    var changes = 0;
    repository.changes.listen((_) => changes++);

    server.rates = null;
    await repository.refreshRates();
    expect(changes, 0);

    now = now.add(const Duration(minutes: 1));
    server.rates = yenRate(160);
    await repository.refreshRates();
    expect(changes, 1);
  });

  test('保存したレートが壊れていても、選んだ通貨は読む', () async {
    for (final broken in ['{', '{}', '{"date":1}']) {
      SharedPreferences.setMockInitialValues({
        'total_currency': 'USD',
        'exchange_rates': broken,
      });
      final repository = create();
      await repository.load();

      expect(repository.totalCurrency, Currency.usd, reason: broken);
      expect(repository.rates, isNull, reason: broken);
    }
  });
}
