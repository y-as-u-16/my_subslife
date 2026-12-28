import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:subslife/features/currency/data/exchange_rates_mapper.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

/// 無料の Frankfurter（https://frankfurter.dev）から、参考の為替レートを取る。
///
/// 送るのは通貨の名前だけで、利用者の金額やサブスクの名前は送らない。
class FrankfurterService {
  const FrankfurterService({
    this.origin = 'https://api.frankfurter.dev',
    this.timeout = const Duration(seconds: 15),
  });

  final String origin;

  /// つながるまでと、読み終わるまでの両方を合わせた上限。
  final Duration timeout;

  static const _maxBytes = 64 * 1024;

  /// 取れないときと、応答がおかしいときは [Exception] を投げる。
  Future<ExchangeRates> fetch() async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final body = await _read(client).timeout(timeout);
      return exchangeRatesFromResponse(jsonDecode(body));
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _read(HttpClient client) async {
    final uri = Uri.parse('$origin/v2/rates').replace(
      queryParameters: {
        'base': ExchangeRates.base.code,
        'quotes': exchangeQuotes.map((currency) => currency.code).join(','),
      },
    );
    final response = await (await client.getUrl(uri)).close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('レートを取れない: ${response.statusCode}', uri: uri);
    }
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
      if (bytes.length > _maxBytes) {
        throw HttpException('応答が大きすぎる', uri: uri);
      }
    }
    return utf8.decode(bytes);
  }
}
