import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/repository/repository_snapshot.dart';
import 'package:subslife/features/calendar/presentation/calendar_event.dart';
import 'package:subslife/features/calendar/presentation/calendar_view_model.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';

import '../../../support/fake_repositories.dart';
import '../../../support/samples.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  late FakeExpenseRepository expenses;
  late DateTime now;

  CalendarViewModel create() => CalendarViewModel(
    subscriptions: subscriptions,
    expenses: expenses,
    clock: () => now,
  );

  setUp(() {
    subscriptions = FakeSubscriptionRepository();
    expenses = FakeExpenseRepository();
    now = DateTime(2025, 1, 15, 9);
    subscriptions.emit(
      items: [
        subscription(
          startDate: DateTime(2024, 10, 15),
          nextBillingDate: DateTime(2025, 1, 15),
        ),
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
    final [billing, record] = create().eventsOn(DateTime(2025, 1, 15));

    expect(billing, isA<SubscriptionEvent>());
    expect(billing.amount, 1490);
    expect(billing.categoryName, 'エンタメ');
    expect(billing.date, DateTime(2025, 1, 15));
    expect(record, isA<ExpenseEvent>());
    expect(record.amount, 1200);
    expect(record.categoryName, '食費');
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

    viewModel.showMonth(CalendarViewModel.lastDay);
    expect(viewModel.canShowPreviousMonth, isTrue);
    expect(viewModel.canShowNextMonth, isFalse);
  });

  test('読み込みに失敗すると知らせ、やり直すと両方を読み直す', () {
    final viewModel = create();
    expect(viewModel.isLoadFailed, isFalse);

    expenses.emit(
      failure: const RepositoryFailure(RepositoryOperation.load, '読めない'),
    );
    expect(viewModel.isLoadFailed, isTrue);

    viewModel.retry();
    expect(subscriptions.loadCount, 1);
    expect(expenses.loadCount, 1);
  });

  test('データが変わっても、選んだ日の一覧は選び直すまで変わらない', () {
    final viewModel = create();

    expenses.emit();

    expect(viewModel.selectedEvents, hasLength(2));
    expect(viewModel.eventsOn(now), hasLength(1));
  });

  test('今月の件数と金額は、今月に請求されるサブスクと支出を足す', () {
    subscriptions.emit(
      items: [
        subscription(price: 1000, nextBillingDate: DateTime(2025, 1, 20)),
        subscription(id: 'next', nextBillingDate: DateTime(2025, 2, 20)),
        // 1 日 0 時ちょうどが外れるのは組み替え前からの動き。
        subscription(id: 'first', nextBillingDate: DateTime(2025)),
      ],
    );
    final viewModel = create();

    expect(viewModel.monthlyPaymentCount, 2);
    expect(viewModel.monthlyPaymentTotal, 2200);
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
  });
}
