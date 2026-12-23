import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

class FormAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FormAppBar({required this.title, this.onDelete, super.key});

  final String title;

  /// 渡したときだけ、右上に削除ボタンを出す。
  final VoidCallback? onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final onDelete = this.onDelete;
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: NeumorphicIconButton(
          icon: Icons.arrow_back_rounded,
          onPressed: () => Navigator.of(context).pop(),
          size: 40,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      actions: [
        if (onDelete != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: NeumorphicIconButton(
              icon: Icons.delete_outline_rounded,
              onPressed: onDelete,
              size: 40,
              iconColor: AppColors.error,
            ),
          ),
      ],
    );
  }
}
