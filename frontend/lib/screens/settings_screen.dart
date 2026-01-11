import 'package:flutter/material.dart';
import '../services/hybrid_database_service.dart';
import '../constants/app_colors.dart';

/// 設定画面
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final HybridDatabaseService _dbService = HybridDatabaseService();
  bool _isCloudSyncEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isCloudSyncEnabled = _dbService.isCloudSyncEnabled;
    });
  }

  Future<void> _toggleCloudSync(bool value) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _dbService.setCloudSyncEnabled(value);
      setState(() {
        _isCloudSyncEnabled = value;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              value 
                ? 'クラウド同期が有効になりました' 
                : 'クラウド同期が無効になりました',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('設定の変更に失敗しました: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _syncData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _dbService.syncData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('データの同期が完了しました'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('データの同期に失敗しました: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // クラウド同期設定
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'クラウド同期',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'データをクラウドに保存して、複数の端末でアクセスできるようにします。',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('クラウド同期を有効にする'),
                    subtitle: Text(
                      _isCloudSyncEnabled 
                        ? 'データはクラウドに保存されます' 
                        : 'データはローカルのみに保存されます',
                    ),
                    value: _isCloudSyncEnabled,
                    onChanged: _isLoading ? null : _toggleCloudSync,
                    activeThumbColor: AppColors.primary,
                  ),
                  if (_isCloudSyncEnabled && _dbService.isSyncAvailable) ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.sync),
                      title: const Text('今すぐ同期'),
                      subtitle: const Text('ローカルデータをクラウドに同期します'),
                      onTap: _isLoading ? null : _syncData,
                      trailing: _isLoading 
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.arrow_forward_ios),
                    ),
                  ],
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 同期状態
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '同期状態',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        _dbService.isSyncAvailable 
                          ? Icons.cloud_done 
                          : Icons.cloud_off,
                        color: _dbService.isSyncAvailable 
                          ? AppColors.success 
                          : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _dbService.isSyncAvailable 
                          ? 'クラウド同期利用可能' 
                          : 'オフライン',
                        style: TextStyle(
                          color: _dbService.isSyncAvailable 
                            ? AppColors.success 
                            : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Firebase設定状況の表示
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Firebase設定',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '現在Firebase設定が未完了です。クラウド同期を利用するには以下の手順を実行してください：',
                    style: TextStyle(color: Colors.orange),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1. Firebase Console でプロジェクトを作成\n'
                    '2. Android/iOS アプリを追加\n'
                    '3. FlutterFire CLI で設定ファイルを生成\n'
                    '   - dart pub global activate flutterfire_cli\n'
                    '   - flutterfire configure',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
