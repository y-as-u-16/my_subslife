import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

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
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: widget.onChanged,
    autofocus: true,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: context.l10n.subscriptionSearchHint,
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: widget.query.isEmpty
          ? null
          : IconButton(
              onPressed: _clear,
              tooltip: context.l10n.subscriptionSearchClear,
              icon: const Icon(Icons.clear_rounded),
            ),
    ),
  );
}
