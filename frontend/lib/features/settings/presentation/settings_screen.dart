import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/money/money.dart';
import 'package:subslife/core/widgets/choice_row.dart';
import 'package:subslife/core/widgets/hero_scaffold.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';
import 'package:subslife/core/widgets/money_text.dart';
import 'package:subslife/features/budget/presentation/budget_settings_view_model.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_amount_panel.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_warning_field.dart';
import 'package:subslife/features/currency/presentation/widgets/currency_section.dart';
import 'package:subslife/features/settings/presentation/widgets/ad_privacy_section.dart';
import 'package:subslife/features/settings/presentation/widgets/language_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => BudgetSettingsViewModel(
      repository: context.read(),
      currency: context.read(),
    ),
    child: const _SettingsView(),
  );
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  static final _presets = [
    (
      labelOf: (AppLocalizations l10n) => l10n.budgetPresetSaving,
      yen: 50000.0,
      dollars: 300.0,
      icon: Icons.savings_outlined,
    ),
    (
      labelOf: (AppLocalizations l10n) => l10n.budgetPresetBalanced,
      yen: 100000.0,
      dollars: 600.0,
      icon: Icons.balance_outlined,
    ),
    (
      labelOf: (AppLocalizations l10n) => l10n.budgetPresetRelaxed,
      yen: 150000.0,
      dollars: 1000.0,
      icon: Icons.trending_up_outlined,
    ),
    (
      labelOf: (AppLocalizations l10n) => l10n.budgetPresetPremium,
      yen: 200000.0,
      dollars: 1500.0,
      icon: Icons.star_outline_rounded,
    ),
  ];

  /// 編集を始めるときに、今の予算を入れる。
  final _budgetInput = TextEditingController();

  @override
  void dispose() {
    _budgetInput.dispose();
    super.dispose();
  }

  Future<void> _save(BudgetSettingsViewModel viewModel) async {
    final budget = viewModel.parseBudget(_budgetInput.text);
    if (budget == null) {
      _showResult((l10n) => l10n.budgetInvalid, isSuccess: false);
      return;
    }
    if (await _saved(viewModel.saveBudget(budget))) {
      _showResult((l10n) => l10n.budgetUpdated, isSuccess: true);
    }
  }

  void _startEditing(BudgetSettingsViewModel viewModel) {
    final Money(:amount, :currency) = viewModel.monthlyBudget;
    _budgetInput.text = formatGroupedAmountInput(amount, currency);
    viewModel.startEditing();
  }

  Future<void> _applyPreset(
    BudgetSettingsViewModel viewModel,
    double amount,
  ) async {
    if (!await _saved(viewModel.applyPreset(amount)) || !mounted) return;
    _budgetInput.text = formatGroupedAmountInput(amount, viewModel.currency);
  }

  /// 保存できたかを返す。できなければ、その場で知らせる。
  Future<bool> _saved(Future<void> saving) async {
    try {
      await saving;
      return true;
    } on Object {
      _showResult((l10n) => l10n.budgetSaveFailed, isSuccess: false);
      return false;
    }
  }

  void _showResult(
    String Function(AppLocalizations l10n) messageOf, {
    required bool isSuccess,
  }) {
    if (!mounted) return;
    showResult(context, messageOf(context.l10n), isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BudgetSettingsViewModel>();
    final l10n = context.l10n;
    return HeroScaffold(
      title: l10n.settingsTitle,
      hero: BudgetAmountPanel(
        monthlyBudget: viewModel.monthlyBudget,
        isEditing: viewModel.isEditing,
        inputController: _budgetInput,
        onEdit: () => _startEditing(viewModel),
        onCancel: viewModel.cancelEditing,
        onSave: () => _save(viewModel),
      ),
      slivers: [
        SliverList.list(
          children: [
            SectionTitle(l10n.budgetPresetsTitle),
            SectionCard(
              children: [
                for (final preset in _presets) _buildPreset(viewModel, preset),
              ],
            ),
            SectionTitle(l10n.budgetWarningSection),
            SectionCard(
              children: [
                BudgetWarningField(
                  threshold: viewModel.warningThreshold,
                  onChanged: viewModel.previewWarningThreshold,
                  onDecided: (threshold) =>
                      _saved(viewModel.saveWarningThreshold(threshold)),
                ),
              ],
            ),
            const CurrencySection(),
            const LanguageSection(),
            const AdPrivacySection(),
          ],
        ),
      ],
    );
  }

  Widget _buildPreset(
    BudgetSettingsViewModel viewModel,
    ({
      String Function(AppLocalizations l10n) labelOf,
      double yen,
      double dollars,
      IconData icon,
    })
    preset,
  ) {
    final currency = viewModel.currency;
    final amount = switch (currency) {
      Currency.jpy => preset.yen,
      Currency.usd => preset.dollars,
    };
    return ChoiceRow(
      icon: preset.icon,
      title: preset.labelOf(context.l10n),
      isSelected: amount == viewModel.monthlyBudget.amount,
      trailing: MoneyText(Money(amount, currency)),
      onTap: () => _applyPreset(viewModel, amount),
    );
  }
}
