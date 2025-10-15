import 'package:firebase_admin/firebase_admin.dart';
import '../config/environment.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  static FirebaseService get instance => _instance;
  late Auth _auth;

  FirebaseService._internal();

  Future<void> initialize() async {
    final cert = {
      "type": "service_account",
      "project_id": Environment.instance.firebaseProjectId,
      // Add other credentials from your service account JSON
    };

    final app = FirebaseAdmin.instance.initializeApp(
      AppOptions(
        credential: ServiceAccountCredential(cert),
        projectId: Environment.instance.firebaseProjectId,
      ),
    );
    
    _auth = app.auth();
  }

  Future<UserRecord> createUser(String email, String password) async {
    try {
      final userRecord = await _auth.createUser(
        CreateUserRequest(
          email: email,
          password: password,
          emailVerified: false,
          disabled: false,
        ),
      );
      return userRecord;
    } catch (e) {
      print('Error creating Firebase user: $e');
      rethrow;
    }
  }

  Future<UserRecord> verifyToken(String idToken) async {
    try {
      final decodedToken = await _auth.verifyIdToken(idToken);
      return await _auth.getUser(decodedToken.uid);
    } catch (e) {
      print('Error verifying Firebase token: $e');
      rethrow;
    }
  }
}