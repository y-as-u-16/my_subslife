import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/ads/ads_gate.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/list_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';

/// 広告の同意をあとから変える入口。変えられるようにする義務がある地域でだけ出す。
class AdPrivacySection extends StatefulWidget {
  const AdPrivacySection({super.key});

  @override
  State<AdPrivacySection> createState() => _AdPrivacySectionState();
}

class _AdPrivacySectionState extends State<AdPrivacySection> {
  bool _isOpening = false;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<AdsGate>().refreshPrivacyOptions());
  }

  Future<void> _open() async {
    // 画面が出るまで間があり、その間にもう一度押せてしまう。
    if (_isOpening) return;
    _isOpening = true;
    try {
      await context.read<AdsGate>().showPrivacyOptions();
    } on Object {
      if (!mounted) return;
      showResult(
        context,
        context.l10n.settingsAdPrivacyFailed,
        isSuccess: false,
      );
    } finally {
      _isOpening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AdsGate>().showsPrivacyOptions) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.settingsAdPrivacyTitle),
        SectionCard(
          children: [
            ListRow(
              leading: const RowCircle.icon(Icons.privacy_tip_outlined),
              title: l10n.settingsAdPrivacyOpen,
              onTap: _open,
            ),
          ],
        ),
      ],
    );
  }
}
