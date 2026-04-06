import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_model.dart';
import '../../shared/models/company_model.dart';
import '../../shared/models/registration_model.dart';
import '../exceptions/app_exception.dart';

final firestoreServiceProvider =
    Provider((ref) => FirestoreService(FirebaseFirestore.instance));

class FirestoreService {
  final FirebaseFirestore _db;
  FirestoreService(this._db);

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to get user configuration');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Future<void> upsertUser(UserModel user) async {
    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .set(user.toJson(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to sync user data');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Stream<List<CompanyModel>> watchCompanies() {
    return _db
        .collection('companies')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) => CompanyModel.fromJson(doc.data())).toList();
    }).handleError((e) {
      if (e is FirebaseException)
        throw ServerException(e.message ?? 'Failed to fetch companies');
      throw UnknownException(e.toString());
    });
  }

  Future<CompanyModel?> getCompany(String id) async {
    try {
      final doc = await _db.collection('companies').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return CompanyModel.fromJson(doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to load company detail');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Future<void> createRegistration(RegistrationModel reg) async {
    try {
      await _db
          .collection('registrations')
          .doc(reg.registrationId)
          .set(reg.toJson());
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Registration mapping failed');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Stream<List<RegistrationModel>> watchUserRegistrations(String uid) {
    return _db
        .collection('registrations')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((doc) => RegistrationModel.fromJson(doc.data()))
          .toList();
    }).handleError((e) {
      if (e is FirebaseException)
        throw ServerException(e.message ?? 'Failed to fetch registrations');
      throw UnknownException(e.toString());
    });
  }

  Future<void> updateRoundStatus(
      String regId, Map<String, String> status) async {
    try {
      await _db
          .collection('registrations')
          .doc(regId)
          .update({'roundStatus': status});
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to update round status');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Stream<RegistrationModel?> watchRegistration(String regId) {
    return _db.collection('registrations').doc(regId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return RegistrationModel.fromJson(doc.data()!);
      }
      return null;
    });
  }

  Future<void> withdrawRegistration(String regId) async {
    try {
      await _db.collection('registrations').doc(regId).update({
        'finalStatus': RegistrationStatus.withdrawn.name,
        'cancelledAt': DateTime.now().toIso8601String()
      });
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to withdraw registration');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }

  Future<void> createCompany(CompanyModel company) async {
    try {
      await _db
          .collection('companies')
          .doc(company.companyId)
          .set(company.toJson());
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Failed to create company');
    } catch (e) {
      throw UnknownException(e.toString());
    }
  }
}
