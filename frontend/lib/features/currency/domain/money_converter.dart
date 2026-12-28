import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

/// 1 つの通貨にそろえた合計。
class MoneyTotal {
  const MoneyTotal(this.money, {this.missingCount = 0});

  final Money money;

  /// レートが分からず、[money] に入れられなかった件数。
  final int missingCount;
}

/// 金額を、合計の通貨 [currency] にそろえる。
class MoneyConverter {
  const MoneyConverter({required this.currency, this.rates});

  final Currency currency;

  /// 一度も取れていなければ null。
  final ExchangeRates? rates;

  /// レートが分からなければ null。
  Money? convert(Money money) {
    if (money.currency == currency) return money;
    final rate = rates?.rateOf(from: money.currency, to: currency);
    if (rate == null) return null;
    return Money(money.amount * rate, currency, isApproximate: true);
  }

  /// 元の金額に添える換算額。換算が要らないときと、できないときは null。
  Money? convertedOf(Money money) =>
      money.currency == currency ? null : convert(money);

  /// 換算できないものを 0 や 1:1 で足すと、合計が正しく見えてしまうので、件数で知らせる。
  MoneyTotal total(Iterable<Money> items) {
    final converted = items.map(convert).toList();
    final known = converted.nonNulls;
    return MoneyTotal(
      Money(
        known.fold(0, (sum, item) => sum + item.amount),
        currency,
        isApproximate: known.any((item) => item.isApproximate),
      ),
      missingCount: converted.length - known.length,
    );
  }
}
