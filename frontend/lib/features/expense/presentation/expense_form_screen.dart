import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/format/amount_input_formatter.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/form/form_date_field.dart';
import 'package:subslife/core/widgets/form/form_scaffold.dart';
import 'package:subslife/core/widgets/form/form_section.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';
import 'package:subslife/core/widgets/form/form_text_field.dart';
import 'package:subslife/core/widgets/form/form_validation.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/features/currency/presentation/currency_style.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_labels.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';

class ExpenseFormScreen extends StatelessWidget {
  const ExpenseFormScreen({super.key, this.expense});

  /// 編集する支出。新規追加なら渡さない。
  final ExpenseEntry? expense;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ExpenseFormViewModel(
      repository: context.read(),
      currency: context.read(),
      clock: context.read(),
      original: expense,
    ),
    child: _ExpenseFormView(original: expense),
  );
}

class _ExpenseFormView extends StatefulWidget {
  const _ExpenseFormView({required this.original});

  final ExpenseEntry? original;

  @override
  State<_ExpenseFormView> createState() => _ExpenseFormViewState();
}

class _ExpenseFormViewState extends State<_ExpenseFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: formatAmountInput(widget.original?.amount),
  );
  late final _description = TextEditingController(
    text: widget.original?.description,
  );

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _selectDate(ExpenseFormViewModel viewModel) async {
    final date = await showDatePicker(
      context: context,
      initialDate: viewModel.date,
      firstDate: DateTime(2020),
      lastDate: viewModel.lastSelectableDate,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(viewModel.date),
    );
    viewModel.selectDate(date, hour: time?.hour, minute: time?.minute);
  }

  Future<void> _save(ExpenseFormViewModel viewModel) async {
    if (!_formKey.validateAndReveal()) return;
    try {
      await viewModel.save(
        amount: _amount.text,
        description: _description.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      _showResult(
        (l10n) => viewModel.isEditing ? l10n.expenseUpdated : l10n.expenseAdded,
        isSuccess: true,
      );
    } on Object {
      _showResult((l10n) => l10n.expenseSaveFailed, isSuccess: false);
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
    final viewModel = context.watch<ExpenseFormViewModel>();
    final l10n = context.l10n;

    return FormScaffold(
      formKey: _formKey,
      title: viewModel.isEditing
          ? l10n.expenseFormEditTitle
          : l10n.expenseFormAddTitle,
      children: [
        FormSection(
          title: l10n.expenseFormAmount,
          child: _buildAmountField(viewModel),
        ),
        FormSection(
          title: l10n.expenseFormDescription,
          child: _buildDescriptionField(viewModel),
        ),
        FormSection(
          title: l10n.commonCategory,
          child: _buildCategoryField(viewModel),
        ),
        FormSection(
          title: l10n.expenseFormDateTime,
          child: FormDateField(
            icon: Icons.access_time_rounded,
            label: l10n.dateTimeLabel(
              viewModel.date,
              is24HourDevice: MediaQuery.alwaysUse24HourFormatOf(context),
            ),
            onTap: () => _selectDate(viewModel),
          ),
        ),
        const SizedBox(height: 8),
        FormSubmitButton(
          isEditing: viewModel.isEditing,
          isSaving: viewModel.isSaving,
          onPressed: () => _save(viewModel),
        ),
      ],
    );
  }

  Widget _buildAmountField(ExpenseFormViewModel viewModel) => FormTextField(
    controller: _amount,
    hintText: viewModel.currency.inputHint,
    prefixIcon: viewModel.currency.icon,
    suffixText: viewModel.currency.unit(context.l10n),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [AmountInputFormatter(viewModel.currency)],
    validator: (value) => viewModel
        .validateAmount(value)
        ?.label(context.l10n, viewModel.currency),
    textInputAction: TextInputAction.next,
  );

  Widget _buildDescriptionField(ExpenseFormViewModel viewModel) =>
      FormTextField(
        controller: _description,
        hintText: context.l10n.expenseFormDescriptionHint,
        prefixIcon: Icons.description_rounded,
        maxLength: 100,
        validator: (value) => viewModel
            .validateDescription(value)
            ?.label(context.l10n, viewModel.currency),
        textInputAction: TextInputAction.next,
      );

  Widget _buildCategoryField(ExpenseFormViewModel viewModel) => ChoicePills(
    values: ExpenseCategory.values,
    selected: viewModel.category,
    labelOf: (category) => category.label(context.l10n),
    iconOf: (category) => category.icon,
    onSelected: viewModel.selectCategory,
  );
}
