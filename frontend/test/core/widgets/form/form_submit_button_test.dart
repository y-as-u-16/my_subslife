import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';

import '../../../support/localized_app.dart';

void main() {
  testWidgets('保存中は押しても反応せず、二重に保存しない', (tester) async {
    var pressed = 0;
    Future<void> show({required bool isSaving}) => tester.pumpWidget(
      LocalizedApp(
        home: FormSubmitButton(
          isEditing: false,
          isSaving: isSaving,
          onPressed: () => pressed++,
        ),
      ),
    );

    await show(isSaving: false);
    await tester.tap(find.byType(FormSubmitButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(pressed, 1);

    await show(isSaving: true);
    await tester.tap(find.byType(FormSubmitButton), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(pressed, 1);
  });
}
