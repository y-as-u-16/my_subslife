import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/features/currency/data/frankfurter_service.dart';

void main() {
  late HttpServer server;
  final requests = <HttpRequest>[];

  /// 端末の中に立てたサーバーに、決まった応答を返させる。
  Future<FrankfurterService> respond(
    void Function(HttpResponse response) write,
  ) async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    requests.clear();
    server.listen((request) {
      requests.add(request);
      write(request.response);
    });
    return FrankfurterService(
      origin: 'http://127.0.0.1:${server.port}',
      timeout: const Duration(milliseconds: 500),
    );
  }

  test('本番の配信元は、HTTPS の Frankfurter', () {
    expect(const FrankfurterService().origin, 'https://api.frankfurter.dev');
  });

  test('通貨の名前だけを送り、レートを受け取る', () async {
    final service = await respond((response) {
      response.write(
        '[{"date":"2026-12-28","base":"USD","quote":"JPY","rate":161.99}]',
      );
      unawaited(response.close());
    });

    final rates = await service.fetch();

    expect(rates.perDollar, {Currency.jpy: 161.99});
    expect(requests.single.method, 'GET');
    expect(requests.single.uri.toString(), '/v2/rates?base=USD&quotes=JPY');
  });

  test('エラーの応答・壊れた応答・大きすぎる応答では失敗する', () async {
    final responses = <void Function(HttpResponse)>[
      (response) => response.statusCode = 500,
      (response) => response.write('<html>'),
      (response) => response.write('[]'),
      (response) => response.write(' ' * 100000),
    ];
    for (final write in responses) {
      final service = await respond((response) {
        write(response);
        unawaited(response.close());
      });
      await expectLater(service.fetch(), throwsException);
    }
  });

  test('応答が返らなければ、待ち続けずに失敗する', () async {
    final service = await respond((_) {});

    await expectLater(service.fetch(), throwsA(isA<TimeoutException>()));
  });
}
