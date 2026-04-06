import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/dummy_seeder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/eligibility_badge.dart';
import '../../../../shared/widgets/shimmer_list.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/models/company_model.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../../companies/presentation/notifiers/companies_notifier.dart';
import '../../../companies/presentation/notifiers/company_detail_notifier.dart';

class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).value;
    final companiesAsync = ref.watch(companiesStreamProvider);
    final registrationsAsync = ref.watch(userRegistrationsProvider);

    int applied = 0;
    int shortlisted = 0;
    int inProgress = 0;
    RegistrationModel? activeReg;

    if (registrationsAsync.hasValue && registrationsAsync.value != null) {
      final regs = registrationsAsync.value!;
      applied = regs.length;
      shortlisted = regs
          .where((r) => r.finalStatus == RegistrationStatus.selected)
          .length;
      inProgress =
          regs.where((r) => r.finalStatus == RegistrationStatus.pending).length;

      try {
        activeReg =
            regs.firstWhere((r) => r.finalStatus == RegistrationStatus.pending);
      } catch (_) {}
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Seed Dummy Data',
        onPressed: () async {
          if (user?.uid == null) return;
          try {
            await seedDummyData(user!.uid);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text(
                      'Completely seeded 5 companies & 3 registrations!')));
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('Failed to seed: \$e')));
            }
          }
        },
        child: const Icon(Icons.dataset_linked),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${_getGreeting()}, ${user?.name.split(" ").first ?? "Student"} 👋',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 24)),
                              const SizedBox(height: 4),
                              Text('3 new drives available this week',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Badge(
                                  child: Icon(Icons.notifications_none)),
                              onPressed: () => context.push('/notifications'),
                            ),
                            GestureDetector(
                              onTap: () => context.push('/profile'),
                              child: CircleAvatar(
                                backgroundColor:
                                    AppColors.primary.withOpacity(0.1),
                                backgroundImage: user?.photoUrl != null
                                    ? CachedNetworkImageProvider(
                                        user!.photoUrl!)
                                    : null,
                                child: user?.photoUrl == null
                                    ? Text(user?.name[0].toUpperCase() ?? 'U',
                                        style: const TextStyle(
                                            color: AppColors.primary))
                                    : null,
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Stats Strip
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          _StatCard(
                              title: 'Drives Applied',
                              count: applied.toString(),
                              icon: Icons.send_rounded,
                              color: Colors.blue),
                          const SizedBox(width: 16),
                          _StatCard(
                              title: 'Shortlisted',
                              count: shortlisted.toString(),
                              icon: Icons.star_rounded,
                              color: Colors.amber),
                          const SizedBox(width: 16),
                          _StatCard(
                              title: 'In Progress',
                              count: inProgress.toString(),
                              icon: Icons.hourglass_top_rounded,
                              color: Colors.purple),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Active Registration Card
                    if (activeReg != null) ...[
                      AppCard(
                        headerGradient: const [
                          AppColors.primary,
                          AppColors.secondary
                        ],
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.flash_on,
                                    color: AppColors.secondary),
                                const SizedBox(width: 8),
                                Text('Active Application',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                                'Currently in progress for Company ID: ${activeReg.companyId}',
                                style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () => context.push(
                                  '/registration/${activeReg!.registrationId}/track'),
                              child: const Text('View Status'),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],

                    // Quick Access
                    Text('Quick Access',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 2.5,
                      children: [
                        _QuickAccessCard(
                            title: 'Resume Checker',
                            icon: Icons.document_scanner,
                            colors: const [Colors.blue, Colors.cyan],
                            onTap: () => context.push('/resume-checker')),
                        _QuickAccessCard(
                            title: 'Analytics',
                            icon: Icons.bar_chart,
                            colors: const [Colors.purple, Colors.deepPurple],
                            onTap: () => context.go('/dashboard/analytics')),
                        _QuickAccessCard(
                            title: 'My Drives',
                            icon: Icons.work,
                            colors: const [Colors.green, Colors.teal],
                            onTap: () => context.go('/dashboard/my-drives')),
                        _QuickAccessCard(
                            title: 'Profile',
                            icon: Icons.person,
                            colors: const [Colors.orange, Colors.deepOrange],
                            onTap: () => context.push('/profile')),
                      ],
                    ),

                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Upcoming Drives',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        TextButton(
                            onPressed: () => context.go('/dashboard/companies'),
                            child: const Text('See All')),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),

          // Upcoming drives list
          companiesAsync.when(
            data: (companies) {
              if (companies.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                      child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: Text('No upcoming drives right now.'))),
                );
              }
              final topCompanies = companies.take(4).toList();
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final c = topCompanies[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24.0, vertical: 8.0),
                      child: AppCard(
                        padding: const EdgeInsets.all(16.0),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8)),
                            child: c.logoUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: c.logoUrl!, fit: BoxFit.cover)
                                : Center(
                                    child: Text(c.name[0],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20))),
                          ),
                          title: Text(c.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(c.role),
                              const SizedBox(height: 4),
                              Text(
                                  'Date: ${DateFormat('MMM dd, yyyy').format(c.driveDate)}',
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 12)),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4)),
                                child: Text('₹${c.ctc}',
                                    style: const TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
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
                  childCount: topCompanies.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
                child: ShimmerList(itemCount: 3, itemHeight: 100)),
            error: (e, st) =>
                SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;

  const _StatCard(
      {required this.title,
      required this.count,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(count,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold, color: Colors.black87)),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[600])),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _QuickAccessCard(
      {required this.title,
      required this.icon,
      required this.colors,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13))),
            ],
          ),
        ),
      ),
    );
  }
}
