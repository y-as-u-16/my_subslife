import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/time/day_changes.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_event_style.dart';
import 'package:subslife/features/calendar/presentation/calendar_view_model.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/fake_rates.dart';
import '../../../support/fake_repositories.dart';
import '../../../support/localized_app.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  late FakeExpenseRepository expenses;
  late FakeCurrencyRepository currency;
  late DateTime now;
  late DayChanges dayChanges;

  CalendarViewModel create() => CalendarViewModel(
    subscriptions: subscriptions,
    expenses: expenses,
    currency: currency,
    clock: () => now,
    dayChanges: dayChanges,
  );

  setUp(() {
    subscriptions = FakeSubscriptionRepository();
    expenses = FakeExpenseRepository();
    currency = FakeCurrencyRepository();
    now = DateTime(2025, 1, 15, 9);
    dayChanges = DayChanges(() => now);
    subscriptions.emit(
      items: [
        subscription(startDate: DateTime(2024, 10, 15)),
        subscription(id: 'cancelled', status: SubscriptionStatus.cancelled),
      ],
    );
    expenses.emit(items: [expense(date: DateTime(2025, 1, 15, 12))]);
  });

  test('開くと今日を選び、その日の予定を出す', () {
    final viewModel = create();

    expect(viewModel.selectedDay, now);
    expect(viewModel.focusedDay, now);
    expect(viewModel.selectedEvents.map((event) => event.title), [
      'Netflix',
      'ランチ',
    ]);
  });

  test('予定は種類ごとに、名前・金額・カテゴリ・日付を持つ', () {
    final l10n = lookupAppLocalizations(japanese);
    final [billing, record] = create().eventsOn(DateTime(2025, 1, 15));

    expect(billing, isA<SubscriptionEvent>());
    expect(billing.amount, yen(1490));
    expect(billing.categoryLabel(l10n), 'エンタメ');
    expect(billing.date, DateTime(2025, 1, 15));
    expect(record, isA<ExpenseEvent>());
    expect(record.amount, yen(1200));
    expect(record.categoryLabel(l10n), '食費');
    expect(record.date, DateTime(2025, 1, 15, 12));
  });

  test('別の日を選ぶと予定が変わり、同じ日なら何もしない', () {
    final viewModel = create();
    var notifications = 0;
    viewModel
      ..addListener(() => notifications++)
      ..selectDay(DateTime(2025, 1, 15), focusedDay: DateTime(2025, 1, 15));
    expect(notifications, 0);

    viewModel.selectDay(
      DateTime(2025, 1, 16),
      focusedDay: DateTime(2025, 1, 16),
    );

    expect(notifications, 1);
    expect(viewModel.focusedDay, DateTime(2025, 1, 16));
    expect(viewModel.selectedEvents, isEmpty);
  });

  test('今日のボタンで、今日と今日の月に戻る', () {
    final viewModel = create()
      ..selectDay(DateTime(2025, 1, 16), focusedDay: DateTime(2025, 1, 16))
      ..showMonth(DateTime(2025, 6))
      ..selectToday();

    expect(viewModel.selectedDay, now);
    expect(viewModel.focusedDay, now);
    expect(viewModel.selectedEvents, hasLength(2));
  });

  test('月をめくると、選んだ日はそのままで見出しの月が変わる', () {
    final viewModel = create();
    var notifications = 0;
    viewModel
      ..addListener(() => notifications++)
      ..showMonth(DateTime(2025, 6));

    expect(viewModel.focusedDay, DateTime(2025, 6));
    expect(viewModel.selectedDay, now);
    expect(notifications, 1);
  });

  test('開ける範囲の端では、その先の月へ進めない', () {
    final viewModel = create()..showMonth(CalendarViewModel.firstDay);
    expect(viewModel.canShowPreviousMonth, isFalse);
    expect(viewModel.canShowNextMonth, isTrue);

    viewModel
      ..showNextMonth()
      ..showPreviousMonth();
    expect(viewModel.focusedDay, CalendarViewModel.firstDay);

    viewModel.showMonth(viewModel.lastDay);
    expect(viewModel.focusedDay, DateTime(2030, 12, 31));
    expect(viewModel.canShowPreviousMonth, isTrue);
    expect(viewModel.canShowNextMonth, isFalse);
  });

  test('日付が変わると、今日と今月の件数を新しくする', () {
    final viewModel = create();
    var notifications = 0;
    viewModel.addListener(() => notifications++);
    expect(viewModel.monthlyPaymentCount, 2);

    now = DateTime(2025, 2);
    dayChanges.check();

    expect(notifications, 1);
    expect(viewModel.today, now);
    expect(viewModel.monthlyPaymentCount, 1);
  });

  test('年が変わると、開ける範囲も先へ延びる', () {
    final viewModel = create();

    now = DateTime(2031);

    expect(viewModel.lastDay, DateTime(2036, 12, 31));
  });

  test('読み込みに失敗すると知らせ、やり直すと両方を読み直す', () {
    final viewModel = create();
    expect(viewModel.isLoadFailed, isFalse);

    expenses.emit(isLoadFailed: true);
    expect(viewModel.isLoadFailed, isTrue);

    viewModel.retry();
    expect(subscriptions.loadCount, 1);
    expect(expenses.loadCount, 1);
  });

  test('データが変わると、選んだ日の一覧も選び直さずに変わる', () {
    final viewModel = create();
    expect(viewModel.selectedEvents, hasLength(2));

    expenses.emit();

    expect(viewModel.selectedEvents.single.title, 'Netflix');
  });

  test('今月の件数と金額は、支払い済みも 1 日の分も含めて、日ごとの予定と合う', () {
    subscriptions.emit(
      items: [
        subscription(price: 1000, startDate: DateTime(2024, 10, 20)),
        subscription(id: 'paid', price: 100, startDate: DateTime(2024, 10, 3)),
        subscription(id: 'first', price: 10, startDate: DateTime(2024, 12)),
        subscription(
          id: 'weekly',
          price: 1,
          billingCycle: BillingCycle.custom,
          customCycleDays: 7,
          startDate: DateTime(2025),
        ),
        subscription(id: 'next', startDate: DateTime(2025, 2, 20)),
        subscription(id: 'cancelled', status: SubscriptionStatus.cancelled),
      ],
    );
    final viewModel = create();

    // 週ごとの分は 1・8・15・22・29 日の 5 回。最後の 1 件は支出。
    expect(viewModel.monthlyPaymentCount, 3 + 5 + 1);
    expect(viewModel.monthlyPaymentTotal.money, yen(1110 + 5 + 1200));
    expect([
      for (var day = 1; day <= 31; day++)
        ...viewModel.eventsOn(DateTime(2025, 1, day)),
    ], hasLength(viewModel.monthlyPaymentCount));
  });

  test('ドルの請求は、元の金額と換算額を持ち、合計には換算額が入る', () {
    subscriptions.emit(
      items: [
        subscription(
          price: 9.99,
          currency: Currency.usd,
          startDate: DateTime(2024, 10, 15),
        ),
      ],
    );
    final viewModel = create();
    expect(viewModel.selectedEvents.first.converted, isNull);
    expect(viewModel.monthlyPaymentTotal.money, yen(1200));
    expect(viewModel.monthlyPaymentTotal.missingCount, 1);

    currency.rates = yenRate(100);

    expect(viewModel.selectedEvents.first.amount, dollars(9.99));
    expect(
      viewModel.selectedEvents.first.converted,
      yen(999, isApproximate: true),
    );
    expect(
      viewModel.monthlyPaymentTotal.money,
      yen(1200 + 999, isApproximate: true),
    );
  });

  test('どちらかが読み込み中なら、読み込み中とする', () {
    final viewModel = create();
    expect(viewModel.isLoading, isFalse);

    subscriptions.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);

    subscriptions.emit();
    expenses.emit(isLoading: true);
    expect(viewModel.isLoading, isTrue);
  });

  test('どちらのデータが変わっても画面へ伝える', () {
    var notifications = 0;
    create().addListener(() => notifications++);

    subscriptions.emit();
    expect(notifications, 1);
    expenses.emit();
    expect(notifications, 2);
    currency.receive(yenRate(160));
    expect(notifications, 3);
  });
}
