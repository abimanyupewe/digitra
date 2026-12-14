import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/usage_permission_status.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';

class UsageAccessPage extends ConsumerStatefulWidget {
  const UsageAccessPage({super.key});

  @override
  ConsumerState<UsageAccessPage> createState() => _UsageAccessPageState();
}

class _UsageAccessPageState extends ConsumerState<UsageAccessPage> {
  @override
  Widget build(BuildContext context) {
    final permission = ref.watch(usagePermissionProvider);
    final status = permission.value;

    if (status == UsagePermissionStatus.granted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(onboardingCompletedProvider).value == true) return;
        ref.read(onboardingCompletedProvider.notifier).complete();
      });
    }

    final textTheme = Theme.of(context).textTheme;

    final (statusText, statusColor) = switch (status) {
      UsagePermissionStatus.granted => (
        'Usage Access granted',
        AppColors.success,
      ),
      UsagePermissionStatus.revoked => (
        'Usage Access revoked',
        AppColors.error,
      ),
      UsagePermissionStatus.unableToVerify => (
        'Unable to verify permission',
        AppColors.warning,
      ),
      _ => ('Usage Access not granted', AppColors.warning),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Usage Access')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Allow Usage Access', style: textTheme.headlineLarge),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Android needs your permission before Digitra can read app '
                'usage. Digitra only stores app names and time intervals on '
                'this device.',
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  children: [
                    if (permission.isLoading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(Icons.circle, size: 12, color: statusColor),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        permission.isLoading
                            ? 'Checking permission...'
                            : statusText,
                        style: textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      ref.read(usagePermissionProvider.notifier).openSettings(),
                  child: const Text('Open Settings'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: permission.isLoading
                      ? null
                      : () => ref
                            .read(usagePermissionProvider.notifier)
                            .refresh(),
                  child: const Text('Check Again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
