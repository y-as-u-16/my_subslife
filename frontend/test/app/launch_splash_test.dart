import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/app/launch_mark.dart';
import 'package:subslife/app/launch_splash.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/theme/app_theme.dart';

void main() {
  const hold = Duration(milliseconds: 350);
  const halfFade = Duration(milliseconds: 150);
  const frame = Duration(milliseconds: 16);
  final mark = find.byType(LaunchMark);

  Future<void> launch(WidgetTester tester, {VoidCallback? onTap}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LaunchSplash(
            hold: hold,
            child: Center(
              child: TextButton(
                onPressed: onTap ?? () {},
                child: const Text('最初の画面'),
              ),
            ),
          ),
        ),
      );

  double opacity(WidgetTester tester) => tester
      .widget<Opacity>(find.ancestor(of: mark, matching: find.byType(Opacity)))
      .opacity;

  test('準備にかかった時間の分だけ、見せる時間を短くする', () {
    expect(LaunchSplash.holdAfter(Duration.zero), hold);
    expect(
      LaunchSplash.holdAfter(const Duration(milliseconds: 100)),
      const Duration(milliseconds: 250),
    );
    expect(LaunchSplash.holdAfter(const Duration(seconds: 3)), Duration.zero);
  });

  testWidgets('マークを見せてから、薄くして消す', (tester) async {
    await launch(tester);
    await tester.pump(hold);
    expect(opacity(tester), 1);
    final ground = tester.widget<ColoredBox>(
      find.ancestor(of: mark, matching: find.byType(ColoredBox)).first,
    );
    expect(ground.color, AppColors.light.background);

    await tester.pump(halfFade);
    expect(opacity(tester), closeTo(0.5, 0.01));

    await tester.pump(halfFade + frame);
    expect(mark, findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('視差効果を減らす設定では、薄くせずに切り替える', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await launch(tester);
    await tester.pump(hold);
    expect(opacity(tester), 1);

    await tester.pump(frame);
    expect(mark, findsNothing);
  });

  testWidgets('マークが出ている間も、下の画面を操作できる', (tester) async {
    var taps = 0;
    await launch(tester, onTap: () => taps++);

    await tester.tap(find.text('最初の画面'));

    expect(taps, 1);
    await tester.pumpAndSettle();
  });
}
