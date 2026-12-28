import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';
import 'package:subslife/features/currency/domain/money_converter.dart';

/// 合計の通貨と、最後に取れた為替レートの正本。
abstract interface class CurrencyRepository {
  /// 合計・予算・支出の通貨。
  Currency get totalCurrency;

  /// 一度も取れていなければ null。
  ExchangeRates? get rates;

  Stream<void> get changes;

  /// 端末から読み込む。読み込めないときは、円とレートなしで動き続ける。
  Future<void> load();

  /// 保存できたときだけ [totalCurrency] を変える。失敗には [Exception] を投げる。
  Future<void> setTotalCurrency(Currency currency);

  /// 今日まだ取れていなければ、新しいレートを取る。
  ///
  /// 取れなくても例外は投げず、前回のレートを残す。
  Future<void> refreshRates();
}

extension CurrencyConversion on CurrencyRepository {
  MoneyConverter get converter =>
      MoneyConverter(currency: totalCurrency, rates: rates);
}
