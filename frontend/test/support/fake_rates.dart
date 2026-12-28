import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/data/frankfurter_service.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

ExchangeRates yenRate(double yen, {DateTime? date}) => ExchangeRates(
  perDollar: {Currency.jpy: yen},
  date: date ?? DateTime(2025, 6, 17),
);

/// [rates] を入れるまでは、圏外と同じで取れない。
class FakeFrankfurter implements FrankfurterService {
  FakeFrankfurter([this.rates]);

  ExchangeRates? rates;
  int fetchCount = 0;

  @override
  String get origin => '';

  @override
  Duration get timeout => Duration.zero;

  @override
  Future<ExchangeRates> fetch() async {
    fetchCount++;
    return rates ?? (throw Exception('圏外'));
  }
}
