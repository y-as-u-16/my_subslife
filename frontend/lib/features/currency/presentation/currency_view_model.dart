import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/presentation/view_model.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

/// 合計の通貨と為替レート。いくつもの画面で使うので、アプリの根元に 1 つだけ置く。
class CurrencyViewModel extends ViewModel {
  CurrencyViewModel({required CurrencyRepository repository})
    : _repository = repository {
    listenTo(repository.changes);
  }

  final CurrencyRepository _repository;

  Currency get totalCurrency => _repository.totalCurrency;

  /// 一度も取れていなければ null。
  ExchangeRates? get rates => _repository.rates;

  /// 保存できなければ、通貨を変えずに例外を投げる。
  Future<void> select(Currency currency) =>
      _repository.setTotalCurrency(currency);
}
