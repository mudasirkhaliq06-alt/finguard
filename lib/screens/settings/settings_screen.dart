import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finguard/models/app_settings.dart';
import 'package:finguard/providers/auth_provider.dart';
import 'package:finguard/providers/settings_provider.dart';
import 'package:finguard/providers/transaction_provider.dart';
import 'package:finguard/services/backup_service.dart';
import 'package:finguard/services/export_service.dart';
import 'package:finguard/widgets/finguard_scaffold.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).valueOrNull ?? const AppSettings();
    final user = ref.watch(authStateProvider).valueOrNull;
    final transactions = ref.watch(transactionsProvider).valueOrNull ?? [];

    Future<void> save(AppSettings s) => ref.read(settingsProvider.notifier).update(s);

    return FinGuardScaffold(
      title: 'Settings',
      currentIndex: 4,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text((user?.email ?? 'U').substring(0, 1).toUpperCase())),
              title: Text(user?.displayName ?? 'FinGuard User'),
              subtitle: Text(user?.email ?? 'No email'),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark mode'),
                  value: settings.themeMode == ThemeMode.dark,
                  onChanged: (v) => save(settings.copyWith(themeMode: v ? ThemeMode.dark : ThemeMode.light)),
                ),
                SwitchListTile(
                  title: const Text('Notifications'),
                  value: settings.notificationsEnabled,
                  onChanged: (v) => save(settings.copyWith(notificationsEnabled: v)),
                ),
                ListTile(
                  title: const Text('Currency'),
                  trailing: DropdownButton<String>(
                    value: settings.currency,
                    items: const ['USD', 'EUR', 'GBP', 'INR'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                    onChanged: (v) => save(settings.copyWith(currency: v)),
                  ),
                ),
                ListTile(
                  title: const Text('Language'),
                  trailing: DropdownButton<String>(
                    value: settings.languageCode,
                    items: const ['en', 'es', 'fr'].map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase()))).toList(),
                    onChanged: (v) => save(settings.copyWith(languageCode: v)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.file_download_outlined),
                  title: const Text('Export CSV'),
                  onTap: () => ExportService().exportCsv(transactions),
                ),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: const Text('Export PDF'),
                  onTap: () => ExportService().exportPdf(transactions),
                ),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Cloud Backup'),
                  onTap: () async {
                    if (user == null) return;
                    await BackupService(FirebaseStorage.instance).backupTransactions(user.uid, transactions);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Backup completed.')));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_reset),
                  title: const Text('Change Password'),
                  onTap: () {
                    if (user?.email case final email?) {
                      ref.read(authServiceProvider).sendPasswordReset(email);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () => ref.read(authServiceProvider).signOut(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.help_outline),
              title: Text('Help & About'),
              subtitle: Text('FinGuard v1.0.0 • AI-powered personal finance assistant.'),
            ),
          ),
        ],
      ),
    );
  }
}
