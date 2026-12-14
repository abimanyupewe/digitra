import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          const ListTile(
            leading: Icon(Icons.palette_outlined),
            title: Text('Appearance'),
            subtitle: Text('Theme settings arrive in a later phase.'),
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
          const ListTile(
            leading: Icon(Icons.delete_outline),
            title: Text('Delete Usage Data'),
            subtitle: Text('Data management arrives in a later phase.'),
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
}
