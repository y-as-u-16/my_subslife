import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/form/form_app_bar.dart';

/// 追加・編集フォームの土台。入力欄の外を押すとキーボードを閉じる。
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    required this.formKey,
    required this.title,
    required this.children,
    this.onDelete,
    super.key,
  });

  final GlobalKey<FormState> formKey;
  final String title;
  final VoidCallback? onDelete;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => FocusScope.of(context).unfocus(),
    behavior: HitTestBehavior.opaque,
    child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: FormAppBar(title: title, onDelete: onDelete),
      body: Form(
        key: formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: children),
      ),
    ),
  );
}
