import 'package:dotenv/dotenv.dart';

class Environment {
  static final Environment _instance = Environment._internal();
  static Environment get instance => _instance;

  late String port;
  late String mongoDbUri;
  late String jwtSecret;
  late String firebaseProjectId;

  Environment._internal();

  Future<void> load() async {
    final env = DotEnv()..load();
    
    port = env['PORT'] ?? '8080';
    mongoDbUri = env['MONGODB_URI'] ?? 'mongodb://localhost:27017/tadoba_forest';
    jwtSecret = env['JWT_SECRET'] ?? 'your-secret-key';
    firebaseProjectId = env['FIREBASE_PROJECT_ID'] ?? '';
  }
}