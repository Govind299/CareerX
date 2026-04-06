import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/firebase/firestore_service.dart';
import '../../../../shared/models/registration_model.dart';
import '../../../../shared/models/company_model.dart';

final registrationRepositoryProvider = Provider<RegistrationRepository>((ref) {
  return RegistrationRepository(ref.read(firestoreServiceProvider));
});

class RegistrationRepository {
  final FirestoreService _db;

  RegistrationRepository(this._db);

  Stream<List<RegistrationModel>> watchUserRegistrations(String uid) {
    return _db.watchUserRegistrations(uid);
  }

  Future<CompanyModel?> getCompany(String id) {
    return _db.getCompany(id);
  }

  Stream<RegistrationModel?> watchRegistration(String regId) {
    return _db.watchRegistration(regId);
  }

  Future<void> withdrawRegistration(String regId) {
    return _db.withdrawRegistration(regId);
  }
}
