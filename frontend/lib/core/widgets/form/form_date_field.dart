import 'package:flutter/material.dart';

/// 入力欄と同じ見た目で、押すと日付の選択を開く。
class FormDateField extends StatelessWidget {
  const FormDateField({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.chevron_right_rounded),
        ),
        child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      ),
    ),
  );
}
