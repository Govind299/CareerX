import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/models/company_model.dart';
import '../../data/registration_repository.dart';

class RoundTrackerState {
  final RegistrationModel registration;
  final CompanyModel company;

  RoundTrackerState({required this.registration, required this.company});
}

final roundTrackerProvider =
    StreamProvider.family<RoundTrackerState?, String>((ref, regId) async* {
  final repo = ref.watch(registrationRepositoryProvider);

  await for (final registration in repo.watchRegistration(regId)) {
    if (registration == null) {
      yield null;
      continue;
    }

    final company = await repo.getCompany(registration.companyId);
    if (company != null) {
      yield RoundTrackerState(registration: registration, company: company);
    } else {
      yield null;
    }
  }
});
