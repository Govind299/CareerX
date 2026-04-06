import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../shared/models/registration_model.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../notifiers/registrations_notifier.dart';

class MyDrivesScreen extends ConsumerStatefulWidget {
  const MyDrivesScreen({super.key});

  @override
  ConsumerState<MyDrivesScreen> createState() => _MyDrivesScreenState();
}

class _MyDrivesScreenState extends ConsumerState<MyDrivesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registrationsAsync = ref.watch(userRegistrationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Drives',
            style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Selected'),
            Tab(text: 'Not Selected'),
          ],
        ),
      ),
      body: registrationsAsync.when(
        data: (combinedList) {
          final activeData = combinedList
              .where((c) =>
                  c.registration.finalStatus == RegistrationStatus.pending)
              .toList();
          final selectedData = combinedList
              .where((c) =>
                  c.registration.finalStatus == RegistrationStatus.selected)
              .toList();
          final notSelectedData = combinedList
              .where((c) =>
                  c.registration.finalStatus ==
                      RegistrationStatus.not_selected ||
                  c.registration.finalStatus == RegistrationStatus.withdrawn)
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(context, activeData,
                  emptyTitle: 'No active applications',
                  emptySub: 'Browse Companies',
                  onCta: () => context.go('/dashboard/companies')),
              _buildList(context, selectedData,
                  emptyTitle: 'No offers yet', emptySub: 'Keep applying!'),
              _buildList(context, notSelectedData,
                  emptyTitle: 'Keep going!',
                  emptySub: 'Every interview is experience.',
                  lottie: 'assets/empty.json'),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading drives: $e')),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<RegistrationWithCompany> items,
      {required String emptyTitle,
      required String emptySub,
      String? lottie,
      VoidCallback? onCta}) {
    if (items.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            lottieAsset: lottie ?? 'assets/empty.json',
            title: emptyTitle,
            subtitle: emptySub,
            ctaLabel: onCta != null ? emptySub : null,
            onCtaPressed: onCta,
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final reg = item.registration;
        final comp = item.company;

        return Dismissible(
          key: Key(reg.registrationId),
          direction: (reg.finalStatus == RegistrationStatus.pending &&
                  comp.registrationDeadline.isAfter(DateTime.now()))
              ? DismissDirection.endToStart
              : DismissDirection.none,
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Withdraw Application?'),
                content: const Text(
                    'Are you sure you want to withdraw from this drive? This cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Withdraw',
                          style: TextStyle(color: Colors.red))),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            // Withdraw action call will be handled here (needs ref.read(repo).withdrawRegistration)
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Registration withdrawn')));
          },
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            child: const Icon(Icons.delete, color: Colors.white, size: 32),
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () =>
                    context.push('/registration/${reg.registrationId}/track'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8)),
                          child: comp.logoUrl != null
                              ? CachedNetworkImage(
                                  imageUrl: comp.logoUrl!, fit: BoxFit.cover)
                              : Center(
                                  child: Text(comp.name[0],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20))),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                            child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(comp.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            Text(comp.role,
                                style: TextStyle(color: Colors.grey[600])),
                          ],
                        )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            'Drive Date: ${DateFormat('MMM dd, yyyy').format(comp.driveDate)}',
                            style: TextStyle(
                                color: Colors.grey[700], fontSize: 12)),
                        _buildStatusBadge(reg.finalStatus),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(RegistrationStatus status) {
    Color color;
    String label;
    switch (status) {
      case RegistrationStatus.selected:
        color = Colors.green;
        label = 'Selected 🎉';
        break;
      case RegistrationStatus.not_selected:
        color = Colors.red;
        label = 'Not Selected';
        break;
      case RegistrationStatus.withdrawn:
        color = Colors.grey;
        label = 'Withdrawn';
        break;
      case RegistrationStatus.pending:
        color = Colors.blue;
        label = 'In Progress';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4)),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
