import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/history_data.dart';
import '../../../domain/entities/history_period.dart';
import '../../dashboard/widgets/app_usage_tile.dart';
import '../../dashboard/widgets/usage_trend_chart.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';
import '../../utils/date_format.dart';
import '../../utils/duration_format.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  HistoryPeriod _period = HistoryPeriod.daily;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider(_period));
    final data = history.value;

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.lg,
                AppSpacing.xxl,
                AppSpacing.sm,
              ),
              child: SegmentedButton<HistoryPeriod>(
                segments: const [
                  ButtonSegment(
                    value: HistoryPeriod.daily,
                    label: Text('Daily'),
                    icon: Icon(Icons.today_outlined),
                  ),
                  ButtonSegment(
                    value: HistoryPeriod.weekly,
                    label: Text('Weekly'),
                    icon: Icon(Icons.date_range_outlined),
                  ),
                ],
                selected: {_period},
                showSelectedIcon: false,
                onSelectionChanged: (selected) {
                  if (selected.isEmpty) return;
                  setState(() => _period = selected.first);
                },
              ),
            ),
            Expanded(
              child: switch (data) {
                null when history.hasError => _HistoryError(
                  onRetry: () => ref.invalidate(historyProvider(_period)),
                ),
                null => const Center(child: CircularProgressIndicator()),
                final HistoryData value when value.isEmpty => const _EmptyState(),
                final HistoryData value => _HistoryBody(data: value),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryBody extends StatelessWidget {
  const _HistoryBody({required this.data});

  final HistoryData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDaily = data.period == HistoryPeriod.daily;
    final rangeLabel = isDaily ? 'Last 7 days' : 'Last 8 weeks';
    final maxDuration = data.applications.fold(
      Duration.zero,
      (max, app) => app.duration > max ? app.duration : max,
    );
    final points = [
      for (final period in data.periods)
        UsageTrendPoint(
          label: isDaily
              ? weekdayShort(period.start)
              : dateShort(period.start),
          semanticLabel: isDaily
              ? '${weekdayLong(period.start)} '
                    '${formatDuration(period.totalDuration)}'
              : 'Week of ${dateLong(period.start)} '
                    '${formatDuration(period.totalDuration)}',
          duration: period.totalDuration,
        ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.md,
        AppSpacing.xxl,
        AppSpacing.section,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'USAGE SUMMARY',
                style: textTheme.labelMedium?.copyWith(letterSpacing: 0.8),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                formatDuration(data.totalDuration),
                key: const Key('history-duration'),
                style: textTheme.displayLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(rangeLabel, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Row(
          children: [
            Expanded(
              child: Text('Usage trend', style: textTheme.titleLarge),
            ),
            Text(rangeLabel, style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.large),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: UsageTrendChart(
            points: points,
            semanticsTitle: isDaily
                ? 'Usage trend for the last 7 days.'
                : 'Usage trend for the last 8 weeks.',
          ),
        ),
        const SizedBox(height: AppSpacing.section),
        Text('Application breakdown', style: textTheme.titleLarge),
        if (data.applications.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              'No application breakdown for this period.',
              style: textTheme.bodyMedium,
            ),
          )
        else
          for (final app in data.applications)
            AppUsageTile(app: app, maxDuration: maxDuration),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No usage history yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Refresh data on Home to collect usage history.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Could not load history.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
