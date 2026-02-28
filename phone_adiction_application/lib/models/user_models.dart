import 'package:hive_ce/hive.dart';

part 'user_models.g.dart';

@HiveType(typeId: 10)
enum UserType {
  @HiveField(0)
  child,
  @HiveField(1)
  personal,
}

@HiveType(typeId: 11)
class AppUser {
  @HiveField(0)
  final String id; // Unique user ID

  @HiveField(1)
  final String firstName;

  @HiveField(2)
  final String lastName;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final DateTime dateOfBirth;

  @HiveField(5)
  final UserType userType;

  @HiveField(7)
  final String? generatedUUID; // For personal accounts if needed

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final DateTime updatedAt;

  @HiveField(10)
  final bool isActive;

  /// 6-digit PIN hash (only for child accounts)
  @HiveField(11)
  final String? pinHash;

  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.dateOfBirth,
    required this.userType,
    this.generatedUUID,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.pinHash,
  });

  String get fullName => '$firstName $lastName';

  bool get isChild => userType == UserType.child;

  bool get isPersonal => userType == UserType.personal;

  AppUser copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    DateTime? dateOfBirth,
    UserType? userType,
    String? parentUUID,
    String? generatedUUID,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? pinHash,
  }) {
    return AppUser(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      userType: userType ?? this.userType,
      generatedUUID: generatedUUID ?? this.generatedUUID,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      pinHash: pinHash ?? this.pinHash,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'userType': userType.name,
      'generatedUUID': generatedUUID,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isActive': isActive,
      'pinHash': pinHash,
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      userType: UserType.values.firstWhere((e) => e.name == json['userType']),
      generatedUUID: json['generatedUUID'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isActive: json['isActive'] ?? true,
      pinHash: json['pinHash'],
    );
  }
}

@HiveType(typeId: 12)
class UserSession {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String sessionId;

  @HiveField(2)
  final DateTime loginTime;

  @HiveField(3)
  final DateTime? logoutTime;

  @HiveField(4)
  final bool isActive;

  UserSession({
    required this.userId,
    required this.sessionId,
    required this.loginTime,
    this.logoutTime,
    this.isActive = true,
  });

  UserSession copyWith({
    String? userId,
    String? sessionId,
    DateTime? loginTime,
    DateTime? logoutTime,
    bool? isActive,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      sessionId: sessionId ?? this.sessionId,
      loginTime: loginTime ?? this.loginTime,
      logoutTime: logoutTime ?? this.logoutTime,
      isActive: isActive ?? this.isActive,
    );
  }
}
