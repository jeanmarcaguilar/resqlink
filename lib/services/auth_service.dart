import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  FirebaseAuth? _auth;
  GoogleSignIn? _googleSignIn;
  FirebaseFirestore? _firestore;

  FirebaseAuth get auth {
    if (!kIsWeb && _auth == null) {
      _auth = FirebaseAuth.instance;
    }
    return _auth ?? (throw Exception('Firebase Auth not available on web'));
  }

  FirebaseFirestore get firestore {
    if (!kIsWeb && _firestore == null) {
      _firestore = FirebaseFirestore.instance;
    }
    return _firestore ?? (throw Exception('Firestore not available on web'));
  }

  GoogleSignIn get googleSignIn {
    if (!kIsWeb && _googleSignIn == null) {
      _googleSignIn = GoogleSignIn();
    }
    return _googleSignIn ?? (throw Exception('Google Sign-In not available on web'));
  }

  User? get currentUser {
    try {
      return auth.currentUser;
    } catch (e) {
      return null;
    }
  }

  Stream<User?> get authStateChanges {
    try {
      return auth.authStateChanges();
    } catch (e) {
      return const Stream.empty();
    }
  }

  // Email/Password Sign Up
  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final UserCredential userCredential =
          await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      await _createUserDocument(
        userCredential.user!,
        email,
        fullName,
        role,
      );

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Email/Password Sign In
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Google Sign In
  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) throw Exception('Google sign in cancelled');

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await auth.signInWithCredential(credential);

      // Check if user exists, if not create
      final userDoc = await firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        await _createUserDocument(
          userCredential.user!,
          userCredential.user!.email ?? '',
          userCredential.user!.displayName,
          UserRole.civilian,
        );
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Facebook Sign In
  Future<UserCredential> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();
      if (result.status == LoginStatus.cancelled) {
        throw Exception('Facebook sign in cancelled');
      }

      final OAuthCredential credential =
          FacebookAuthProvider.credential(result.accessToken!.tokenString);

      final UserCredential userCredential =
          await auth.signInWithCredential(credential);

      // Check if user exists, if not create
      final userDoc = await firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        await _createUserDocument(
          userCredential.user!,
          userCredential.user!.email ?? '',
          userCredential.user!.displayName,
          UserRole.civilian,
        );
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await Future.wait([
        auth.signOut(),
        googleSignIn.signOut(),
        FacebookAuth.instance.logOut(),
      ]);
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // Send Password Reset Email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Update User Profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      await auth.currentUser?.updateDisplayName(displayName);
      await auth.currentUser?.updatePhotoURL(photoURL);
    } catch (e) {
      throw Exception('Profile update failed: $e');
    }
  }

  // Get User Data
  Future<UserModel?> getUserData(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: $e');
    }
  }

  // Update User Data
  Future<void> updateUserData(UserModel user) async {
    try {
      await firestore
          .collection('users')
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user data: $e');
    }
  }

  // Private helper to create user document
  Future<void> _createUserDocument(
    User user,
    String email,
    String? fullName,
    UserRole role,
  ) async {
    final userModel = UserModel(
      id: user.uid,
      email: email,
      fullName: fullName,
      phoneNumber: user.phoneNumber,
      profileImageUrl: user.photoURL,
      role: role,
      isVerified: false,
      isOnDuty: false,
      createdAt: DateTime.now(),
      lastActiveAt: DateTime.now(),
    );

    await firestore
        .collection('users')
        .doc(user.uid)
        .set(userModel.toFirestore());
  }

  // Handle auth errors
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'No user found with this email';
        case 'wrong-password':
          return 'Wrong password provided';
        case 'email-already-in-use':
          return 'Email already in use';
        case 'invalid-email':
          return 'Invalid email address';
        case 'weak-password':
          return 'Password is too weak';
        case 'user-disabled':
          return 'User account has been disabled';
        case 'operation-not-allowed':
          return 'Operation not allowed';
        default:
          return 'An authentication error occurred';
      }
    }
    return 'An unexpected error occurred';
  }
}
