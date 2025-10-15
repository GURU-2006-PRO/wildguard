import 'dart:io';
import 'package:dotenv/dotenv.dart';

Future<void> loadEnv() async {
  final env = DotEnv()..load();
  
  // Set default values if not provided in .env
  final envVars = {
    'PORT': env['PORT'] ?? '8080',
    'MONGODB_URI': env['MONGODB_URI'] ?? 'mongodb://localhost:27017/tadoba_forest',
    'JWT_SECRET': env['JWT_SECRET'] ?? 'your-secret-key',
    'FIREBASE_PROJECT_ID': env['FIREBASE_PROJECT_ID'] ?? '',
  });
}