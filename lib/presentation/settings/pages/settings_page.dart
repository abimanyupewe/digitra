import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/app_theme_mode.dart';
import '../../../domain/entities/usage_permission_status.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permission = ref.watch(usagePermissionProvider).value;
    final permissionLabel = switch (permission) {
      UsagePermissionStatus.granted => 'Granted',
      UsagePermissionStatus.revoked => 'Revoked',
      UsagePermissionStatus.unableToVerify => 'Unable to verify',
      _ => 'Not granted',
    };
    final themeMode =
        ref.watch(appThemeModeProvider).value ?? AppThemeMode.system;
    final collection = ref.watch(collectionProvider);

    Future<void> refresh() async {
      await ref.read(collectionProvider.notifier).refresh();
      if (!context.mounted) return;
      ref.invalidate(dashboardProvider);
      ref.invalidate(historyProvider);
      final failed = ref.read(collectionProvider).hasError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failed
                ? 'Could not refresh usage data.'
                : 'Usage data refreshed.',
          ),
        ),
      );
    }

    Future<void> deleteUsageData() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete usage data?'),
          content: const Text(
            'This removes usage records, summaries, and sessions from this '
            'device. Your settings and app list are kept. This cannot be '
            'undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;

      try {
        await ref.read(usageRepositoryProvider).deleteUsageData();
        ref.invalidate(collectionProvider);
        ref.invalidate(dashboardProvider);
        ref.invalidate(historyProvider);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usage data deleted.')),
        );
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete usage data.')),
        );
      }
    }

    Future<void> pickThemeMode() async {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => SimpleDialog(
          title: const Text('Theme mode'),
          children: [
            for (final mode in AppThemeMode.values)
              SimpleDialogOption(
                onPressed: () {
                  ref.read(appThemeModeProvider.notifier).setMode(mode);
                  Navigator.pop(dialogContext);
                },
                child: Row(
                  children: [
                    Icon(_themeIcon(mode)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(_themeLabel(mode))),
                    if (mode == themeMode) const Icon(Icons.check),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme mode'),
            subtitle: Text(_themeLabel(themeMode)),
            onTap: pickThemeMode,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Usage Access'),
            subtitle: Text(permissionLabel),
            onTap: () =>
                ref.read(usagePermissionProvider.notifier).openSettings(),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Refresh Usage Data'),
            subtitle: const Text('Collect the latest usage from this device.'),
            trailing: collection.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: collection.isLoading ? null : refresh,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete Usage Data'),
            subtitle: const Text(
              'Remove usage records, summaries, and sessions.',
            ),
            onTap: deleteUsageData,
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('About Digitra'),
            subtitle: Text('Digitra 1.0.0'),
          ),
        ],
      ),
    );
  }

  String _themeLabel(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => 'System',
      AppThemeMode.light => 'Light',
      AppThemeMode.dark => 'Dark',
    };
  }

  IconData _themeIcon(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => Icons.brightness_auto_outlined,
      AppThemeMode.light => Icons.light_mode_outlined,
      AppThemeMode.dark => Icons.dark_mode_outlined,
    };
  }
}
