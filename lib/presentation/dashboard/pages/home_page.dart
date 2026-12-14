import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/dashboard_data.dart';
import '../../dashboard/widgets/app_usage_tile.dart';
import '../../dashboard/widgets/usage_trend_chart.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';
import '../../utils/date_format.dart';
import '../../utils/duration_format.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    final collection = ref.watch(collectionProvider);
    final data = dashboard.value;

    Future<void> refresh() async {
      await ref.read(collectionProvider.notifier).refresh();
      await ref.read(dashboardProvider.notifier).refresh();
      ref.invalidate(historyProvider);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Digitra')),
      body: SafeArea(
        child: switch (data) {
          null when dashboard.hasError => _HomeError(
            onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
          ),
          null => const Center(child: CircularProgressIndicator()),
          final DashboardData value when value.isEmpty => _EmptyState(
            isLoading: collection.isLoading,
            hasError: collection.hasError,
            onRefresh: refresh,
          ),
          final DashboardData value => _DashboardBody(
            data: value,
            isLoading: collection.isLoading,
            hasError: collection.hasError,
            onRefresh: refresh,
          ),
        },
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({
    required this.data,
    required this.isLoading,
    required this.hasError,
    required this.onRefresh,
  });

  final DashboardData data;
  final bool isLoading;
  final bool hasError;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxDuration = data.applications.fold(
      Duration.zero,
      (max, app) => app.duration > max ? app.duration : max,
    );
    final trendPoints = [
      for (final day in data.daily)
        UsageTrendPoint(
          label: weekdayShort(day.date),
          semanticLabel:
              '${weekdayLong(day.date)} ${formatDuration(day.duration)}',
          duration: day.duration,
        ),
    ];

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.lg,
          AppSpacing.xxl,
          AppSpacing.section,
        ),
        children: [
          if (isLoading) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
          ],
          if (hasError) ...[
            _RefreshError(onRetry: onRefresh),
            const SizedBox(height: AppSpacing.lg),
          ],
          _TodayCard(data: data),
          const SizedBox(height: AppSpacing.section),
          _SectionHeader(title: 'Usage trend', trailing: 'Last 7 days'),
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
              points: trendPoints,
              semanticsTitle: 'Usage trend for the last 7 days.',
            ),
          ),
          const SizedBox(height: AppSpacing.section),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Most used applications',
                  style: textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/home/apps'),
                child: const Text('See All'),
              ),
            ],
          ),
          if (data.applications.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                'No app usage in the last 7 days.',
                style: textTheme.bodyMedium,
              ),
            )
          else
            for (final app in data.applications.take(5))
              AppUsageTile(app: app, maxDuration: maxDuration),
          const SizedBox(height: AppSpacing.section),
          FilledButton.icon(
            onPressed: isLoading ? null : onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh Data'),
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.large),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "TODAY'S SCREEN TIME",
            style: textTheme.labelMedium?.copyWith(letterSpacing: 0.8),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            formatDuration(data.todayDuration),
            key: const Key('today-duration'),
            style: textTheme.displayLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            data.lastUpdated == null
                ? 'Not updated yet'
                : 'Updated ${_formatTimestamp(data.lastUpdated!)}',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();
    String two(int number) => number.toString().padLeft(2, '0');
    final time = '${two(local.hour)}:${two(local.minute)}';
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return time;
    }
    return '${local.day}/${local.month} $time';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.isLoading,
    required this.hasError,
    required this.onRefresh,
  });

  final bool isLoading;
  final bool hasError;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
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
              'No usage data yet',
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Refresh to collect app usage from this device.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium,
            ),
            if (hasError) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Could not refresh usage data.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (isLoading) ...[
              const SizedBox(height: AppSpacing.lg),
              const CircularProgressIndicator(),
            ],
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isLoading ? null : onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Data'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.onRetry});

  final Future<void> Function() onRetry;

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
              'Could not load dashboard.',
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

class _RefreshError extends StatelessWidget {
  const _RefreshError({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Could not refresh usage data.',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        Text(trailing, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
