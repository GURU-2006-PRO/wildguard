import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'src/config/env.dart';
import 'src/routes/api_routes.dart';
import 'src/services/database_service.dart';

void main() async {
  // Load environment variables
  await loadEnv();
  
  // Initialize database connection
  final db = DatabaseService();
  await db.connect();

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
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await serve(handler, InternetAddress.anyIPv4, port);
  print('Server listening on port ${server.port}');
}

Middleware handleCors() {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type',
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