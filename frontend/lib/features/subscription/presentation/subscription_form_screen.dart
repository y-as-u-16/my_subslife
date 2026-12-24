import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/delete_confirmation_dialog.dart';
import 'package:subslife/core/widgets/form/form_date_field.dart';
import 'package:subslife/core/widgets/form/form_scaffold.dart';
import 'package:subslife/core/widgets/form/form_section.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';
import 'package:subslife/core/widgets/form/form_text_field.dart';
import 'package:subslife/core/widgets/form/form_validation.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_style.dart';
import 'package:subslife/features/subscription/presentation/widgets/billing_cycle_field.dart';

class SubscriptionFormScreen extends StatelessWidget {
  const SubscriptionFormScreen({super.key, this.subscription});

  /// 編集するサブスク。新規追加なら渡さない。
  final Subscription? subscription;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SubscriptionFormViewModel(
      repository: context.read(),
      clock: context.read(),
      original: subscription,
    ),
    child: _SubscriptionFormView(original: subscription),
  );
}

class _SubscriptionFormView extends StatefulWidget {
  const _SubscriptionFormView({required this.original});

  final Subscription? original;

  @override
  State<_SubscriptionFormView> createState() => _SubscriptionFormViewState();
}

class _SubscriptionFormViewState extends State<_SubscriptionFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.original?.name);
  late final _price = TextEditingController(
    text: formatAmountInput(widget.original?.price),
  );
  late final _customCycleDays = TextEditingController(
    text: widget.original?.customCycleDays?.toString(),
  );
  late final _memo = TextEditingController(text: widget.original?.memo);

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _customCycleDays.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate(SubscriptionFormViewModel viewModel) async {
    final date = await showDatePicker(
      context: context,
      initialDate: viewModel.startDate,
      firstDate: DateTime(2020),
      lastDate: viewModel.lastSelectableDate,
      locale: const Locale('ja', 'JP'),
    );
    if (date != null) viewModel.selectStartDate(date);
  }

  Future<void> _save(SubscriptionFormViewModel viewModel) async {
    if (!_formKey.validateAndReveal()) return;
    try {
      await viewModel.save(
        name: _name.text,
        price: _price.text,
        customCycleDays: _customCycleDays.text,
        memo: _memo.text,
      );
      _closeWith(viewModel.isEditing ? 'サブスクリプションを更新しました' : 'サブスクリプションを追加しました');
    } on Object {
      _showResult('サブスクリプションを保存できませんでした。もう一度お試しください', isSuccess: false);
    }
  }

  Future<void> _delete(Subscription original) async {
    final viewModel = context.read<SubscriptionFormViewModel>();
    final isConfirmed = await confirmDelete(
      context,
      message: '${original.name} を削除しますか？\nこの操作は取り消せません。',
    );
    if (!isConfirmed) return;
    try {
      await viewModel.delete();
      _closeWith('サブスクリプションを削除しました');
    } on Object {
      _showResult('サブスクリプションを削除できませんでした。もう一度お試しください', isSuccess: false);
    }
  }

  void _closeWith(String message) {
    if (!mounted) return;
    Navigator.of(context).pop();
    _showResult(message, isSuccess: true);
  }

  void _showResult(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showResult(context, message, isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SubscriptionFormViewModel>();
    final original = widget.original;

    return FormScaffold(
      formKey: _formKey,
      title: viewModel.isEditing ? 'サブスク編集' : 'サブスク追加',
      onDelete: original == null ? null : () => _delete(original),
      children: [
        FormSection(title: 'サービス名', child: _buildNameField(viewModel)),
        FormSection(title: '料金', child: _buildPriceField(viewModel)),
        FormSection(
          title: '支払い周期',
          child: BillingCycleField(
            selected: viewModel.billingCycle,
            onSelected: viewModel.selectBillingCycle,
            customDaysField: _buildCustomDaysField(viewModel),
          ),
        ),
        FormSection(title: 'カテゴリ', child: _buildCategoryField(viewModel)),
        FormSection(
          title: '契約開始日',
          child: FormDateField(
            icon: Icons.calendar_today_rounded,
            label: DateFormat('yyyy年M月d日').format(viewModel.startDate),
            onTap: () => _selectStartDate(viewModel),
          ),
        ),
        FormSection(
          title: 'ステータス',
          child: ChoicePills(
            values: SubscriptionStatus.values,
            labelOf: (status) => status.displayName,
            selected: viewModel.status,
            onSelected: viewModel.selectStatus,
          ),
        ),
        FormSection(title: 'メモ（任意）', child: _buildMemoField()),
        const SizedBox(height: 8),
        FormSubmitButton(
          isEditing: viewModel.isEditing,
          isSaving: viewModel.isSaving,
          onPressed: () => _save(viewModel),
        ),
      ],
    );
  }

  Widget _buildNameField(SubscriptionFormViewModel viewModel) => FormTextField(
    controller: _name,
    hintText: 'Netflix, Spotify など',
    prefixIcon: Icons.subscriptions_rounded,
    validator: viewModel.validateName,
    textInputAction: TextInputAction.next,
  );

  Widget _buildPriceField(SubscriptionFormViewModel viewModel) => FormTextField(
    controller: _price,
    hintText: '1000',
    prefixIcon: Icons.currency_yen_rounded,
    suffixText: '円',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
    ],
    validator: viewModel.validatePrice,
    textInputAction: TextInputAction.next,
  );

  Widget _buildCustomDaysField(SubscriptionFormViewModel viewModel) =>
      FormTextField(
        controller: _customCycleDays,
        hintText: '周期の日数を入力（例: 14）',
        prefixIcon: Icons.repeat_rounded,
        suffixText: '日ごと',
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        validator: viewModel.validateCustomCycleDays,
        textInputAction: TextInputAction.next,
      );

  Widget _buildCategoryField(SubscriptionFormViewModel viewModel) =>
      ChoicePills(
        values: SubscriptionCategory.values,
        selected: viewModel.category,
        labelOf: (category) => category.displayName,
        iconOf: (category) => category.icon,
        onSelected: viewModel.selectCategory,
      );

  Widget _buildMemoField() => FormTextField(
    controller: _memo,
    hintText: '特記事項があれば入力してください',
    prefixIcon: Icons.note_rounded,
    maxLines: 3,
    maxLength: 200,
    textInputAction: TextInputAction.done,
  );
}
