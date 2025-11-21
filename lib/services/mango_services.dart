import 'package:mongo_dart/mongo_dart.dart';

class MongoService {
  static Db? _db;
  static DbCollection? _userCollection;

  static const String _connectionString =
      'mongodb+srv://arunkgudagi77_db_user:De9j9O5V8DgvbTNC@cluster0.rs5yuti.mongodb.net/';

  static Future<void> connect() async {
    try {
      _db = await Db.create(_connectionString);
      await _db!.open();
      _userCollection = _db!.collection('users');
      print('Connected to MongoDB');
    } catch (e) {
      print('Error connecting to MongoDB: $e');
      rethrow;
    }
  }

  static Future<bool> registerUser(String email, String password) async {
    try {
      if (_userCollection == null) await connect();

      // Check if user already exists
      final existingUser = await _userCollection!.findOne(where.eq('email', email));
      if (existingUser != null) {
        return false; // User already exists
      }

      // Insert new user
      await _userCollection!.insert({
        'email': email,
        'password': password, // In production, hash this!
        'createdAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error registering user: $e');
      return false;
    }
  }

  static Future<bool> loginUser(String email, String password) async {
    try {
      if (_userCollection == null) await connect();

      final user = await _userCollection!.findOne(
        where.eq('email', email).eq('password', password),
      );
      return user != null;
    } catch (e) {
      print('Error logging in: $e');
      return false;
    }
  }

  static Future<void> close() async {
    await _db?.close();
  }
}
