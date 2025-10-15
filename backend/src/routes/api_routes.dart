import 'dart:convert';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart';
import '../services/database_service.dart';
import '../middleware/auth_middleware.dart';

class ApiRoutes {
  final DatabaseService _db;
  
  ApiRoutes(this._db);

  Router get router {
    final router = Router();

    // Auth routes
    router.post('/auth/login', _handleLogin);
    router.post('/auth/register', _handleRegister);
    
    // Protected routes - we'll add middleware in the handler
    final protectedRouter = _protectedRoutes;
    router.mount('/v1/', (Request request) async {
      // Apply auth middleware
      final handler = Pipeline()
          .addMiddleware(authMiddleware)
          .addHandler(protectedRouter);
      return await handler(request);
    });
    
    return router;
  }

  Router get _protectedRoutes {
    final router = Router();
    
    // Location routes
    router.post('/locations', _handleLocationUpdate);
    router.get('/locations/nearby', _handleGetNearbyLocations);
    
    // Incident routes
    router.post('/incidents', _handleReportIncident);
    router.get('/incidents', _handleGetIncidents);
    
    // Alert routes
    router.post('/alerts', _handleCreateAlert);
    router.get('/alerts', _handleGetAlerts);
    
    return router;
  }

  Future<Response> _handleLogin(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);
      
      // First verify the Firebase ID token
      final userRecord = await FirebaseService.instance.verifyToken(data['idToken']);
      
      // Get user from MongoDB using Firebase UID
      final user = await _db.users.findOne({
        'firebase_uid': userRecord.uid,
      });

      if (user == null) {
        return Response.unauthorized('User not found');
      }
      
      // Create a new custom token for continued use
      final customToken = await FirebaseService.instance._auth.createCustomToken(userRecord.uid);
      
      return Response.ok(
        jsonEncode({
          'token': customToken,
          'userData': user,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleRegister(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload) as Map<String, dynamic>;
      
      // Check if user already exists in MongoDB
      final existingUser = await _db.users.findOne({'email': data['email']});
      if (existingUser != null) {
        return Response(409,
          body: jsonEncode({'error': 'User already exists'}),
          headers: {'content-type': 'application/json'},
        );
      }
      
      // Create user in Firebase
      final firebaseUser = await FirebaseService.instance.createUser(
        data['email'] as String,
        data['password'] as String,
      );
      
      // Create user in MongoDB
      final user = <String, dynamic>{
        ...Map<String, dynamic>.from(data)..remove('password'), // Don't store password
        'firebase_uid': firebaseUser.uid,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      await _db.users.insert(user);
      
      // Get Firebase ID token
      final customToken = await FirebaseService.instance._auth.createCustomToken(firebaseUser.uid);
      
      return Response(201,
        body: jsonEncode({
          'token': customToken,
          'userData': user,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleLocationUpdate(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);
      final userId = request.context['userId'];
      
      final location = <String, dynamic>{
        ...Map<String, dynamic>.from(data),
        'userId': userId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      await _db.locations.insert(location);
      
      return Response(201,
        body: jsonEncode({'message': 'Location updated successfully'}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleGetNearbyLocations(Request request) async {
    try {
      final lat = double.parse(request.url.queryParameters['lat'] ?? '0');
      final lon = double.parse(request.url.queryParameters['lon'] ?? '0');
      final radius = double.parse(request.url.queryParameters['radius'] ?? '5');
      
      // In production, use proper geospatial queries
      final locations = await _db.locations.find().toList();
      
      return Response.ok(
        jsonEncode(locations),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleReportIncident(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);
      final userId = request.context['userId'];
      
      final incident = <String, dynamic>{
        ...Map<String, dynamic>.from(data),
        'userId': userId,
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'reported',
      };
      
      await _db.incidents.insert(incident);
      
      return Response(201,
        body: jsonEncode({'message': 'Incident reported successfully'}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleGetIncidents(Request request) async {
    try {
      final incidents = await _db.incidents.find().toList();
      
      return Response.ok(
        jsonEncode(incidents),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleCreateAlert(Request request) async {
    try {
      final payload = await request.readAsString();
      final data = jsonDecode(payload);
      final userId = request.context['userId'];
      
      final alert = <String, dynamic>{
        ...Map<String, dynamic>.from(data),
        'senderId': userId,
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'active',
      };
      
      await _db.alerts.insert(alert);
      
      return Response(201,
        body: jsonEncode({'message': 'Alert created successfully'}),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  Future<Response> _handleGetAlerts(Request request) async {
    try {
      final alerts = await _db.alerts.find().toList();
      
      return Response.ok(
        jsonEncode(alerts),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': e.toString()}),
        headers: {'content-type': 'application/json'},
      );
    }
  }
}