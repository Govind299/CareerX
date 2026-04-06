import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/models/company_model.dart';
import '../../shared/models/registration_model.dart';
import '../../shared/models/user_model.dart';

class HiveCacheService {
  static const String companiesBoxName = 'companiesBox';
  static const String registrationsBoxName = 'registrationsBox';
  static const String userBoxName = 'userBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(companiesBoxName);
    await Hive.openBox<String>(registrationsBoxName);
    await Hive.openBox<String>(userBoxName);
  }

  // --- Companies ---
  void cacheCompanies(List<CompanyModel> companies) {
    final box = Hive.box<String>(companiesBoxName);
    box.clear();
    final jsonList = companies.map((c) => jsonEncode(c.toJson())).toList();
    box.addAll(jsonList);
  }

  List<CompanyModel> getCachedCompanies() {
    final box = Hive.box<String>(companiesBoxName);
    return box.values.map((jsonString) {
      return CompanyModel.fromJson(jsonDecode(jsonString));
    }).toList();
  }

  // --- Registrations ---
  void cacheRegistrations(List<RegistrationModel> registrations) {
    final box = Hive.box<String>(registrationsBoxName);
    box.clear();
    final jsonList = registrations.map((r) => jsonEncode(r.toJson())).toList();
    box.addAll(jsonList);
  }

  List<RegistrationModel> getCachedRegistrations() {
    final box = Hive.box<String>(registrationsBoxName);
    return box.values.map((jsonString) {
      return RegistrationModel.fromJson(jsonDecode(jsonString));
    }).toList();
  }

  // --- User ---
  void cacheUser(UserModel user) {
    final box = Hive.box<String>(userBoxName);
    box.put('current_user', jsonEncode(user.toJson()));
  }

  UserModel? getCachedUser() {
    final box = Hive.box<String>(userBoxName);
    final jsonString = box.get('current_user');
    if (jsonString != null) {
      return UserModel.fromJson(jsonDecode(jsonString));
    }
    return null;
  }

  // --- Clear ---
  Future<void> clearAll() async {
    await Hive.box<String>(companiesBoxName).clear();
    await Hive.box<String>(registrationsBoxName).clear();
    await Hive.box<String>(userBoxName).clear();
  }
}
