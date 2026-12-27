import 'package:flutter/material.dart';
import 'package:subslife/core/l10n/l10n.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(
      semanticsLabel: context.l10n.commonLoading,
    ),
  );
}
