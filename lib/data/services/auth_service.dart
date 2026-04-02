import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _userBoxName = 'userBox';
  static const String _institutionBoxName = 'institutionBox';

  static const _secureStorage = FlutterSecureStorage();

  // Keys for secure storage
  static const String _tokenKey = 'session_token';
  static const String _expiryKey = 'session_expiry';
  static const String _roleKey = 'user_role';
  static const String _userIdKey = 'user_id';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_userBoxName);
    await Hive.openBox(_institutionBoxName);
  }

  // Mock Institution Database (as per PRD detection logic)
  static const List<Map<String, String>> _institutions = [
    {'name': 'Greenwood International', 'type': 'school', 'code': 'SCH001'},
    {'name': 'Sunrise Public School', 'type': 'school', 'code': 'SCH002'},
    {'name': 'City Technical College', 'type': 'college', 'code': 'COL999'},
    {'name': 'St. Xavier University', 'type': 'college', 'code': 'COL888'},
  ];

  // Validate Institution
  Map<String, String>? validateInstitution(String input) {
    for (var inst in _institutions) {
      if (inst['name']!.toLowerCase() == input.toLowerCase() ||
          inst['code']!.toLowerCase() == input.toLowerCase()) {
        return inst;
      }
    }
    return null;
  }

  Future<AuthResult> login(
    String role,
    String credential,
    String password,
  ) async {
    // Hardcoded mock accounts for demo
    if (role == 'student' &&
        credential == 'student@gmail.com' &&
        password == 'student123') {
      return _createSession(
        UserModel(
          name: 'Student Demo',
          email: 'student@gmail.com',
          username: 'student',
          phone: '1234567890',
          role: 'student',
          institutionType: 'school',
          institutionName: 'Greenwood International',
          enrollmentId: 'STD_DEMO',
          hashedPassword: '',
        ),
      );
    }

    if (role == 'parent' &&
        credential == 'parent@gmail.com' &&
        password == 'parent123') {
      return _createSession(
        UserModel(
          name: 'Parent Demo',
          email: 'parent@gmail.com',
          username: 'parent',
          phone: '0987654321',
          role: 'parent',
          institutionType: 'school',
          institutionName: 'Greenwood International',
          enrollmentId: 'PRN_DEMO',
          childEnrollmentId: 'STD_DEMO',
          hashedPassword: '',
        ),
      );
    }

    final userBox = Hive.box(_userBoxName);

    // Find user by credential (email, username, phone, or enrollmentId)
    UserModel? foundUser;
    for (var item in userBox.values) {
      final user = UserModel.fromJson(Map<String, dynamic>.from(item));
      if (user.role == role &&
          (user.email == credential ||
              user.username == credential ||
              user.phone == credential ||
              user.enrollmentId == credential)) {
        foundUser = user;
        break;
      }
    }

    if (foundUser == null) {
      return AuthResult(success: false, message: 'Invalid credentials');
    }

    // Verify password with bcrypt (pure Dart)
    final isValid = BCrypt.checkpw(password, foundUser.hashedPassword);

    if (!isValid) {
      return AuthResult(success: false, message: 'Invalid credentials');
    }

    return _createSession(foundUser);
  }

  Future<AuthResult> signup(UserModel user, String plainPassword) async {
    final userBox = Hive.box(_userBoxName);

    // Check if enrollmentId already exists
    if (userBox.containsKey(user.enrollmentId)) {
      return AuthResult(
        success: false,
        message: 'Enrollment ID already registered',
      );
    }

    // Hash the password
    final hashed = hashPassword(plainPassword);
    final userWithHash = user.copyWith(hashedPassword: hashed);

    await userBox.put(user.enrollmentId, userWithHash.toJson());

    return _createSession(userWithHash);
  }

  Future<AuthResult> _createSession(UserModel user) async {
    final token = const Uuid().v4();
    final expiry = DateTime.now().add(const Duration(days: 30));

    await _secureStorage.write(key: _tokenKey, value: token);
    await _secureStorage.write(
      key: _expiryKey,
      value: expiry.toIso8601String(),
    );
    await _secureStorage.write(key: _roleKey, value: user.role);
    await _secureStorage.write(key: _userIdKey, value: user.enrollmentId);

    return AuthResult(success: true, user: user);
  }

  Future<void> logout() async {
    await _secureStorage.deleteAll();
    final userBox = Hive.box(_userBoxName);
    await userBox.clear();
  }

  Future<UserModel?> getCurrentUser() async {
    final token = await _secureStorage.read(key: _tokenKey);
    if (token == null) return null;

    final expiryStr = await _secureStorage.read(key: _expiryKey);
    if (expiryStr != null) {
      final expiry = DateTime.parse(expiryStr);
      if (DateTime.now().isAfter(expiry)) {
        await logout();
        return null;
      }
    }

    final userId = await _secureStorage.read(key: _userIdKey);
    if (userId == null) return null;

    final userBox = Hive.box(_userBoxName);
    final userData = userBox.get(userId);
    if (userData == null) return null;

    return UserModel.fromJson(Map<String, dynamic>.from(userData));
  }

  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(key: _tokenKey);
    return token != null;
  }

  // Internal helper for hashing — synchronous with bcrypt package
  static String hashPassword(String password) {
    final salt = BCrypt.gensalt(logRounds: 10);
    return BCrypt.hashpw(password, salt);
  }
}

class AuthResult {
  final bool success;
  final String? message;
  final UserModel? user;

  AuthResult({required this.success, this.message, this.user});
}
