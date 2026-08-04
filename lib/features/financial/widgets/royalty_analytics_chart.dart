import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/royalty_entry.dart';

/// Month-by-month earnings/streams bar chart, shared by the creator and
/// admin analytics sections. Toggles between the two metrics instead of
/// using a dual axis (they're on very different scales).
class RoyaltyAnalyticsChart extends StatefulWidget {
  final RoyaltyAnalytics analytics;

  const RoyaltyAnalyticsChart({super.key, required this.analytics});

  @override
  State<RoyaltyAnalyticsChart> createState() => _RoyaltyAnalyticsChartState();
}

class _RoyaltyAnalyticsChartState extends State<RoyaltyAnalyticsChart> {
  bool _showEarnings = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final analytics = widget.analytics;
    final values = _showEarnings
        ? analytics.earningsData.map((e) => e).toList()
        : analytics.streamData.map((e) => e.toDouble()).toList();
    final maxValue = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final barColor = _showEarnings ? AppColors.primary : AppColors.info;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${analytics.selectedYear} monthly ${_showEarnings ? 'earnings' : 'streams'}',
                style: theme.textTheme.titleSmall),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Earnings')),
                ButtonSegment(value: false, label: Text('Streams')),
              ],
              selected: {_showEarnings},
              onSelectionChanged: (s) => setState(() => _showEarnings = s.first),
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: maxValue <= 0
              ? Center(
                  child: Text('No data for ${analytics.selectedYear} yet.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                )
              : BarChart(
                  BarChartData(
                    maxY: maxValue * 1.2,
                    alignment: BarChartAlignment.spaceAround,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: (maxValue * 1.2) / 4,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 24,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= kRoyaltyMonthLabels.length) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                kRoyaltyMonthLabels[index],
                                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final label = _showEarnings
                              ? AppFormatters.currency(rod.toY)
                              : AppFormatters.number(rod.toY);
                          return BarTooltipItem(
                            label,
                            TextStyle(color: theme.colorScheme.onInverseSurface, fontWeight: FontWeight.w700),
                          );
                        },
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < values.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: values[i],
                              color: barColor,
                              width: 14,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.circle, size: 8, color: barColor),
            const SizedBox(width: 6),
            Text(
              _showEarnings
                  ? 'Total: ${AppFormatters.currency(analytics.totalEarnings)}'
                  : 'Total: ${AppFormatters.number(analytics.totalStreams)} streams',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ],
    );
  }
}
