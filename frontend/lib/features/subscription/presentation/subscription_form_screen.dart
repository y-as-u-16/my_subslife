import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/format/amount_format.dart';
import 'package:subslife/core/format/amount_input_formatter.dart';
import 'package:subslife/core/format/date_format.dart';
import 'package:subslife/core/l10n/l10n.dart';
import 'package:subslife/core/money/currency.dart';
import 'package:subslife/core/widgets/choice_pills.dart';
import 'package:subslife/core/widgets/delete_confirmation_dialog.dart';
import 'package:subslife/core/widgets/form/form_date_field.dart';
import 'package:subslife/core/widgets/form/form_scaffold.dart';
import 'package:subslife/core/widgets/form/form_section.dart';
import 'package:subslife/core/widgets/form/form_submit_button.dart';
import 'package:subslife/core/widgets/form/form_text_field.dart';
import 'package:subslife/core/widgets/form/form_validation.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/features/currency/presentation/currency_style.dart';
import 'package:subslife/features/subscription/domain/subscription.dart';
import 'package:subslife/features/subscription/presentation/subscription_form_view_model.dart';
import 'package:subslife/features/subscription/presentation/subscription_labels.dart';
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
      currency: context.read(),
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
      _closeWith(
        (l10n) => viewModel.isEditing
            ? l10n.subscriptionUpdated
            : l10n.subscriptionAdded,
      );
    } on Object {
      _showResult((l10n) => l10n.subscriptionSaveFailed, isSuccess: false);
    }
  }

  Future<void> _delete(Subscription original) async {
    final viewModel = context.read<SubscriptionFormViewModel>();
    final isConfirmed = await confirmDelete(
      context,
      message: context.l10n.subscriptionDeleteConfirm(original.name),
    );
    if (!isConfirmed) return;
    try {
      await viewModel.delete();
      _closeWith((l10n) => l10n.subscriptionDeleted);
    } on Object {
      _showResult((l10n) => l10n.subscriptionDeleteFailed, isSuccess: false);
    }
  }

  void _closeWith(String Function(AppLocalizations l10n) messageOf) {
    if (!mounted) return;
    Navigator.of(context).pop();
    _showResult(messageOf, isSuccess: true);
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
    final viewModel = context.watch<SubscriptionFormViewModel>();
    final original = widget.original;
    final l10n = context.l10n;

    return FormScaffold(
      formKey: _formKey,
      title: viewModel.isEditing
          ? l10n.subscriptionFormEditTitle
          : l10n.subscriptionFormAddTitle,
      onDelete: original == null ? null : () => _delete(original),
      children: [
        FormSection(
          title: l10n.subscriptionFormName,
          child: _buildNameField(viewModel),
        ),
        FormSection(
          title: l10n.subscriptionFormCurrency,
          child: ChoicePills(
            values: Currency.values,
            selected: viewModel.currency,
            labelOf: (currency) => currency.label(l10n),
            onSelected: viewModel.selectCurrency,
          ),
        ),
        FormSection(
          title: l10n.subscriptionFormPrice,
          child: _buildPriceField(viewModel),
        ),
        FormSection(
          title: l10n.subscriptionFormCycle,
          child: BillingCycleField(
            selected: viewModel.billingCycle,
            onSelected: viewModel.selectBillingCycle,
            customDaysField: _buildCustomDaysField(viewModel),
          ),
        ),
        FormSection(
          title: l10n.commonCategory,
          child: _buildCategoryField(viewModel),
        ),
        FormSection(
          title: l10n.subscriptionFormStartDate,
          child: FormDateField(
            icon: Icons.calendar_today_rounded,
            label: l10n.dateLabel(viewModel.startDate),
            onTap: () => _selectStartDate(viewModel),
          ),
        ),
        FormSection(
          title: l10n.subscriptionFormStatus,
          child: ChoicePills(
            values: SubscriptionStatus.values,
            labelOf: (status) => status.label(l10n),
            selected: viewModel.status,
            onSelected: viewModel.selectStatus,
          ),
        ),
        FormSection(title: l10n.subscriptionFormMemo, child: _buildMemoField()),
        const SizedBox(height: 8),
        FormSubmitButton(
          isEditing: viewModel.isEditing,
          isSaving: viewModel.isSaving,
          onPressed: () => _save(viewModel),
        ),
      ],
    );
  }

  String? _messageOf(
    SubscriptionFormViewModel viewModel,
    SubscriptionInputError? error,
  ) => error?.label(context.l10n, viewModel.currency);

  Widget _buildNameField(SubscriptionFormViewModel viewModel) => FormTextField(
    controller: _name,
    hintText: context.l10n.subscriptionFormNameHint,
    prefixIcon: Icons.subscriptions_rounded,
    validator: (value) => _messageOf(viewModel, viewModel.validateName(value)),
    textInputAction: TextInputAction.next,
  );

  Widget _buildPriceField(SubscriptionFormViewModel viewModel) => FormTextField(
    controller: _price,
    hintText: viewModel.currency.inputHint,
    prefixIcon: viewModel.currency.icon,
    suffixText: viewModel.currency.unit(context.l10n),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [AmountInputFormatter(viewModel.currency)],
    validator: (value) => _messageOf(viewModel, viewModel.validatePrice(value)),
    textInputAction: TextInputAction.next,
  );

  Widget _buildCustomDaysField(SubscriptionFormViewModel viewModel) =>
      FormTextField(
        controller: _customCycleDays,
        hintText: context.l10n.subscriptionFormCustomDaysHint,
        prefixIcon: Icons.repeat_rounded,
        suffixText: context.l10n.subscriptionFormCustomDaysUnit,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        validator: (value) =>
            _messageOf(viewModel, viewModel.validateCustomCycleDays(value)),
        textInputAction: TextInputAction.next,
      );

  Widget _buildCategoryField(SubscriptionFormViewModel viewModel) =>
      ChoicePills(
        values: SubscriptionCategory.values,
        selected: viewModel.category,
        labelOf: (category) => category.label(context.l10n),
        iconOf: (category) => category.icon,
        onSelected: viewModel.selectCategory,
      );

  Widget _buildMemoField() => FormTextField(
    controller: _memo,
    hintText: context.l10n.subscriptionFormMemoHint,
    prefixIcon: Icons.note_rounded,
    maxLines: 3,
    maxLength: 200,
    textInputAction: TextInputAction.done,
  );
}
