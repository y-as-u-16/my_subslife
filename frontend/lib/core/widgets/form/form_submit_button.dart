import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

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
  Widget build(BuildContext context) {
    return NeumorphicButton(
      onPressed: isSaving ? null : onPressed,
      gradient: AppColors.primaryGradient,
      borderRadius: 16,
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: isSaving
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isEditing ? Icons.check_rounded : Icons.add_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  isEditing ? '更新する' : '追加する',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
    );
  }
}
