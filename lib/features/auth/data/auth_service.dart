/// KisanForge AI - Auth Service
/// Firebase Authentication wrapper with email and Google Sign-In

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';

/// Authentication service for Firebase Auth
class AuthService {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final Logger _logger = Logger();
  
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(
          scopes: ['email', 'profile'],
        );
  
  /// Current user
  User? get currentUser => _auth.currentUser;
  
  /// Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _logger.i('Signing up with email: $email');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      _logger.i('Sign up successful for: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      _logger.e('Sign up error: ${e.code} - ${e.message}');
      throw _mapFirebaseAuthError(e);
    }
  }
  
  /// Sign in with email and password
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      _logger.i('Signing in with email: $email');
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _logger.i('Sign in successful for: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      _logger.e('Sign in error: ${e.code} - ${e.message}');
      throw _mapFirebaseAuthError(e);
    }
  }
  
  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      _logger.i('Starting Google Sign-In');
      
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        _logger.w('Google Sign-In was cancelled by user');
        return null;
      }
      
      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);
      _logger.i('Google Sign-In successful for: ${userCredential.user?.email}');
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      _logger.e('Google Sign-In Firebase error: ${e.code} - ${e.message}');
      throw _mapFirebaseAuthError(e);
    } catch (e) {
      _logger.e('Google Sign-In error: $e');
      throw AuthException('Google Sign-In failed. Please try again.');
    }
  }
  
  /// Send password reset email
  Future<void> sendPasswordReset(String email) async {
    try {
      _logger.i('Sending password reset to: $email');
      await _auth.sendPasswordResetEmail(email: email);
      _logger.i('Password reset email sent');
    } on FirebaseAuthException catch (e) {
      _logger.e('Password reset error: ${e.code} - ${e.message}');
      throw _mapFirebaseAuthError(e);
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    try {
      _logger.i('Signing out user');
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      _logger.i('Sign out successful');
    } catch (e) {
      _logger.e('Sign out error: $e');
      throw AuthException('Sign out failed. Please try again.');
    }
  }
  
  /// Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw AuthException('No user logged in');
      
      await user.updateDisplayName(displayName);
      if (photoUrl != null) {
        await user.updatePhotoURL(photoUrl);
      }
      await user.reload();
      _logger.i('Profile updated successfully');
    } catch (e) {
      _logger.e('Update profile error: $e');
      throw AuthException('Failed to update profile.');
    }
  }
  
  /// Map Firebase Auth errors to user-friendly messages
  AuthException _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return AuthException('Password is too weak. Use at least 6 characters.');
      case 'email-already-in-use':
        return AuthException('This email is already registered. Try logging in.');
      case 'invalid-email':
        return AuthException('Invalid email address.');
      case 'user-disabled':
        return AuthException('This account has been disabled.');
      case 'user-not-found':
        return AuthException('No account found with this email.');
      case 'wrong-password':
        return AuthException('Incorrect password. Please try again.');
      case 'too-many-requests':
        return AuthException('Too many attempts. Please try again later.');
      case 'operation-not-allowed':
        return AuthException('This sign-in method is not enabled.');
      case 'network-request-failed':
        return AuthException('Network error. Check your connection.');
      default:
        return AuthException(e.message ?? 'Authentication failed.');
    }
  }
}

/// Custom auth exception with user-friendly message
class AuthException implements Exception {
  final String message;
  
  AuthException(this.message);
  
  @override
  String toString() => message;
}
