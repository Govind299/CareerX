import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/eligibility_badge.dart';
import '../../../../shared/widgets/shimmer_list.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../notifiers/companies_notifier.dart';

class CompaniesScreen extends ConsumerWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredCompaniesAsync = ref.watch(filteredCompaniesProvider);
    final user = ref.watch(authNotifierProvider).value;
    final activeFilter = ref.watch(companyFilterChipProvider);

    final filters = [
      'All',
      'Eligible',
      'Package > 5LPA',
      'Package > 10LPA',
      'This Week',
      'Next Week'
    ];

    return Scaffold(
      floatingActionButton: user?.isAdmin == true
          ? FloatingActionButton(
              onPressed: () => context.push('/admin/add-company'),
              child: const Icon(Icons.add),
            )
          : null,
      appBar: AppBar(
        title: const Text('Companies & Drives',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: TextField(
                  onChanged: (val) =>
                      ref.read(companySearchQueryProvider.notifier).state = val,
                  decoration: InputDecoration(
                    hintText: 'Search companies or roles...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: ref.watch(companySearchQueryProvider).isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => ref
                                .read(companySearchQueryProvider.notifier)
                                .state = '')
                        : null,
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: filters.map((f) {
                    final isActive = f == activeFilter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(f),
                        selected: isActive,
                        onSelected: (selected) {
                          ref.read(companyFilterChipProvider.notifier).state =
                              selected ? f : 'All';
                        },
                        selectedColor: AppColors.primary.withOpacity(0.2),
                        checkmarkColor: AppColors.primary,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(companiesStreamProvider),
        child: filteredCompaniesAsync.when(
          data: (companies) {
            if (companies.isEmpty) {
              return ListView(
                // ListView allows pull to refresh even when empty
                children: const [
                  EmptyState(
                    lottieAsset:
                        'assets/empty.json', // Remember to add a placeholder or handle asset
                    title: 'No Drives Found',
                    subtitle: 'Try adjusting your filters or search query.',
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: companies.length,
              itemBuilder: (context, index) {
                final c = companies[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: AppCard(
                    padding: const EdgeInsets.all(16.0),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12)),
                        child: c.logoUrl != null
                            ? CachedNetworkImage(
                                imageUrl: c.logoUrl!, fit: BoxFit.cover)
                            : Center(
                                child: Text(c.name[0],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 24))),
                      ),
                      title: Text(c.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(c.role,
                              style: TextStyle(color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today,
                                  size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                  DateFormat('MMM dd, yyyy')
                                      .format(c.driveDate),
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text('₹${c.ctc}',
                                style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                          ),
                          const SizedBox(height: 8),
                          EligibilityBadge(
                            status: (user != null &&
                                    user.cgpa >= c.minCgpa &&
                                    (c.allowedBranches.isEmpty ||
                                        c.allowedBranches
                                            .contains(user.branch)))
                                ? EligibilityStatus.eligible
                                : EligibilityStatus.ineligible,
                          ),
                        ],
                      ),
                      onTap: () => context.push('/company/${c.companyId}'),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => ListView(
              children: const [ShimmerList(itemCount: 5, itemHeight: 120)]),
          error: (e, st) => Center(child: Text('Failed to load companies: $e')),
        ),
      ),
    );
  }
}
