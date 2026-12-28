import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/time/clock.dart';
import 'package:subslife/core/time/date_only.dart';
import 'package:subslife/features/currency/data/exchange_rates_mapper.dart';
import 'package:subslife/features/currency/domain/currency_repository.dart';
import 'package:subslife/features/currency/domain/exchange_rates.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  CurrencyRepositoryImpl({
    required Future<ExchangeRates> Function() fetchRates,
    required Clock clock,
  }) : _fetchRates = fetchRates,
       _clock = clock;

  // 既存の利用者の設定を読むため、キーは変えられない。
  static const _currencyKey = 'total_currency';
  static const _ratesKey = 'exchange_rates';

  /// 取れなかったあと、画面の操作のたびに取りに行かないように空ける時間。
  static const _retryInterval = Duration(minutes: 1);

  final Future<ExchangeRates> Function() _fetchRates;
  final Clock _clock;
  final _changes = StreamController<void>.broadcast(sync: true);

  Currency _totalCurrency = Currency.jpy;
  StoredRates? _stored;
  DateTime? _failedAt;
  bool _isRefreshing = false;

  @override
  Currency get totalCurrency => _totalCurrency;

  @override
  ExchangeRates? get rates => _stored?.rates;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _totalCurrency = Currency.fromCode(prefs.getString(_currencyKey));
      final stored = prefs.getString(_ratesKey);
      if (stored != null) _stored = storedRatesFromJson(jsonDecode(stored));
    } on Object catch (error) {
      debugPrint('通貨の設定の読み込みエラー: $error');
    }
    _changes.add(null);
  }

  @override
  Future<void> setTotalCurrency(Currency currency) async {
    final prefs = await SharedPreferences.getInstance();
    final isSaved = await prefs.setString(_currencyKey, currency.code);
    if (!isSaved) throw Exception('端末が通貨の保存を受け付けなかった');
    _totalCurrency = currency;
    _changes.add(null);
  }

  @override
  Future<void> refreshRates() async {
    if (_isRefreshing || _isFetchedToday || _isJustFailed) return;
    _isRefreshing = true;
    try {
      final stored = (rates: await _fetchRates(), fetchedAt: _clock());
      _stored = stored;
      _failedAt = null;
      _changes.add(null);
      await _save(stored);
    } on Object catch (error) {
      debugPrint('為替レートを取れませんでした: $error');
      _failedAt = _clock();
    } finally {
      _isRefreshing = false;
    }
  }

  bool get _isFetchedToday => _stored?.fetchedAt.isSameDate(_clock()) ?? false;

  bool get _isJustFailed {
    final failedAt = _failedAt;
    return failedAt != null &&
        _clock().difference(failedAt).abs() < _retryInterval;
  }

  /// 保存できなくても、起動している間は取れたレートを使う。
  Future<void> _save(StoredRates stored) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isSaved = await prefs.setString(
        _ratesKey,
        jsonEncode(storedRatesToJson(stored)),
      );
      if (!isSaved) debugPrint('端末が為替レートの保存を受け付けなかった');
    } on Object catch (error) {
      debugPrint('為替レートを保存できませんでした: $error');
    }
  }
}
