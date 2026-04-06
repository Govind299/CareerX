import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_exception.dart';

class ErrorHandler {
  static AppException handle(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return AuthException('Email is already registered. Please Sign In.');
        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          return AuthException('Incorrect email or password.');
        case 'invalid-email':
          return AuthException('Please enter a valid email format.');
        case 'weak-password':
          return AuthException('Password must be at least 6 characters.');
        case 'operation-not-allowed':
          return AuthException('Operation not allowed. Please contact support.');
        default:
          return AuthException(error.message ?? 'Authentication failed.');
      }
    } else if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return PermissionDeniedException();
        case 'not-found':
          return NotFoundException();
        case 'unavailable':
          return NetworkException();
        default:
          return UnknownException(
              error.message ?? 'A database error occurred.');
      }
    } else if (error is Exception) {
      if (error.toString().contains('SocketException') ||
          error.toString().contains('Failed host lookup')) {
        return NetworkException();
      }
      return UnknownException(error.toString());
    } else {
      return UnknownException(
          'An unexpected error occurred. Please try again.');
    }
  }
}
