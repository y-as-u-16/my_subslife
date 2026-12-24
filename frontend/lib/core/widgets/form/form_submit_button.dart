import 'package:flutter/material.dart';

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
        ? const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              semanticsLabel: '保存中',
            ),
          )
        : Text(isEditing ? '更新する' : '追加する'),
  );
}
