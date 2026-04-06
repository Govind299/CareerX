import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../core/firebase/firestore_service.dart';
import '../../../../core/error/error_handler.dart';
import '../../data/auth_repository.dart';

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserModel?>(() {
  return AuthNotifier();
});

class AuthNotifier extends AsyncNotifier<UserModel?> {
  @override
  FutureOr<UserModel?> build() async {
    final authRepo = ref.watch(authRepositoryProvider);
    final user = authRepo.currentUser;

    if (user == null) return null;

    return await ref.watch(firestoreServiceProvider).getUser(user.uid);
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final firestore = ref.read(firestoreServiceProvider);

      final cred = await authRepo.signInWithEmailAndPassword(email, password);
      final fbUser = cred.user;

      if (fbUser == null)
        throw Exception("Failed to sign in. Please try again.");

      UserModel? userModel = await firestore.getUser(fbUser.uid);

      if (userModel == null) {
        userModel = UserModel(
          uid: fbUser.uid,
          name: email.split('@').first,
          email: email,
          branch: '',
          cgpa: 0.0,
          createdAt: DateTime.now(),
          isProfileComplete: false,
        );
        await firestore.upsertUser(userModel);
      }

      state = AsyncValue.data(userModel);
    } catch (e, st) {
      state = AsyncValue.error(ErrorHandler.handle(e).message, st);
    }
  }

  Future<void> signUpWithEmail(String email, String password, String name) async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final firestore = ref.read(firestoreServiceProvider);

      final cred = await authRepo.signUpWithEmailAndPassword(email, password);
      final fbUser = cred.user;

      if (fbUser == null)
        throw Exception("Failed to sign in. Please try again.");

      UserModel? userModel = await firestore.getUser(fbUser.uid);

      if (userModel == null) {
        userModel = UserModel(
          uid: fbUser.uid,
          name: name.isNotEmpty ? name : email.split('@').first,
          email: email,
          branch: '',
          cgpa: 0.0,
          createdAt: DateTime.now(),
          isProfileComplete: false,
        );
        await firestore.upsertUser(userModel);
      }

      state = AsyncValue.data(userModel);
    } catch (e, st) {
      state = AsyncValue.error(ErrorHandler.handle(e).message, st);
    }
  }

  Future<void> adminAuth(String email, String password, bool isSignUp) async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final firestore = ref.read(firestoreServiceProvider);

      var cred = isSignUp 
          ? await authRepo.signUpWithEmailAndPassword(email, password)
          : await authRepo.signInWithEmailAndPassword(email, password);

      final fbUser = cred.user;
      if (fbUser == null)
        throw Exception("Failed to authenticate admin.");

      UserModel? userModel = await firestore.getUser(fbUser.uid);

      if (userModel == null) {
        userModel = UserModel(
          uid: fbUser.uid,
          name: "Administrator",
          email: email,
          branch: 'Admin Unit',
          cgpa: 10.0,
          createdAt: DateTime.now(),
          isProfileComplete: true, // admin uses no profile setup
          isAdmin: true,
        );
        await firestore.upsertUser(userModel);
      } else {
        if (!userModel.isAdmin) {
          await authRepo.signOut();
          throw Exception("Access Denied: Not an Admin Account.");
        }
      }

      state = AsyncValue.data(userModel);
    } catch (e, st) {
      if (e.toString().contains("Access Denied")) {
        state = AsyncValue.error(e.toString(), st);
      } else {
        state = AsyncValue.error(ErrorHandler.handle(e).message, st);
      }
    }
  }

  Future<void> resetPassword(String email) async {
    state = const AsyncValue.loading();
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      state = const AsyncValue.data(
          null); // Just keep the null state, not returning login cred
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signIn() async {
    state = const AsyncValue.loading();
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final firestore = ref.read(firestoreServiceProvider);

      final cred = await authRepo.signInWithGoogle();
      final fbUser = cred.user;

      if (fbUser == null)
        throw Exception("Failed to sign in. Please try again.");

      UserModel? userModel = await firestore.getUser(fbUser.uid);

      if (userModel == null) {
        userModel = UserModel(
          uid: fbUser.uid,
          name: fbUser.displayName ?? 'Unknown',
          email: fbUser.email ?? '',
          photoUrl: fbUser.photoURL,
          branch: '',
          cgpa: 0.0,
          createdAt: DateTime.now(),
          isProfileComplete: false,
        );
        await firestore.upsertUser(userModel);
      }

      state = AsyncValue.data(userModel);
    } catch (e, st) {
      state = AsyncValue.error(ErrorHandler.handle(e).message, st);
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await ref.read(authRepositoryProvider).signOut();

      final box = await Hive.openBox('app_settings');
      // Keep onboarding status, but clear specific auth/cache state if any
      await box.clear();
      await box.put('onboarding_seen',
          true); // Keep this property otherwise you restart onboarding

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
