import 'package:flutter/material.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/budget/presentation/widgets/budget_panel.dart';

class BudgetAlertCard extends StatelessWidget {
  const BudgetAlertCard({
    required this.isNotificationEnabled,
    required this.onNotificationChanged,
    required this.warningThreshold,
    required this.onThresholdChanged,
    required this.onThresholdDecided,
    super.key,
  });

  final bool isNotificationEnabled;
  final ValueChanged<bool> onNotificationChanged;
  final double warningThreshold;
  final ValueChanged<double> onThresholdChanged;

  /// スライダーから指を離したとき。
  final ValueChanged<double> onThresholdDecided;

  @override
  Widget build(BuildContext context) => BudgetPanel(
    delay: 200,
    color: AppColors.secondary,
    lightColor: AppColors.secondaryLight,
    icon: Icons.settings_outlined,
    title: '詳細設定',
    subtitle: '通知と警告の設定',
    child: Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: _SettingLabel(
                  icon: Icons.notifications_outlined,
                  color: AppColors.secondary,
                  title: '予算通知',
                  description: '予算に近づいた時に通知',
                ),
              ),
              Switch(
                value: isNotificationEnabled,
                onChanged: onNotificationChanged,
                activeThumbColor: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SettingLabel(
            icon: Icons.warning_outlined,
            color: AppColors.warning,
            title: '警告タイミング',
            description: '予算の${(warningThreshold * 100).round()}%で警告',
          ),
          const SizedBox(height: 16),
          _buildSlider(context),
          _buildSliderLabels(context),
        ],
      ),
    ),
  );

  Widget _buildSlider(BuildContext context) => SliderTheme(
    data: SliderTheme.of(context).copyWith(
      activeTrackColor: AppColors.warning,
      thumbColor: AppColors.warning,
      overlayColor: AppColors.warning.withValues(alpha: 0.2),
    ),
    child: Slider(
      value: warningThreshold,
      min: 0.5,
      divisions: 10,
      onChanged: onThresholdChanged,
      onChangeEnd: onThresholdDecided,
    ),
  );

  Widget _buildSliderLabels(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('50%', style: style),
        Text('100%', style: style),
      ],
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
