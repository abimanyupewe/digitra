import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/dashboard_data.dart';
import '../../dashboard/widgets/app_usage_tile.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_tokens.dart';

enum _AppSort { duration, name }

class AppsPage extends ConsumerStatefulWidget {
  const AppsPage({super.key});

  @override
  ConsumerState<AppsPage> createState() => _AppsPageState();
}

class _AppsPageState extends ConsumerState<AppsPage> {
  String _query = '';
  _AppSort _sort = _AppSort.duration;

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(dashboardProvider);
    final data = dashboard.value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Applications'),
      ),
      body: SafeArea(
        child: switch (data) {
          null when dashboard.hasError => _ErrorState(
            onRetry: () => ref.read(dashboardProvider.notifier).refresh(),
          ),
          null => const Center(child: CircularProgressIndicator()),
          final DashboardData value => _content(context, value),
        },
      ),
    );
  }

  Widget _content(BuildContext context, DashboardData data) {
    final query = _query.trim().toLowerCase();
    final apps = data.applications
        .where(
          (app) =>
              query.isEmpty ||
              app.appName.toLowerCase().contains(query) ||
              app.packageName.toLowerCase().contains(query),
        )
        .toList();
    if (_sort == _AppSort.name) {
      apps.sort(
        (left, right) =>
            left.appName.toLowerCase().compareTo(right.appName.toLowerCase()),
      );
    } else {
      apps.sort((left, right) => right.duration.compareTo(left.duration));
    }
    final maxDuration = apps.fold(
      Duration.zero,
      (max, app) => app.duration > max ? app.duration : max,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.lg,
        AppSpacing.xxl,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search applications',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Last 7 days · ${apps.length} apps',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<_AppSort>(
                  value: _sort,
                  items: const [
                    DropdownMenuItem(
                      value: _AppSort.duration,
                      child: Text('Most used'),
                    ),
                    DropdownMenuItem(
                      value: _AppSort.name,
                      child: Text('Name A–Z'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _sort = value);
                  },
                ),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: apps.isEmpty
                ? Center(
                    child: Text(
                      query.isEmpty
                          ? 'No app usage in the last 7 days.'
                          : 'No applications match your search.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                    itemCount: apps.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) => AppUsageTile(
                      app: apps[index],
                      maxDuration: maxDuration,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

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
              'Could not load applications.',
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
