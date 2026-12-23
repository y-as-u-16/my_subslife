import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/form/form_date_field.dart';
import 'package:subslife/core/widgets/form/form_scaffold.dart';
import 'package:subslife/core/widgets/form/form_section.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';
import 'package:subslife/core/widgets/form/form_text_field.dart';
import 'package:subslife/core/widgets/form/form_validation.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/features/expense/domain/expense_entry.dart';
import 'package:subslife/features/expense/presentation/expense_form_view_model.dart';
import 'package:subslife/features/expense/presentation/expense_style.dart';

class ExpenseFormScreen extends StatelessWidget {
  const ExpenseFormScreen({super.key, this.expense});

  /// 編集する支出。新規追加なら渡さない。
  final ExpenseEntry? expense;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ExpenseFormViewModel(
      repository: context.read(),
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
      locale: const Locale('ja', 'JP'),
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
        viewModel.isEditing ? '支出を更新しました' : '支出を追加しました',
        isSuccess: true,
      );
    } on Object {
      _showResult('支出を保存できませんでした。もう一度お試しください', isSuccess: false);
    }
  }

  void _showResult(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showResult(context, message, isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseFormViewModel>();

    return FormScaffold(
      formKey: _formKey,
      title: viewModel.isEditing ? '支出編集' : '支出追加',
      children: [
        FormSection(title: '金額', child: _buildAmountField(viewModel)),
        FormSection(title: '説明', child: _buildDescriptionField(viewModel)),
        FormSection(title: 'カテゴリ', child: _buildCategoryField(viewModel)),
        FormSection(
          title: '日時',
          child: FormDateField(
            icon: Icons.access_time_rounded,
            label: DateFormat('yyyy年M月d日 HH:mm').format(viewModel.date),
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
    hintText: '1000',
    prefixIcon: Icons.currency_yen_rounded,
    suffixText: '円',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
    ],
    validator: viewModel.validateAmount,
    textInputAction: TextInputAction.next,
  );

  Widget _buildDescriptionField(ExpenseFormViewModel viewModel) =>
      FormTextField(
        controller: _description,
        hintText: '何に使ったかを入力してください',
        prefixIcon: Icons.description_rounded,
        maxLength: 100,
        validator: viewModel.validateDescription,
        textInputAction: TextInputAction.next,
      );

  Widget _buildCategoryField(ExpenseFormViewModel viewModel) => ChoicePills(
    values: ExpenseCategory.values,
    selected: viewModel.category,
    labelOf: (category) => category.displayName,
    iconOf: (category) => category.icon,
    onSelected: viewModel.selectCategory,
  );
}
