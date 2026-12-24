import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:subslife/core/theme/app_colors.dart';
import 'package:subslife/core/widgets/result_snack_bar.dart';
import 'package:subslife/core/widgets/section_card.dart';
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
        isSuccess: true,
      );
    } on Object catch (error) {
      _showResult('設定の変更に失敗しました: $error', isSuccess: false);
    }
  }

  Future<void> _syncNow() async {
    try {
      await context.read<SettingsViewModel>().syncNow();
      _showResult('データの同期が完了しました', isSuccess: true);
    } on Object catch (error) {
      _showResult('データの同期に失敗しました: $error', isSuccess: false);
    }
  }

  void _showResult(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showResult(context, message, isSuccess: isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SettingsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const SectionTitle('クラウド同期'),
          SectionCard(
            children: [
              SwitchListTile(
                title: const Text('クラウド同期を有効にする'),
                subtitle: Text(
                  viewModel.isCloudSyncEnabled
                      ? 'データはクラウドに保存されます'
                      : 'データはローカルのみに保存されます',
                ),
                value: viewModel.isCloudSyncEnabled,
                onChanged: viewModel.isBusy ? null : _toggleCloudSync,
              ),
              if (viewModel.isCloudSyncEnabled && viewModel.isSyncAvailable)
                _buildSyncNowTile(isBusy: viewModel.isBusy),
            ],
          ),
          const _Note('データをクラウドに保存して、複数の端末でアクセスできるようにします。'),
          const SectionTitle('同期状態'),
          SectionCard(
            children: [_SyncStatus(isAvailable: viewModel.isSyncAvailable)],
          ),
          const SectionTitle('Firebase設定'),
          const _Note('現在Firebase設定が未完了です。クラウド同期を利用するには以下の手順を実行してください：'),
          const _Note(
            '1. Firebase Console でプロジェクトを作成\n'
            '2. Android/iOS アプリを追加\n'
            '3. FlutterFire CLI で設定ファイルを生成\n'
            '   - dart pub global activate flutterfire_cli\n'
            '   - flutterfire configure',
          ),
        ],
      ),
    );
  }

  Widget _buildSyncNowTile({required bool isBusy}) => ListTile(
    leading: const Icon(Icons.sync_rounded),
    title: const Text('今すぐ同期'),
    subtitle: const Text('ローカルデータをクラウドに同期します'),
    onTap: isBusy ? null : _syncNow,
    trailing: isBusy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.chevron_right_rounded),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({required this.isAvailable});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      leading: Icon(
        isAvailable ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
        color: isAvailable ? colors.key : colors.textMuted,
      ),
      title: Text(isAvailable ? 'クラウド同期利用可能' : 'オフライン'),
    );
  }
}
