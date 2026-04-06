import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../shared/models/company_model.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../data/company_repository.dart';
import '../notifiers/company_detail_notifier.dart';

class RegistrationConfirmSheet extends ConsumerStatefulWidget {
  final CompanyModel company;

  const RegistrationConfirmSheet({super.key, required this.company});

  @override
  ConsumerState<RegistrationConfirmSheet> createState() =>
      _RegistrationConfirmSheetState();
}

class _RegistrationConfirmSheetState
    extends ConsumerState<RegistrationConfirmSheet> {
  bool _isLoading = false;

  Future<void> _confirm() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authNotifierProvider).value;
      if (user == null) throw Exception("User not logged in");

      final regId = const Uuid().v4();
      final reg = RegistrationModel(
        registrationId: regId,
        userId: user.uid,
        companyId: widget.company.companyId,
        registeredAt: DateTime.now(),
        finalStatus: RegistrationStatus.pending,
      );

      await ref.read(companyRepositoryProvider).createRegistration(reg);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Successfully registered for drive!'),
            backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Registration failed: $e'),
            backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Text('Confirm Registration',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Text(
                'You are about to submit your profile for ${widget.company.name}. Make sure your resume is up to date before proceeding.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[700])),
            const SizedBox(height: 32),
            AppButton(
              label: 'Confirm Apply',
              isLoading: _isLoading,
              onPressed: _confirm,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.pop(context),
            )
          ],
        ),
      ),
    );
  }
}
