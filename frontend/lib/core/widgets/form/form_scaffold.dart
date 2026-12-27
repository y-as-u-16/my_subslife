import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/theme/app_layout.dart';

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

  /// 渡したときだけ、右上に削除ボタンを出す。
  final VoidCallback? onDelete;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final onDelete = this.onDelete;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          titleSpacing: 0,
          actions: [
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                tooltip: context.l10n.commonDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        body: Form(
          key: formKey,
          // ListView だと画面の外の欄が捨てられ、検証されずに保存できてしまう。
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.gutter,
              24,
              context.gutter,
              24 + MediaQuery.viewPaddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
