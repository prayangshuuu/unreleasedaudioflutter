import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/ua_spacing.dart';
import '../../../core/theme/ua_tokens.dart';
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
    final tokens = context.ua;
    final isDark = theme.brightness == Brightness.dark;
    final analytics = widget.analytics;
    final values = _showEarnings
        ? analytics.earningsData.map((e) => e).toList()
        : analytics.streamData.map((e) => e.toDouble()).toList();
    final maxValue = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    final barColor = _showEarnings ? tokens.coral : (isDark ? tokens.floral : tokens.jet);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${analytics.selectedYear} monthly ${_showEarnings ? 'earnings' : 'streams'}',
                style: theme.textTheme.titleSmall,
              ),
            ),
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
        SizedBox(height: tokens.spaceBase),
        SizedBox(
          height: 200,
          child: maxValue <= 0
              ? Center(
                  child: Text(
                    'No data for ${analytics.selectedYear} yet.',
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
                  ),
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
                        color: tokens.hairline,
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
                              padding: EdgeInsets.only(top: tokens.spaceXs),
                              child: Text(
                                kRoyaltyMonthLabels[index],
                                style: theme.textTheme.labelSmall?.copyWith(color: tokens.mutedInk),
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
                            theme.textTheme.labelMedium!.copyWith(
                              color: theme.colorScheme.onInverseSurface,
                            ),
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
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(UARadius.xs)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        ),
        SizedBox(height: tokens.spaceSm),
        Row(
          children: [
            Icon(LucideIcons.circleDot, size: UAIconSize.sm, color: barColor),
            SizedBox(width: tokens.spaceXs),
            Text(
              _showEarnings
                  ? 'Total: ${AppFormatters.currency(analytics.totalEarnings)}'
                  : 'Total: ${AppFormatters.number(analytics.totalStreams)} streams',
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.mutedInk),
            ),
          ],
        ),
      ],
    );
  }
}
