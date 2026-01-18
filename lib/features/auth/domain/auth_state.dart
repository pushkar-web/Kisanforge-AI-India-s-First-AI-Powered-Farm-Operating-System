/// KisanForge AI - Auth State Model
/// Represents the authentication state of the user

import 'package:firebase_auth/firebase_auth.dart';
import 'package:equatable/equatable.dart';

/// Authentication state
class AuthState extends Equatable {
  final bool isLoading;
  final User? user;
  final String? error;
  
  const AuthState({
    this.isLoading = false,
    this.user,
    this.error,
  });
  
  /// Check if user is authenticated
  bool get isAuthenticated => user != null;
  
  /// Get user display name
  String get displayName => user?.displayName ?? user?.email?.split('@').first ?? 'Farmer';
  
  /// Get user email
  String get email => user?.email ?? '';
  
  /// Get user photo URL
  String? get photoUrl => user?.photoURL;
  
  /// Initial state - not authenticated
  factory AuthState.initial() => const AuthState();
  
  /// Loading state
  factory AuthState.loading() => const AuthState(isLoading: true);
  
  /// Authenticated state
  factory AuthState.authenticated(User user) => AuthState(user: user);
  
  /// Error state
  factory AuthState.error(String message) => AuthState(error: message);
  
  /// Copy with
  AuthState copyWith({
    bool? isLoading,
    User? user,
    String? error,
    bool clearUser = false,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: clearUser ? null : (user ?? this.user),
      error: clearError ? null : (error ?? this.error),
    );
  }
  
  @override
  List<Object?> get props => [isLoading, user?.uid, error];
}
