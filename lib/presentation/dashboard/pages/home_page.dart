import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/collection_result.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionProvider);
    final result = collection.value;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Digitra')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.insights_outlined,
                        size: 40,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        switch (result) {
                          null => 'No usage data yet',
                          final CollectionResult value when value.isEmpty =>
                            'No usage data found',
                          _ => 'Usage data collected',
                        },
                        style: textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        switch (result) {
                          null =>
                            'Refresh to collect app usage from this device.',
                          final CollectionResult value when value.isEmpty =>
                            'No app usage was recorded in this period.',
                          final CollectionResult value =>
                            '${value.recordsStored} records from '
                                '${value.appsStored} apps.',
                        },
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium,
                      ),
                      if (result != null && !result.isEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${_format(result.periodStart)} - '
                          '${_format(result.periodEnd)}',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ],
                      if (collection.isLoading) ...[
                        const SizedBox(height: AppSpacing.lg),
                        const CircularProgressIndicator(),
                      ],
                      if (collection.hasError) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Could not refresh usage data.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: collection.isLoading
                      ? null
                      : () => ref.read(collectionProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Data'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _format(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }
}
