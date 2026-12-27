import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/choice_row.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/features/settings/domain/app_language.dart';
import 'package:subslife/features/settings/presentation/language_view_model.dart';

/// 画面の言語を選ぶ一覧。選ぶとすぐに切り替わる。
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  Future<void> _select(BuildContext context, AppLanguage language) async {
    // 前の言語で出した知らせが、切り替えたあとも残らないようにする。
    ScaffoldMessenger.of(context).clearSnackBars();
    try {
      await context.read<LanguageViewModel>().select(language);
    } on Object {
      if (!context.mounted) return;
      showResult(
        context,
        context.l10n.settingsLanguageSaveFailed,
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = context.watch<LanguageViewModel>().language;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.settingsLanguageTitle),
        SectionCard(
          children: [
            for (final language in AppLanguage.values)
              ChoiceRow(
                icon: switch (language) {
                  AppLanguage.system => Icons.phone_iphone_rounded,
                  _ => Icons.translate_rounded,
                },
                title: switch (language) {
                  AppLanguage.system => l10n.settingsLanguageSystem,
                  AppLanguage.japanese => l10n.settingsLanguageJapanese,
                  AppLanguage.english => l10n.settingsLanguageEnglish,
                },
                isSelected: language == selected,
                onTap: () => _select(context, language),
              ),
          ],
        ),
      ],
    );
  }
}
