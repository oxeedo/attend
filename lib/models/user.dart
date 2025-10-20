// ...existing code...
class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;
  final String? department;
  final String? phoneNumber;
  final String? profileImage;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.department,
    this.phoneNumber,
    this.profileImage,
    this.isActive = true,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is int) {
      // assume milliseconds since epoch
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        // try parsing as int string
        final intVal = int.tryParse(value);
        if (intVal != null) return DateTime.fromMillisecondsSinceEpoch(intVal);
      }
    }
    return DateTime.now();
  }

  // Keep existing JSON factory for backward compatibility
  factory User.fromJson(Map<String, dynamic> json) {
    return User.fromMap(json);
  }

  // Add fromMap (used by provider) and make parsing robust
  factory User.fromMap(Map<String, dynamic> map) {
    final created =
        map['createdAt'] ??
        map['created_at'] ??
        map['created'] ??
        map['created_on'];
    final updated =
        map['updatedAt'] ??
        map['updated_at'] ??
        map['updated'] ??
        map['updated_on'];
    final lastLogin =
        map['lastLogin'] ?? map['last_login'] ?? map['lastLoggedIn'];

    return User(
      id: (map['_id'] ?? map['id'] ?? '').toString(),
      firstName:
          (map['firstName'] ?? map['first_name'] ?? map['firstname'] ?? '')
              .toString(),
      lastName: (map['lastName'] ?? map['last_name'] ?? map['lastname'] ?? '')
          .toString(),
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'teacher').toString(),
      department: map['department'] as String?,
      phoneNumber:
          map['phoneNumber'] ?? map['phone_number'] ?? map['phone'] as String?,
      profileImage:
          map['profileImage'] ??
          map['profile_image'] ??
          map['avatar'] as String?,
      isActive: (map['isActive'] ?? map['active'] ?? true) as bool,
      lastLogin: lastLogin != null ? _parseDate(lastLogin) : null,
      createdAt: _parseDate(created),
      updatedAt: _parseDate(updated),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'role': role,
      'department': department,
      'phoneNumber': phoneNumber,
      'profileImage': profileImage,
      'isActive': isActive,
      'lastLogin': lastLogin?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() => toJson();

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? role,
    String? department,
    String? phoneNumber,
    String? profileImage,
    bool? isActive,
    DateTime? lastLogin,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      lastLogin: lastLogin ?? this.lastLogin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $fullName)';
  }
}
// ...existing code...