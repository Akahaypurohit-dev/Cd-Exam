import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart';
import 'secure_storage_service.dart';
import 'api/api_client.dart';
import 'api/api_service.dart';
import '../config/api_config.dart';
import 'storage_service.dart'; // Added for proper clearAll

/// Authentication Service
///
/// Handles Firebase Google Sign-In authentication and session management.
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ==========================================================================
  // Authentication State
  // ==========================================================================

  /// Get current user
  static User? get currentUser => _auth.currentUser;

  /// Get authentication state stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if user is logged in (including anonymously)
  static bool get isLoggedIn => currentUser != null;

  /// Check if user is logged in as an anonymous user
  static bool get isAnonymous => currentUser?.isAnonymous ?? false;

  // ==========================================================================
  // Anonymous Sign-In
  // ==========================================================================

  /// Sign in anonymously
  static Future<UserCredential?> signInAnonymously() async {
    try {
      debugPrint('👤 Checking active session...');
      if (currentUser != null) {
        debugPrint(
            '✅ Already signed in as ${currentUser!.isAnonymous ? "Anonymous" : "User"} (uid: ${currentUser!.uid})');
        
        // Restore local secure storage just in case it was cleared by a pseudo-logout
        await _saveUserData(currentUser);
        final String? idToken = await currentUser!.getIdToken();
        if (idToken != null) {
          await SecureStorageService.saveAccessToken(idToken);
        }
        try {
          await syncWithBackend();
        } catch (e) {
          debugPrint('⚠️ Sync failed after returning from pseudo-logout: $e');
        }
        await StorageService.setLoggedOutLocally(false);
        return null;
      }

      debugPrint('🕵️‍♂️ Starting Anonymous Sign-In...');
      final UserCredential userCredential = await _auth.signInAnonymously();

      debugPrint(
          '✅ Anonymous Sign-In successful (uid: ${userCredential.user?.uid})');

      // Save data locally just like we do for Google Auth
      await _saveUserData(userCredential.user);

      // Save Firebase ID token
      final String? idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        await SecureStorageService.saveAccessToken(idToken);
      }

      // Sync with backend (blocking to ensure mapping exists)
      try {
        await syncWithBackend();
      } catch (e) {
        debugPrint('⚠️ Sync failed after sign-in: $e');
      }

      await StorageService.setLoggedOutLocally(false);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Auth Error (Anonymous): ${e.code} - ${e.message}');
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('❌ Anonymous Sign-In Error: $e');
      throw Exception('Failed to sign in anonymously: $e');
    }
  }

  // ==========================================================================
  // Google Sign-In & Linking
  // ==========================================================================

  /// Link Anonymous account to Google Account
  /// Use this when transitioning an anonymous user to a permanent account
  static Future<UserCredential?> linkWithGoogle() async {
    try {
      debugPrint('🔗 Starting Account Linking with Google...');

      if (currentUser == null) {
        throw Exception("No user is currently signed in to link.");
      }

      if (!currentUser!.isAnonymous) {
        debugPrint(
            '⚠️ User is already NOT anonymous. Falling back to Google Sign-In.');
        return await signInWithGoogle();
      }

      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint('⚠️ Google Sign-In cancelled by user during linking');
        return null; // Return null if user cancels
      }

      debugPrint('✅ Google account selected for linking: ${googleUser.email}');

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint(
          '🔑 Linking credential with current Firebase anonymous account...');

      UserCredential userCredential;
      try {
        // **Critical Step**: Link the Google credential to the CURRENT anonymous user
        userCredential = await currentUser!.linkWithCredential(credential);
        debugPrint('✅ Account successfully linked! User is now upgraded.');
        
        // Sync the successfully linked account with the backend using the specific link endpoint
        try {
          // Note: we'll call save user data below
          await ApiService.authLink();
        } catch (e) {
          debugPrint('⚠️ Link sync failed: $e');
        }
      } on FirebaseAuthException catch (linkError) {
        if (linkError.code == 'credential-already-in-use') {
          debugPrint('🔄 Credential already in use. Switching to direct sign-in without prompting again...');
          // The Google account is already tied to another Firebase user.
          // Since we already have the credential from Google, just sign them into that Firebase user directly!
          userCredential = await _auth.signInWithCredential(credential);
          debugPrint('✅ Direct sign-in successful after link fallback.');
          
          // Because we signed in instead of linking, we must do standard sync
          await syncWithBackend();
        } else {
          rethrow;
        }
      }

      // Update stored user data with new Google info
      await _saveUserData(userCredential.user);

      // Save new Firebase ID token
      final String? idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        await SecureStorageService.saveAccessToken(idToken);
      }

      await StorageService.setLoggedOutLocally(false);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Linking/Auth Error: ${e.code} - ${e.message}');
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('❌ Google Linking Error: $e');
      throw Exception('Failed to link account with Google: $e');
    }
  }

  /// Sign in with Google (Use when NO user is signed in)
  static Future<UserCredential?> signInWithGoogle() async {
    try {
      debugPrint('🔐 Starting Google Sign-In...');

      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        debugPrint('⚠️ Google Sign-In cancelled by user');
        return null;
      }

      debugPrint('✅ Google account selected: ${googleUser.email}');

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint('🔑 Authenticating with Firebase...');

      // Sign in to Firebase
      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      debugPrint('✅ Firebase authentication successful');

      // Save user data to secure storage
      await _saveUserData(userCredential.user);

      // Save Firebase ID token
      final String? idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        await SecureStorageService.saveAccessToken(idToken);
      }

      // Sync with backend (blocking)
      await syncWithBackend();

      await StorageService.setLoggedOutLocally(false);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('❌ Google Sign-In Error: $e');
      throw Exception('Failed to sign in with Google: $e');
    }
  }

  // ==========================================================================
  // Apple Sign-In & Linking
  // ==========================================================================

  /// Link Anonymous account to Apple Account
  static Future<UserCredential?> linkWithApple() async {
    try {
      debugPrint('🔗 Starting Account Linking with Apple...');

      if (currentUser == null) {
        throw Exception("No user is currently signed in to link.");
      }

      if (!currentUser!.isAnonymous) {
        debugPrint(
            '⚠️ User is already NOT anonymous. Falling back to Apple Sign-In.');
        return await signInWithApple();
      }

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      debugPrint('🔑 Linking credential with current Firebase anonymous account...');
      final UserCredential userCredential =
          await currentUser!.linkWithCredential(oauthCredential);

      debugPrint('✅ Account successfully linked! User is now upgraded.');

      await _saveUserData(userCredential.user);

      final String? idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        await SecureStorageService.saveAccessToken(idToken);
      }

      // Sync the successfully linked account with the backend using the specific link endpoint
      try {
        await ApiService.authLink();
      } catch (e) {
        debugPrint('⚠️ Link sync failed: $e');
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Linking Error: ${e.code} - ${e.message}');
      if (e.code == 'credential-already-in-use') {
        throw Exception(
            'This Apple account is already linked to another user. Please sign in directly.');
      }
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('❌ Apple Linking Error: $e');
      throw Exception('Failed to link account with Apple: $e');
    }
  }

  /// Sign in with Apple (Use when NO user is signed in)
  static Future<UserCredential?> signInWithApple() async {
    try {
      debugPrint('🔐 Starting Apple Sign-In...');

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      debugPrint('🔑 Authenticating with Firebase...');
      final UserCredential userCredential =
          await _auth.signInWithCredential(oauthCredential);

      debugPrint('✅ Firebase authentication successful');
      await _saveUserData(userCredential.user);

      final String? idToken = await userCredential.user?.getIdToken();
      if (idToken != null) {
        await SecureStorageService.saveAccessToken(idToken);
      }

      try {
        await syncWithBackend();
      } catch (e) {
        debugPrint('⚠️ Sync failed after Apple sign-in: $e');
      }
      return userCredential;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      throw _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('❌ Apple Sign-In Error: $e');
      throw Exception('Failed to sign in with Apple: $e');
    }
  }

  /// Save user data to secure storage
  static Future<void> _saveUserData(User? user) async {
    if (user == null) return;

    try {
      await SecureStorageService.saveUserId(user.uid);

      if (user.email != null) {
        await SecureStorageService.saveUserEmail(user.email!);
      }

      if (user.displayName != null) {
        await SecureStorageService.saveUserName(user.displayName!);
      }

      if (user.photoURL != null) {
        await SecureStorageService.saveUserPhotoUrl(user.photoURL!);
      }

      debugPrint('✅ User data saved to secure storage');
    } catch (e) {
      debugPrint('❌ Error saving user data: $e');
    }
  }

  // ==========================================================================
  // Backend Synchronization
  // ==========================================================================

  /// Sync Firebase user with Exam App backend
  /// Returns [true] if sync successful or already synced with ID
  static Future<bool> syncWithBackend() async {
    try {
      debugPrint('🔄 Syncing user identity with backend auth/sync...');
      final response = await ApiClient().post(ApiConfig.authSyncEndpoint);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        if (data != null) {
          // Extract backend user ID
          String? backendUserId;
          if (data['userId'] != null && data['userId'] != 'null') {
            backendUserId = data['userId'].toString();
            await SecureStorageService.saveBackendUserId(backendUserId);
            debugPrint('✅ Backend User ID saved: $backendUserId');
          }

          // Extract and save token if provided
          if (data['token'] != null && data['token'] != 'null') {
            await SecureStorageService.saveAccessToken(data['token'].toString());
            debugPrint('✅ New Access Token saved from sync');
          }

          if (backendUserId != null) {
            debugPrint('✅ Successfully synced with backend.');
            
            // Check for user role
            final dynamic roleData = data['roles'] ?? data['role'];
            bool hasUserRole = false;
            if (roleData is List) {
              hasUserRole = roleData.contains('user');
            } else if (roleData is String) {
              hasUserRole = roleData == 'user';
            }
            await SecureStorageService.saveHasUserRole(hasUserRole);
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      debugPrint('❌ Failed to sync user with backend: $e');
      return false;
    }
  }


  // ==========================================================================
  // Sign Out
  // ==========================================================================

  /// Sign out from Firebase and Google
  static Future<void> signOut() async {
    try {
      debugPrint('🚪 Signing out...');

      // Always sign out from Firebase EXCEPT when user is Anonymous,
      // so guest UID can persist locally for reinstall/pseudo-logout.
      try {
        if (currentUser != null && currentUser!.isAnonymous) {
          debugPrint('✅ Preserving anonymous Firebase session for pseudo-logout');
        } else {
          await _auth.signOut();
          debugPrint('✅ Firebase signed out');
        }
      } catch (e) {
        debugPrint('⚠️ Firebase signOut error (continuing): $e');
      }

      // Also clear any cached Google session so the account picker appears
      try {
        await _googleSignIn.signOut();
        debugPrint('✅ Google signed out');
      } catch (e) {
        debugPrint('⚠️ Google signOut error (non-critical): $e');
      }

      // Clear secure storage and shared preferences
      await SecureStorageService.clearAll();
      await StorageService.clearAll();
      
      // Specifically mark this device as locally logged out
      await StorageService.setLoggedOutLocally(true);

      debugPrint('✅ Sign out successful');

    } catch (e) {
      debugPrint('❌ Sign out error: $e');
      throw Exception('Failed to sign out: $e');
    }
  }

  // ==========================================================================
  // Token Management
  // ==========================================================================

  /// Get current Firebase ID token
  static Future<String?> getIdToken({bool forceRefresh = false}) async {
    try {
      final user = currentUser;
      if (user == null) return null;

      final token = await user.getIdToken(forceRefresh);

      if (token != null && forceRefresh) {
        // Update stored token if forcefully refreshed
        await SecureStorageService.saveAccessToken(token);
      }

      return token;
    } catch (e) {
      debugPrint('❌ Error getting ID token: $e');
      return null;
    }
  }

  /// Refresh ID token
  static Future<String?> refreshIdToken() async {
    return await getIdToken(forceRefresh: true);
  }

  // ==========================================================================
  // User Information
  // ==========================================================================

  /// Get user display name
  static String? get userDisplayName => currentUser?.displayName;

  /// Get user email
  static String? get userEmail => currentUser?.email;

  /// Get user photo URL
  static String? get userPhotoUrl => currentUser?.photoURL;

  /// Get user ID
  static String? get userId => currentUser?.uid;

  // ==========================================================================
  // Error Handling
  // ==========================================================================

  /// Handle Firebase Auth exceptions
  static Exception _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return Exception(
          'An account already exists with the same email address but different sign-in credentials.',
        );
      case 'invalid-credential':
        return Exception('The credential is malformed or has expired.');
      case 'operation-not-allowed':
        return Exception('Google sign-in is not enabled for this app.');
      case 'user-disabled':
        return Exception('This user account has been disabled.');
      case 'user-not-found':
        return Exception('No user found with this credential.');
      case 'wrong-password':
        return Exception('Invalid password.');
      case 'invalid-verification-code':
        return Exception('The verification code is invalid.');
      case 'invalid-verification-id':
        return Exception('The verification ID is invalid.');
      case 'network-request-failed':
        return Exception(
          'Network error. Please check your internet connection and try again.',
        );
      case 'credential-already-in-use':
        return Exception(
          'This account is already linked to another user. Please log out and sign in directly with that account.',
        );
      case 'provider-already-linked':
        return Exception('This provider has already been linked to the user.');
      default:
        return Exception('Authentication failed: ${e.message}');
    }
  }

  // ==========================================================================
  // Session Check
  // ==========================================================================

  /// Check if current session is valid
  static Future<bool> isSessionValid() async {
    try {
      if (!isLoggedIn) return false;

      // Try to get a fresh token
      final token = await getIdToken();
      return token != null;
    } catch (e) {
      debugPrint('❌ Session validation error: $e');
      return false;
    }
  }

  /// Initialize auth listener
  static void initializeAuthListener() {
    _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        debugPrint('👤 User is signed out');
      } else {
        debugPrint('👤 User is signed in: ${user.email}');
      }
    });
  }
}

