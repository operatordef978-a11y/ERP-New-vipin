import 'package:uuid/uuid.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String username;
  final String phone;
  final String role; // 'student' or 'parent'
  final String institutionType; // 'school' or 'college'
  final String institutionName;
  final String enrollmentId;
  final String hashedPassword;
  final String? childEnrollmentId; // parent only
  final bool rememberMe;
  final DateTime createdAt;

  UserModel({
    String? id,
    required this.name,
    required this.email,
    required this.username,
    required this.phone,
    required this.role,
    required this.institutionType,
    required this.institutionName,
    required this.enrollmentId,
    required this.hashedPassword,
    this.childEnrollmentId,
    this.rememberMe = false,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'username': username,
      'phone': phone,
      'role': role,
      'institutionType': institutionType,
      'institutionName': institutionName,
      'enrollmentId': enrollmentId,
      'hashedPassword': hashedPassword,
      'childEnrollmentId': childEnrollmentId,
      'rememberMe': rememberMe,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      phone: json['phone'] as String,
      role: json['role'] as String,
      institutionType: json['institutionType'] as String,
      institutionName: json['institutionName'] as String,
      enrollmentId: json['enrollmentId'] as String,
      hashedPassword: json['hashedPassword'] as String,
      childEnrollmentId: json['childEnrollmentId'] as String?,
      rememberMe: json['rememberMe'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? username,
    String? phone,
    String? role,
    String? institutionType,
    String? institutionName,
    String? enrollmentId,
    String? hashedPassword,
    String? childEnrollmentId,
    bool? rememberMe,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      institutionType: institutionType ?? this.institutionType,
      institutionName: institutionName ?? this.institutionName,
      enrollmentId: enrollmentId ?? this.enrollmentId,
      hashedPassword: hashedPassword ?? this.hashedPassword,
      childEnrollmentId: childEnrollmentId ?? this.childEnrollmentId,
      rememberMe: rememberMe ?? this.rememberMe,
      createdAt: createdAt,
    );
  }
}
