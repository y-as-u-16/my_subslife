import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/features/settings/presentation/settings_view_model.dart';

/// クラウド同期の設定。今はどの画面からも開けない（Issue #4）。
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SettingsViewModel(repository: context.read()),
    child: const _SettingsView(),
  );
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView> {
  Future<void> _toggleCloudSync(bool isEnabled) async {
    try {
      await context.read<SettingsViewModel>().setCloudSyncEnabled(isEnabled);
      _showResult(
        isEnabled ? 'クラウド同期が有効になりました' : 'クラウド同期が無効になりました',
        AppColors.success,
      );
    } on Object catch (error) {
      _showResult('設定の変更に失敗しました: $error', AppColors.error);
    }
  }

  Future<void> _syncNow() async {
    try {
      await context.read<SettingsViewModel>().syncNow();
      _showResult('データの同期が完了しました', AppColors.success);
    } on Object catch (error) {
      _showResult('データの同期に失敗しました: $error', AppColors.error);
    }
  }

  void _showResult(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsCard(
            title: 'クラウド同期',
            children: [
              const SizedBox(height: 8),
              const Text(
                'データをクラウドに保存して、複数の端末でアクセスできるようにします。',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('クラウド同期を有効にする'),
                subtitle: Text(
                  viewModel.isCloudSyncEnabled
                      ? 'データはクラウドに保存されます'
                      : 'データはローカルのみに保存されます',
                ),
                value: viewModel.isCloudSyncEnabled,
                onChanged: viewModel.isBusy ? null : _toggleCloudSync,
                activeThumbColor: AppColors.primary,
              ),
              if (viewModel.isCloudSyncEnabled &&
                  viewModel.isSyncAvailable) ...[
                const Divider(),
                _buildSyncNowTile(isBusy: viewModel.isBusy),
              ],
            ],
          ),
          const SizedBox(height: 16),
          _SettingsCard(
            title: '同期状態',
            children: [
              const SizedBox(height: 16),
              _SyncStatus(isAvailable: viewModel.isSyncAvailable),
            ],
          ),
          const SizedBox(height: 16),
          const _SettingsCard(
            title: 'Firebase設定',
            children: [
              SizedBox(height: 8),
              Text(
                '現在Firebase設定が未完了です。クラウド同期を利用するには以下の手順を実行してください：',
                style: TextStyle(color: Colors.orange),
              ),
              SizedBox(height: 8),
              Text(
                '1. Firebase Console でプロジェクトを作成\n'
                '2. Android/iOS アプリを追加\n'
                '3. FlutterFire CLI で設定ファイルを生成\n'
                '   - dart pub global activate flutterfire_cli\n'
                '   - flutterfire configure',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncNowTile({required bool isBusy}) => ListTile(
    leading: const Icon(Icons.sync),
    title: const Text('今すぐ同期'),
    subtitle: const Text('ローカルデータをクラウドに同期します'),
    onTap: isBusy ? null : _syncNow,
    trailing: isBusy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.arrow_forward_ios),
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          ...children,
        ],
      ),
    ),
  );
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.isAvailable});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final color = isAvailable ? AppColors.success : Colors.grey;
    return Row(
      children: [
        Icon(isAvailable ? Icons.cloud_done : Icons.cloud_off, color: color),
        const SizedBox(width: 8),
        Text(
          isAvailable ? 'クラウド同期利用可能' : 'オフライン',
          style: TextStyle(color: color),
        ),
      ],
    );
  }
}
