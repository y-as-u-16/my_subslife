import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_warning_field.dart';

import '../../../../support/localized_app.dart';

void main() {
  // iOS で読み上げの要素が消える不具合は、テストでは再現しない。原因だった重ね先の広さを見る。
  testWidgets('スライダーの吹き出しを、画面全体に重ねない', (tester) async {
    await tester.pumpWidget(
      LocalizedApp(
        home: Scaffold(
          body: ListView(
            children: [
              BudgetWarningField(
                threshold: 0.8,
                onChanged: (_) {},
                onDecided: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    final overlay = Overlay.of(tester.element(find.byType(Slider)));
    final overlaySize = (overlay.context.findRenderObject()! as RenderBox).size;
    expect(overlaySize, tester.getSize(find.byType(Slider)));
  });
}
