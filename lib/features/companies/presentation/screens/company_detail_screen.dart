import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/company_model.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../notifiers/company_detail_notifier.dart';
import '../widgets/registration_confirm_sheet.dart';

class CompanyDetailScreen extends ConsumerWidget {
  final String companyId;

  const CompanyDetailScreen({super.key, required this.companyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyAsync = ref.watch(companyDetailProvider(companyId));
    final user = ref.watch(authNotifierProvider).value;
    final registrationAsync = ref.watch(registrationStatusProvider(companyId));

    return Scaffold(
      body: companyAsync.when(
        data: (company) {
          if (company == null)
            return const Center(child: Text('Company not found'));

          final isEligible = user != null &&
              user.cgpa >= company.minCgpa &&
              (company.allowedBranches.isEmpty ||
                  company.allowedBranches.contains(user.branch));
          final isRegistered = registrationAsync.valueOrNull != null;
          final deadlinePassed =
              company.registrationDeadline.isBefore(DateTime.now());

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(company.name),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight),
                        ),
                      ),
                      if (company.logoUrl != null)
                        Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundImage:
                                CachedNetworkImageProvider(company.logoUrl!),
                          ),
                        ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(icon: const Icon(Icons.share), onPressed: () {}),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(company.role,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('₹ ${company.ctc}',
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Chip(
                              label: const Text('Full-Time'),
                              backgroundColor: Colors.blue.withOpacity(0.1),
                              side: BorderSide.none),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Eligibility Section
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(isEligible ? Icons.check_circle : Icons.cancel,
                                color: isEligible ? Colors.green : Colors.red,
                                size: 32),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    isEligible
                                        ? 'You are eligible to apply'
                                        : 'Not eligible to apply',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                if (!isEligible)
                                  Text(
                                      'Requires ${company.minCgpa} CGPA in ${company.allowedBranches.isEmpty ? 'any branch' : company.allowedBranches.join(", ")}',
                                      style:
                                          TextStyle(color: Colors.grey[700])),
                              ],
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // About
                      Text('About the Company',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(company.description,
                          style: const TextStyle(height: 1.5)),
                      const SizedBox(height: 32),

                      // Skills
                      Text('Required Skills',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: company.requiredSkills.map((s) {
                          final hasSkill = user?.skills.contains(s) ?? false;
                          return Chip(
                            label: Text(s,
                                style: TextStyle(
                                    color: hasSkill
                                        ? Colors.green[800]
                                        : Colors.black87)),
                            backgroundColor: hasSkill
                                ? Colors.green.withOpacity(0.1)
                                : Colors.grey[200],
                            side: BorderSide(
                                color: hasSkill
                                    ? Colors.green
                                    : Colors.transparent),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),

                      // Rounds
                      Text('Recruitment Process',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      ...company.rounds.asMap().entries.map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle),
                                  child: Center(
                                      child: Text('${e.key + 1}',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold))),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                    child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.value,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    Text('Standard round format',
                                        style:
                                            TextStyle(color: Colors.grey[600])),
                                  ],
                                ))
                              ],
                            ),
                          )),
                      const SizedBox(height: 16),

                      Text(
                          'Registration Deadline: ${DateFormat('MMM dd, yyyy h:mm a').format(company.registrationDeadline)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.red)),
                      const SizedBox(height: 100), // padding for bottom bar
                    ],
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
      bottomSheet: companyAsync.valueOrNull != null
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5))
                ]),
                child: Builder(builder: (context) {
                  final company = companyAsync.value!;
                  final isEligible = user != null &&
                      user.cgpa >= company.minCgpa &&
                      (company.allowedBranches.isEmpty ||
                          company.allowedBranches.contains(user.branch));
                  final isRegistered = registrationAsync.valueOrNull != null;
                  final deadlinePassed =
                      company.registrationDeadline.isBefore(DateTime.now());

                  if (isRegistered) {
                    return AppButton(
                        label: 'View My Status',
                        variant: AppButtonVariant.outlined,
                        onPressed: () => context.push(
                            '/registration/${registrationAsync.value!.registrationId}/track'));
                  } else if (deadlinePassed) {
                    return const AppButton(
                        label: 'Registration Closed', onPressed: null);
                  } else if (!isEligible) {
                    return const AppButton(
                        label: 'Not Eligible', onPressed: null);
                  } else {
                    return AppButton(
                        label: 'Register Now',
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) =>
                                RegistrationConfirmSheet(company: company),
                          );
                        });
                  }
                }),
              ),
            )
          : null,
    );
  }
}
