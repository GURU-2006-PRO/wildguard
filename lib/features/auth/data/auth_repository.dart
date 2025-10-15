import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/user_model.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/logger.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        await _updateLastLogin(credential.user!.uid);
        return await getUserData(credential.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e, stackTrace) {
      AppLogger.error('Sign in error: ${e.code}', e, stackTrace);
      throw _handleAuthException(e);
    }
  }

  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phoneNumber,
    String? village,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final user = UserModel(
          id: credential.user!.uid,
          email: email,
          name: name,
          role: role,
          phoneNumber: phoneNumber,
          village: village,
          createdAt: DateTime.now(),
          lastLoginAt: DateTime.now(),
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(user.id)
            .set(user.toJson());

        await credential.user!.updateDisplayName(name);
        return user;
      }
      return null;
    } on FirebaseAuthException catch (e, stackTrace) {
      AppLogger.error('Sign up error: ${e.code}', e, stackTrace);
      throw _handleAuthException(e);
    }
  }

  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e, stackTrace) {
      AppLogger.error('Error getting user data', e, stackTrace);
      return null;
    }
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update(data);
      AppLogger.info('User data updated');
    } catch (e, stackTrace) {
      AppLogger.error('Error updating user data', e, stackTrace);
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      AppLogger.info('User signed out');
    } catch (e, stackTrace) {
      AppLogger.error('Error signing out', e, stackTrace);
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      AppLogger.info('Password reset email sent to $email');
    } on FirebaseAuthException catch (e, stackTrace) {
      AppLogger.error('Password reset error: ${e.code}', e, stackTrace);
      throw _handleAuthException(e);
    }
  }

  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({'lastLoginAt': FieldValue.serverTimestamp()});
    } catch (e, stackTrace) {
      AppLogger.error('Error updating last login', e, stackTrace);
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Invalid email address';
      case 'weak-password':
        return 'Password is too weak';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Authentication error: ${e.message}';
    }
  }
}
