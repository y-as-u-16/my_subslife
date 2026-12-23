import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';
import 'package:subslife/core/widgets/sheet_handle.dart';
import 'package:subslife/core/widgets/tinted_icon.dart';

/// 1 件の詳細を画面の下から出すシート。
class DetailSheet extends StatelessWidget {
  const DetailSheet({
    required this.icon,
    required this.color,
    required this.title,
    required this.amount,
    required this.details,
    required this.footer,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String amount;

  /// 項目名と値。上から順に、線で区切って並べる。
  final List<(String label, String value)> details;

  final Widget footer;

  static Future<void> show(
    BuildContext context, {
    required WidgetBuilder builder,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: builder,
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: const BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHandle(),
        const SizedBox(height: 24),
        TintedIcon(
          icon: icon,
          color: color,
          boxSize: 64,
          iconSize: 32,
          borderRadius: 20,
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          amount,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 24),
        NeumorphicContainer(
          padding: const EdgeInsets.all(20),
          borderRadius: 20,
          child: Column(
            children: [
              for (final (index, (label, value)) in details.indexed) ...[
                if (index > 0)
                  const Divider(height: 24, color: AppColors.border),
                _DetailRow(label: label, value: value),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        footer,
        const SizedBox(height: 16),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
