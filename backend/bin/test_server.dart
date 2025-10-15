import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import '../src/config/environment.dart';
import '../src/routes/api_routes.dart';
import '../src/services/database_service.dart';

void main() async {
  // Load environment variables
  await Environment.instance.load();
  
  // Initialize Firebase
  await FirebaseService.instance.initialize();
  
  // Initialize database with test data
  final db = DatabaseService();
  await db.connect();
  await _seedTestData(db);

  // Create router
  final app = Router();
  
  // Initialize API routes
  final apiRoutes = ApiRoutes(db);
  app.mount('/api/', apiRoutes.router);

  // Create handler
  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(handleCors())
      .addHandler(app);

  // Start server
  final port = int.parse(Environment.instance.port);
  final server = await serve(handler, InternetAddress.anyIPv4, port);
  print('Test server running on http://localhost:${server.port}');
  print('Use the following test credentials:');
  print('Email: ranger@example.com');
  print('Password: password123');
}

Future<void> _seedTestData(DatabaseService db) async {
  // Clear existing data
  await db.users.drop();
  await db.locations.drop();
  await db.incidents.drop();
  await db.alerts.drop();

  // Add test user
  await db.users.insert({
    'email': 'ranger@example.com',
    'password': 'hashed_password123', // In real app, use proper password hashing
    'name': 'Test Ranger',
    'role': 'ranger',
    'created_at': DateTime.now().toIso8601String(),
  });

  // Add test location
  await db.locations.insert({
    'userId': 'test_user_id',
    'latitude': 20.1234,
    'longitude': 79.5678,
    'timestamp': DateTime.now().toIso8601String(),
    'accuracy': 10.0,
    'altitude': 450.0,
  });

  print('Test data seeded successfully');
}

Middleware handleCors() {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
  };

  return createMiddleware(
    requestHandler: (request) {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: corsHeaders);
      }
      return null;
    },
    responseHandler: (response) {
      return response.change(headers: corsHeaders);
    },
  );
}