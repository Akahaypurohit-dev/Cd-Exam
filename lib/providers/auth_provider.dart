import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

/// Tracks if the user has actively tapped "Get Started" on the Welcome Screen.
/// This decouples the background anonymous auth from the visual navigation flow.
final hasTappedGetStartedProvider = StateProvider<bool>((ref) {
  // Always default to false. Users must actively tap the button to proceed to Onboarding,
  // or the backend Profile check will route them to Dashboard automatically if complete.
  return false;
});

/// Authentication state provider
///
/// Provides reactive authentication state using Firebase auth state stream
final authStateProvider = StreamProvider<User?>((ref) {
  return AuthService.authStateChanges;
});

/// Is logged in provider
///
/// Provides a boolean indicating if user is logged in
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

/// Current user provider
///
/// Provides the current Firebase user
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});

/// User display name provider
final userDisplayNameProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.displayName;
});

/// User email provider
final userEmailProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.email;
});

/// User photo URL provider
final userPhotoUrlProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.photoURL;
});

