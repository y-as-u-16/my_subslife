import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

class FormSubmitButton extends StatelessWidget {
  const FormSubmitButton({
    required this.isEditing,
    required this.isSaving,
    required this.onPressed,
    super.key,
  });

  final bool isEditing;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isSaving ? null : onPressed,
    child: isSaving
        ? SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              semanticsLabel: context.l10n.commonSaving,
            ),
          )
        : Text(isEditing ? context.l10n.commonUpdate : context.l10n.commonAdd),
  );
}
