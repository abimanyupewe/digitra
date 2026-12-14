import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/duration_format.dart';

class UsageTrendPoint {
  const UsageTrendPoint({
    required this.label,
    required this.semanticLabel,
    required this.duration,
  });

  final String label;
  final String semanticLabel;
  final Duration duration;
}

class UsageTrendChart extends StatelessWidget {
  const UsageTrendChart({
    super.key,
    required this.points,
    required this.semanticsTitle,
  });

  final List<UsageTrendPoint> points;
  final String semanticsTitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maxMinutes = points
        .map((point) => point.duration.inSeconds / 60)
        .fold<double>(1, (max, value) => value > max ? value : max);
    final interval = maxMinutes / 2;
    final summary = points.map((point) => point.semanticLabel).join(', ');

    return Semantics(
      container: true,
      label: '$semanticsTitle $summary',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 190,
          child: BarChart(
            BarChartData(
              minY: 0,
              maxY: maxMinutes * 1.25,
              alignment: BarChartAlignment.spaceAround,
              barGroups: [
                for (var index = 0; index < points.length; index++)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: points[index].duration.inSeconds / 60,
                        width: 18,
                        color: AppColors.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppRadius.small),
                        ),
                      ),
                    ],
                  ),
              ],
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: Theme.of(context).dividerColor,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          _axisLabel(value),
                          style: textTheme.labelSmall,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Text(
                            points[index].label,
                            style: textTheme.labelSmall,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      '${points[group.x].label}\n'
                      '${formatDuration(Duration(minutes: rod.toY.round()))}',
                      textTheme.bodySmall!.copyWith(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _axisLabel(double minutes) {
    if (minutes >= 60) {
      final hours = minutes / 60;
      return hours == hours.roundToDouble()
          ? '${hours.toInt()}h'
          : '${hours.toStringAsFixed(1)}h';
    }
    return '${minutes.round()}m';
  }
}
