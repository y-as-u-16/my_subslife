import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/neumorphic_container.dart';

class SubscriptionSearchField extends StatefulWidget {
  const SubscriptionSearchField({
    required this.query,
    required this.onChanged,
    super.key,
  });

  final String query;
  final ValueChanged<String> onChanged;

  @override
  State<SubscriptionSearchField> createState() =>
      _SubscriptionSearchFieldState();
}

class _SubscriptionSearchFieldState extends State<SubscriptionSearchField> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return NeumorphicContainer(
      borderRadius: 16,
      type: NeumorphicType.concave,
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'サブスクリプションを検索...',
          hintStyle: const TextStyle(color: AppColors.textTertiary),
          prefixIcon: const Icon(
            Icons.search_outlined,
            color: AppColors.textSecondary,
          ),
          suffixIcon: widget.query.isNotEmpty
              ? IconButton(
                  onPressed: _clear,
                  icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
