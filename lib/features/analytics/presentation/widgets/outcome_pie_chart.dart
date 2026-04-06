import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class OutcomePieChart extends StatelessWidget {
  final int selected;
  final int inProgress;
  final int notSelected;
  final int withdrawn;
  final int total;

  const OutcomePieChart({
    super.key,
    required this.selected,
    required this.inProgress,
    required this.notSelected,
    required this.withdrawn,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) {
      return const SizedBox(
        height: 250,
        child: Center(child: Text("No outcomes to display yet.")),
      );
    }

    final double selPct = (selected / total) * 100;
    final double inProgPct = (inProgress / total) * 100;
    final double notSelPct = (notSelected / total) * 100;
    final double withPct = (withdrawn / total) * 100;

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Application Outcomes",
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        total.toString(),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        "Drives",
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 60,
                    startDegreeOffset: 180,
                    sections: [
                      if (selected > 0)
                        PieChartSectionData(
                          color: Colors.green,
                          value: selPct,
                          title: '${selPct.toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: const _Badge(
                              'Selected', Colors.white, Colors.green),
                          badgePositionPercentageOffset: 1.2,
                        ),
                      if (inProgress > 0)
                        PieChartSectionData(
                          color: Colors.blue,
                          value: inProgPct,
                          title: '${inProgPct.toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: const _Badge(
                              'In Progress', Colors.white, Colors.blue),
                          badgePositionPercentageOffset: 1.2,
                        ),
                      if (notSelected > 0)
                        PieChartSectionData(
                          color: Colors.redAccent,
                          value: notSelPct,
                          title: '${notSelPct.toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: const _Badge(
                              'Not Selected', Colors.white, Colors.redAccent),
                          badgePositionPercentageOffset: 1.2,
                        ),
                      if (withdrawn > 0)
                        PieChartSectionData(
                          color: Colors.grey,
                          value: withPct,
                          title: '${withPct.toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          badgeWidget: const _Badge(
                              'Withdrawn', Colors.white, Colors.grey),
                          badgePositionPercentageOffset: 1.2,
                        ),
                    ],
                  ),
                  swapAnimationDuration: const Duration(milliseconds: 600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16), // Padding to account for badges
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color bgColor;

  const _Badge(this.text, this.textColor, this.bgColor);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 2),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
            color: textColor, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
