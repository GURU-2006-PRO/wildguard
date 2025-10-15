import '../config/environment.dart';
import 'package:mongo_dart/mongo_dart.dart';

class DatabaseService {
  late Db _db;
  
  Future<void> connect() async {
    try {
      _db = await Db.create(Environment.instance.mongoDbUri);
      await _db.open();
      print('Connected to MongoDB');
    } catch (e) {
      print('Failed to connect to MongoDB: $e');
      rethrow;
    }
  }

  DbCollection get users => _db.collection('users');
  DbCollection get locations => _db.collection('locations');
  DbCollection get incidents => _db.collection('incidents');
  DbCollection get alerts => _db.collection('alerts');
  
  Future<void> close() async {
    await _db.close();
  }
}