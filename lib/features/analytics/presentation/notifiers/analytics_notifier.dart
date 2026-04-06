import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../registrations/presentation/notifiers/registrations_notifier.dart';
import 'package:intl/intl.dart';

class MonthlyCount {
  final String month;
  final int count;

  MonthlyCount(this.month, this.count);
}

class RoundStats {
  int total = 0;
  int cleared = 0;

  double get rate => total == 0 ? 0.0 : (cleared / total) * 100;
}

class ActivityItem {
  final String title;
  final DateTime date;
  final bool isSuccess;
  final bool isFailure;

  ActivityItem({
    required this.title,
    required this.date,
    this.isSuccess = false,
    this.isFailure = false,
  });
}

class AnalyticsData {
  final int totalApplied;
  final int offersReceived;
  final double selectionRate;
  final int roundsCleared;
  final Map<String, RoundStats> roundPerformance;
  final List<MonthlyCount> monthlyData;
  final List<ActivityItem> recentActivity;
  final int inProgress;
  final int notSelected;
  final int withdrawn;

  AnalyticsData({
    required this.totalApplied,
    required this.offersReceived,
    required this.selectionRate,
    required this.roundsCleared,
    required this.roundPerformance,
    required this.monthlyData,
    required this.recentActivity,
    required this.inProgress,
    required this.notSelected,
    required this.withdrawn,
  });
}

final analyticsNotifierProvider = Provider<AsyncValue<AnalyticsData>>((ref) {
  final regsAsync = ref.watch(userRegistrationsStreamProvider);

  return regsAsync.whenData((combinedList) {
    int totalApplied = combinedList.length;
    int offersReceived = 0;
    int inProgress = 0;
    int notSelected = 0;
    int withdrawn = 0;
    int roundsCleared = 0;

    Map<String, RoundStats> roundPerformance = {};
    Map<String, int> monthlyMap = {};
    List<ActivityItem> recentActivity = [];

    // Initialize last 6 months zero-filled map
    final now = DateTime.now();
    for (int i = 5; i >= 0; i--) {
      final prevMonth = DateTime(now.year, now.month - i, 1);
      final monthName = DateFormat('MMM').format(prevMonth);
      monthlyMap[monthName] = 0;
    }

    for (final item in combinedList) {
      final reg = item.registration;
      final comp = item.company;

      // Classify statuses
      switch (reg.finalStatus) {
        case RegistrationStatus.selected:
          offersReceived++;
          break;
        case RegistrationStatus.pending:
          inProgress++;
          break;
        case RegistrationStatus.not_selected:
          notSelected++;
          break;
        case RegistrationStatus.withdrawn:
          withdrawn++;
          break;
      }

      // Group monthly metrics
      final monthStr = DateFormat('MMM').format(reg.registeredAt);
      if (monthlyMap.containsKey(monthStr)) {
        monthlyMap[monthStr] = monthlyMap[monthStr]! + 1;
      }

      // Base application activity
      recentActivity.add(ActivityItem(
        title: 'Applied for ${comp.name}',
        date: reg.registeredAt,
      ));

      // Overwrite activity with outcome if present
      if (reg.finalStatus == RegistrationStatus.selected) {
        recentActivity.add(ActivityItem(
          title: 'Offer received from ${comp.name}!',
          date: reg.registeredAt
              .add(const Duration(days: 10)), // Simulated update date
          isSuccess: true,
        ));
      } else if (reg.finalStatus == RegistrationStatus.not_selected) {
        recentActivity.add(ActivityItem(
          title: 'Not selected at ${comp.name}',
          date: reg.registeredAt
              .add(const Duration(days: 7)), // Simulated update date
          isFailure: true,
        ));
      }

      // Compile Round Stats
      reg.roundStatus.forEach((roundName, status) {
        roundPerformance.putIfAbsent(roundName, () => RoundStats());
        final stats = roundPerformance[roundName]!;
        stats.total++;
        if (status == 'cleared') {
          stats.cleared++;
          roundsCleared++;
          recentActivity.add(ActivityItem(
            title: 'Cleared $roundName at ${comp.name}',
            date: reg.registeredAt
                .add(const Duration(days: 2)), // Simulated update date
            isSuccess: true,
          ));
        } else if (status == 'failed') {
          recentActivity.add(ActivityItem(
            title: 'Failed $roundName at ${comp.name}',
            date: reg.registeredAt
                .add(const Duration(days: 2)), // Simulated update date
            isFailure: true,
          ));
        }
      });
    }

    final selectionRate =
        totalApplied > 0 ? (offersReceived / totalApplied) * 100 : 0.0;

    final monthlyData =
        monthlyMap.entries.map((e) => MonthlyCount(e.key, e.value)).toList();

    // Sort activity sequence by recent
    recentActivity.sort((a, b) => b.date.compareTo(a.date));
    recentActivity = recentActivity.take(10).toList();

    return AnalyticsData(
      totalApplied: totalApplied,
      offersReceived: offersReceived,
      selectionRate: selectionRate,
      roundsCleared: roundsCleared,
      roundPerformance: roundPerformance,
      monthlyData: monthlyData,
      recentActivity: recentActivity,
      inProgress: inProgress,
      notSelected: notSelected,
      withdrawn: withdrawn,
    );
  });
});
