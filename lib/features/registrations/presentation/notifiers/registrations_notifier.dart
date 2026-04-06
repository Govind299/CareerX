import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/models/company_model.dart';
import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../data/registration_repository.dart';

class RegistrationWithCompany {
  final RegistrationModel registration;
  final CompanyModel company;

  RegistrationWithCompany({required this.registration, required this.company});
}

final userRegistrationsStreamProvider =
    StreamProvider<List<RegistrationWithCompany>>((ref) async* {
  final user = ref.watch(authNotifierProvider).value;
  if (user == null) {
    yield [];
    return;
  }

  final repo = ref.watch(registrationRepositoryProvider);
  final stream = repo.watchUserRegistrations(user.uid);

  // Use a map to cache fetched companies to avoid redundant reads
  final Map<String, CompanyModel> companyCache = {};

  await for (final registrations in stream) {
    final List<RegistrationWithCompany> combined = [];
    for (final reg in registrations) {
      if (!companyCache.containsKey(reg.companyId)) {
        final company = await repo.getCompany(reg.companyId);
        if (company != null) {
          companyCache[reg.companyId] = company;
        }
      }

      if (companyCache.containsKey(reg.companyId)) {
        combined.add(RegistrationWithCompany(
            registration: reg, company: companyCache[reg.companyId]!));
      }
    }
    // Sort descending by registration date
    combined.sort((a, b) =>
        b.registration.registeredAt.compareTo(a.registration.registeredAt));
    yield combined;
  }
});
