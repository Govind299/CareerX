import 'package:flutter/material.dart';

abstract class AppException implements Exception {
  final String title;
  final String message;
  AppException(this.title, this.message);
}

class NetworkException extends AppException {
  NetworkException([String message = 'Check your connection and try again.'])
      : super('No Internet Connection', message);
}

class AuthException extends AppException {
  AuthException([String message = 'Authentication failed. Please login again.'])
      : super('Authentication Error', message);
}

class NotFoundException extends AppException {
  NotFoundException(
      [String message = 'The requested resource could not be found.'])
      : super('Not Found', message);
}

class PermissionDeniedException extends AppException {
  PermissionDeniedException(
      [String message = 'You do not have permission to perform this action.'])
      : super('Permission Denied', message);
}

class UnknownException extends AppException {
  UnknownException([String message = 'An unexpected error occurred.'])
      : super('Unknown Error', message);
}
