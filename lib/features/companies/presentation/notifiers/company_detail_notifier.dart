import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/company_model.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../data/company_repository.dart';

final companyDetailProvider =
    FutureProvider.family<CompanyModel?, String>((ref, id) {
  return ref.watch(companyRepositoryProvider).getCompany(id);
});

final userRegistrationsProvider =
    StreamProvider<List<RegistrationModel>>((ref) {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) return const Stream.empty();
  return ref.watch(companyRepositoryProvider).watchUserRegistrations(user.uid);
});

final registrationStatusProvider =
    Provider.family<AsyncValue<RegistrationModel?>, String>((ref, companyId) {
  final regsAsync = ref.watch(userRegistrationsProvider);
  return regsAsync.whenData((regs) {
    try {
      return regs.firstWhere((r) => r.companyId == companyId);
    } catch (_) {
      return null;
    }
  });
});
