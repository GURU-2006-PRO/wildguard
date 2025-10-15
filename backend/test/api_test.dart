import 'package:test/test.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_test_handler/shelf_test_handler.dart';
import '../src/routes/api_routes.dart';
import '../src/services/database_service.dart';

void main() {
  late ShelfTestClient client;
  late DatabaseService db;

  setUp(() async {
    // Initialize test database
    db = DatabaseService();
    await db.connect();
    
    // Create test client
    final apiRoutes = ApiRoutes(db);
    final handler = Pipeline()
        .addMiddleware(logRequests())
        .addHandler(apiRoutes.router);
        
    client = await ShelfTestClient.create(handler);
  });

  tearDown(() async {
    await client.close();
    await db.close();
  });

  group('Authentication Tests', () {
    test('POST /auth/register - should register new user', () async {
      final response = await client.post(
        '/auth/register',
        body: {
          'email': 'test@example.com',
          'password': 'password123',
          'name': 'Test User',
          'role': 'ranger'
        },
      );
      
      expect(response.statusCode, equals(201));
      final body = response.json;
      expect(body['token'], isNotNull);
      expect(body['userData']['email'], equals('test@example.com'));
    });

    test('POST /auth/login - should login existing user', () async {
      final response = await client.post(
        '/auth/login',
        body: {
          'email': 'test@example.com',
          'password': 'password123',
        },
      );
      
      expect(response.statusCode, equals(200));
      final body = response.json;
      expect(body['token'], isNotNull);
    });
  });

  group('Location Tests', () {
    String authToken;

    setUp(() async {
      // Login to get auth token
      final loginResponse = await client.post(
        '/auth/login',
        body: {
          'email': 'test@example.com',
          'password': 'password123',
        },
      );
      authToken = loginResponse.json['token'];
    });

    test('POST /locations - should update location', () async {
      final response = await client.post(
        '/v1/locations',
        headers: {'Authorization': 'Bearer $authToken'},
        body: {
          'latitude': 20.1234,
          'longitude': 79.5678,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      
      expect(response.statusCode, equals(201));
    });

    test('GET /locations/nearby - should get nearby locations', () async {
      final response = await client.get(
        '/v1/locations/nearby?lat=20.1234&lon=79.5678&radius=5',
        headers: {'Authorization': 'Bearer $authToken'},
      );
      
      expect(response.statusCode, equals(200));
      final body = response.json;
      expect(body, isList);
    });
  });
}