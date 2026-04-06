import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/analytics_notifier.dart';
import '../widgets/activity_feed.dart';
import '../widgets/monthly_bar_chart.dart';
import '../widgets/outcome_pie_chart.dart';
import '../widgets/round_performance_chart.dart';
import '../widgets/stats_card.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Placement Analytics'),
      ),
      body: analyticsAsync.when(
        data: (data) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryHeader(data),
                const SizedBox(height: 24),
                MonthlyBarChart(data: data.monthlyData),
                const SizedBox(height: 24),
                RoundPerformanceChart(data: data.roundPerformance),
                const SizedBox(height: 24),
                OutcomePieChart(
                  selected: data.offersReceived,
                  inProgress: data.inProgress,
                  notSelected: data.notSelected,
                  withdrawn: data.withdrawn,
                  total: data.totalApplied,
                ),
                const SizedBox(height: 24),
                _buildInsightsCard(data.roundPerformance),
                const SizedBox(height: 24),
                ActivityFeed(activities: data.recentActivity),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSummaryHeader(AnalyticsData data) {
    return SizedBox(
      height: 120,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          StatsCard(
            title: 'Total Drives\nApplied',
            value: data.totalApplied.toString(),
            gradientColors: const [Colors.blueAccent, Colors.blue],
          ),
          StatsCard(
            title: 'Offers\nReceived',
            value: data.offersReceived.toString(),
            gradientColors: const [Colors.green, Colors.teal],
          ),
          StatsCard(
            title: 'Selection\nRate',
            value: '${data.selectionRate.toStringAsFixed(1)}%',
            gradientColors: const [Colors.purple, Colors.indigo],
          ),
          StatsCard(
            title: 'Rounds\nCleared',
            value: data.roundsCleared.toString(),
            gradientColors: const [Colors.orange, Colors.deepOrange],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsCard(Map<String, RoundStats> roundPerf) {
    if (roundPerf.isEmpty) return const SizedBox.shrink();

    final sortedEntries = roundPerf.entries.toList()
      ..sort((a, b) => b.value.rate.compareTo(a.value.rate));

    final best = sortedEntries.first;
    final worst = sortedEntries.last;

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blueGrey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Actionable Insights",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text("💪 ", style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      "Strongest: ${best.key} (${best.value.rate.toStringAsFixed(1)}%)",
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text("📈 ", style: TextStyle(fontSize: 20)),
                  Expanded(
                    child: Text(
                      "Needs Work: ${worst.key} (${worst.value.rate.toStringAsFixed(1)}%)",
                      style: const TextStyle(
                          color: Colors.amber, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
