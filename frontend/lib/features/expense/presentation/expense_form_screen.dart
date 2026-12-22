import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/widgets/form/category_chip.dart';
import 'package:subslife/core/widgets/form/form_date_field.dart';
import 'package:subslife/core/widgets/form/form_scaffold.dart';
import 'package:subslife/core/widgets/form/form_section.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';
import 'package:subslife/core/widgets/form/form_text_field.dart';
import 'package:subslife/core/widgets/form/picker_theme.dart';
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
  static const _gap = SizedBox(height: 24);

  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.original?.amount.toString(),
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
      builder: PickerTheme.wrap,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(viewModel.date),
      builder: PickerTheme.wrap,
    );
    viewModel.selectDate(date, hour: time?.hour, minute: time?.minute);
  }

  Future<void> _save(ExpenseFormViewModel viewModel) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await viewModel.save(amount: _amount.text, description: _description.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      resultSnackBar(
        viewModel.isEditing ? '支出を更新しました' : '支出を追加しました',
        isSuccess: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ExpenseFormViewModel>();

    return FormScaffold(
      formKey: _formKey,
      title: viewModel.isEditing ? '支出編集' : '支出追加',
      children: [
        FormSection(title: '金額', child: _buildAmountField(viewModel)),
        _gap,
        FormSection(title: '説明', child: _buildDescriptionField(viewModel)),
        _gap,
        FormSection(title: 'カテゴリ', child: _buildCategoryField(viewModel)),
        _gap,
        FormSection(
          title: '日時',
          child: FormDateField(
            icon: Icons.access_time_rounded,
            label: DateFormat('yyyy年M月d日 HH:mm').format(viewModel.date),
            onTap: () => _selectDate(viewModel),
          ),
        ),
        const SizedBox(height: 40),
        FormSubmitButton(
          isEditing: viewModel.isEditing,
          isSaving: viewModel.isSaving,
          onPressed: () => _save(viewModel),
        ),
        const SizedBox(height: 20),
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

  Widget _buildCategoryField(ExpenseFormViewModel viewModel) => Wrap(
    spacing: 10,
    runSpacing: 10,
    children: [
      for (final category in ExpenseCategory.values)
        CategoryChip(
          label: category.displayName,
          icon: category.formIcon,
          color: category.formColor,
          isSelected: category == viewModel.category,
          onTap: () => viewModel.selectCategory(category),
        ),
    ],
  );
}
