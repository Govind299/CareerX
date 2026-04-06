import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/firebase/firestore_service.dart';
import '../../../../shared/models/company_model.dart';
import '../../../../shared/models/registration_model.dart';

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepository(ref.read(firestoreServiceProvider));
});

class CompanyRepository {
  final FirestoreService _db;

  CompanyRepository(this._db);

  Stream<List<CompanyModel>> watchCompanies() => _db.watchCompanies();

  Future<CompanyModel?> getCompany(String id) => _db.getCompany(id);

  Stream<List<RegistrationModel>> watchUserRegistrations(String uid) =>
      _db.watchUserRegistrations(uid);

  Future<void> createRegistration(RegistrationModel reg) =>
      _db.createRegistration(reg);

  Future<void> updateRoundStatus(String regId, Map<String, String> status) =>
      _db.updateRoundStatus(regId, status);
}
