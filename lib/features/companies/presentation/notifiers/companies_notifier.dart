import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/company_model.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../data/company_repository.dart';

final companySearchQueryProvider = StateProvider<String>((ref) => '');
final companyFilterChipProvider = StateProvider<String>((ref) => 'All');

final companiesStreamProvider = StreamProvider<List<CompanyModel>>((ref) {
  return ref.watch(companyRepositoryProvider).watchCompanies();
});

final filteredCompaniesProvider =
    Provider<AsyncValue<List<CompanyModel>>>((ref) {
  final companiesAsync = ref.watch(companiesStreamProvider);
  final query = ref.watch(companySearchQueryProvider).toLowerCase();
  final filter = ref.watch(companyFilterChipProvider);
  final user = ref.watch(authNotifierProvider).value;

  return companiesAsync.whenData((companies) {
    var filtered = companies.where((c) => c.isActive).toList();

    if (query.isNotEmpty) {
      filtered = filtered
          .where((c) =>
              c.name.toLowerCase().contains(query) ||
              c.role.toLowerCase().contains(query))
          .toList();
    }

    if (filter != 'All') {
      final now = DateTime.now();
      if (filter == 'Eligible' && user != null) {
        filtered = filtered
            .where((c) =>
                c.minCgpa <= user.cgpa &&
                (c.allowedBranches.isEmpty ||
                    c.allowedBranches.contains(user.branch)))
            .toList();
      } else if (filter == 'Package > 5LPA') {
        filtered = filtered.where((c) {
          final ctcVal =
              double.tryParse(c.ctc.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          return ctcVal > 5;
        }).toList();
      } else if (filter == 'Package > 10LPA') {
        filtered = filtered.where((c) {
          final ctcVal =
              double.tryParse(c.ctc.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          return ctcVal > 10;
        }).toList();
      } else if (filter == 'This Week') {
        final nextWeek = now.add(const Duration(days: 7));
        filtered = filtered
            .where((c) =>
                c.driveDate.isAfter(now) && c.driveDate.isBefore(nextWeek))
            .toList();
      } else if (filter == 'Next Week') {
        final nextWeek = now.add(const Duration(days: 7));
        final twoWeeks = now.add(const Duration(days: 14));
        filtered = filtered
            .where((c) =>
                c.driveDate.isAfter(nextWeek) && c.driveDate.isBefore(twoWeeks))
            .toList();
      }
    }

    filtered.sort((a, b) => a.driveDate.compareTo(b.driveDate));
    return filtered;
  });
});
