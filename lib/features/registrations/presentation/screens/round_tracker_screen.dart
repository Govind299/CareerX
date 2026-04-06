import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/models/registration_model.dart';
import '../../../../shared/widgets/app_button.dart';
import '../notifiers/round_tracker_notifier.dart';
import '../widgets/timeline_stepper.dart';

class RoundTrackerScreen extends ConsumerStatefulWidget {
  final String regId;

  const RoundTrackerScreen({super.key, required this.regId});

  @override
  ConsumerState<RoundTrackerScreen> createState() => _RoundTrackerScreenState();
}

class _RoundTrackerScreenState extends ConsumerState<RoundTrackerScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 10));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  List<RoundStep> _buildSteps(RoundTrackerState state) {
    final List<RoundStep> steps = [];
    final rounds = state.company.rounds;
    final rStatus = state.registration.roundStatus;

    for (int i = 0; i < rounds.length; i++) {
      final name = rounds[i];
      final statusStr = rStatus[name];
      RoundStepStatus status = RoundStepStatus.pending;
      DateTime? date;

      if (statusStr == 'cleared') status = RoundStepStatus.cleared;
      if (statusStr == 'failed') status = RoundStepStatus.failed;
      if (statusStr == 'active') status = RoundStepStatus.active;

      // Auto logic if not specified explicitly but before/after
      if (statusStr == null) {
        if (i == 0 &&
            state.registration.finalStatus == RegistrationStatus.pending) {
          status = RoundStepStatus.active;
        } else if (i > 0 && rStatus[rounds[i - 1]] == 'cleared') {
          status = RoundStepStatus.active;
        }
      }

      IconData icon = Icons.check_circle_outline;
      if (name.toLowerCase().contains('aptitude')) icon = Icons.calculate;
      if (name.toLowerCase().contains('tech')) icon = Icons.code;
      if (name.toLowerCase().contains('gd') ||
          name.toLowerCase().contains('group')) icon = Icons.group;
      if (name.toLowerCase().contains('hr')) icon = Icons.person;

      steps.add(RoundStep(name: name, status: status, date: date, icon: icon));
    }

    // Add Offer step
    RoundStepStatus offerStatus = RoundStepStatus.pending;
    if (state.registration.finalStatus == RegistrationStatus.selected) {
      offerStatus = RoundStepStatus.cleared;
      if (!_confettiController.state.name.contains('playing'))
        _confettiController.play();
    } else if (state.registration.finalStatus ==
        RegistrationStatus.not_selected) {
      offerStatus = RoundStepStatus.failed;
    }
    steps.add(
        RoundStep(name: 'Final Offer', status: offerStatus, icon: Icons.star));

    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(roundTrackerProvider(widget.regId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Round Tracker',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: stateAsync.when(
        data: (state) {
          if (state == null)
            return const Center(child: Text('Registration not found'));

          final steps = _buildSteps(state);
          final bool isSelected =
              state.registration.finalStatus == RegistrationStatus.selected;
          final bool isFailed =
              state.registration.finalStatus == RegistrationStatus.not_selected;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10)
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(12)),
                            child: state.company.logoUrl != null
                                ? Image.network(state.company.logoUrl!,
                                    fit: BoxFit.cover)
                                : Center(
                                    child: Text(state.company.name[0],
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 24))),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(state.company.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20)),
                                Text(state.company.role,
                                    style: TextStyle(color: Colors.grey[600])),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4)),
                                  child: Text('₹${state.company.ctc}',
                                      style: const TextStyle(
                                          color: Colors.green,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold)),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    const Text('Track Progress',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),

                    // Timeline
                    TimelineStepper(steps: steps),

                    const SizedBox(height: 32),

                    // Bottom Status
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.green)),
                        child: const Row(
                          children: [
                            Icon(Icons.emoji_events,
                                color: Colors.green, size: 40),
                            SizedBox(width: 16),
                            Expanded(
                                child: Text(
                                    'Congratulations! You have been selected. HR will contact you shortly.',
                                    style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16))),
                          ],
                        ),
                      )
                    else if (isFailed)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.red)),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.cancel, color: Colors.red, size: 40),
                                SizedBox(width: 16),
                                Expanded(
                                    child: Text(
                                        'Keep your chin up! Check similar opportunities.',
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16))),
                              ],
                            ),
                            const SizedBox(height: 16),
                            AppButton(
                                label: 'Browse Companies',
                                onPressed: () =>
                                    context.go('/dashboard/companies')),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.blue)),
                        child: const Row(
                          children: [
                            Icon(Icons.hourglass_top,
                                color: Colors.blue, size: 40),
                            SizedBox(width: 16),
                            Expanded(
                                child: Text(
                                    'Waiting for results — we will notify you once available.',
                                    style: TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16))),
                          ],
                        ),
                      )
                  ],
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.1,
                  colors: const [
                    Colors.green,
                    Colors.blue,
                    Colors.pink,
                    Colors.orange,
                    Colors.purple
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
