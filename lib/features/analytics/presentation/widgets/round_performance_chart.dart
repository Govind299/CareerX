import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../notifiers/analytics_notifier.dart';

class RoundPerformanceChart extends StatelessWidget {
  final Map<String, RoundStats> data;

  const RoundPerformanceChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox.shrink(); // Empty state fallback
    }

    final sortedEntries = data.entries.toList()
      ..sort((a, b) => b.value.rate.compareTo(a.value.rate));

    return Container(
      height: (sortedEntries.length * 60.0) + 100, // Dynamic height
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Round Performance",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
              child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceEvenly,
              maxY: 100,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => Colors.blueGrey,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final item = sortedEntries[group.x];
                    return BarTooltipItem(
                      '${item.key}\n',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text:
                              '${item.value.cleared}/${item.value.total} (${item.value.rate.toStringAsFixed(1)}%)',
                          style: const TextStyle(
                            color: Colors.yellowAccent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: const AxisTitles(
                  sideTitles: SideTitles(
                      showTitles:
                          false), // Horizontal Chart Y-axis equivalent (hidden for percentage ease)
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 80,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() < 0 ||
                          value.toInt() >= sortedEntries.length) {
                        return const SizedBox();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Text(
                          sortedEntries[value.toInt()].key.length > 10
                              ? '${sortedEntries[value.toInt()].key.substring(0, 8)}..'
                              : sortedEntries[value.toInt()].key,
                          style: const TextStyle(fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.1),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(show: false),
              groupsSpace: 12,
              barGroups: sortedEntries.asMap().entries.map((entry) {
                final item = entry.value.value;
                Color barColor = Colors.green;
                if (item.rate < 40)
                  barColor = Colors.redAccent;
                else if (item.rate <= 70) barColor = Colors.amber;

                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: item.rate,
                      color: barColor,
                      width: 16,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            swapAnimationDuration: const Duration(milliseconds: 600),
          )),
        ],
      ),
    );
  }
}
