import '../config/environment.dart';
import 'package:shelf/shelf.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

Middleware authMiddleware = (Handler innerHandler) {
  return (Request request) async {
    // Get the authorization header
    final authHeader = request.headers['authorization'];
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return Response.unauthorized('No valid token provided');
    }

    final token = authHeader.substring(7);
    try {
      // Verify the Firebase token
      final userRecord = await FirebaseService.instance.verifyToken(token);
      
      // Add user info to request context
      // Get user data from MongoDB
      final user = await DatabaseService().users.findOne({
        'firebase_uid': userRecord.uid
      });

      if (user == null) {
        return Response.unauthorized('User not found');
      }

      final updatedRequest = request.change(context: {
        'userId': user['_id'],
        'firebase_uid': userRecord.uid,
        'role': user['role'],
      });
      
      return await innerHandler(updatedRequest);
    } catch (e) {
      return Response.unauthorized('Invalid token');
    }
  };
};