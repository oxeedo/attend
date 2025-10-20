class Student {
  final String id;
  final String studentId;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phoneNumber;
  final String department;
  final String course;
  final int year;
  final String? section;
  final String? profileImage;
  final bool isActive;
  final DateTime enrollmentDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Student({
    required this.id,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phoneNumber,
    required this.department,
    required this.course,
    required this.year,
    this.section,
    this.profileImage,
    this.isActive = true,
    required this.enrollmentDate,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  
  String get academicInfo => '$department - $course (Year $year${section != null ? ', Section $section' : ''})';

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['_id'] ?? json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      department: json['department'] ?? '',
      course: json['course'] ?? '',
      year: json['year'] ?? 1,
      section: json['section'],
      profileImage: json['profileImage'],
      isActive: json['isActive'] ?? true,
      enrollmentDate: DateTime.parse(json['enrollmentDate'] ?? DateTime.now().toIso8601String()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'department': department,
      'course': course,
      'year': year,
      'section': section,
      'profileImage': profileImage,
      'isActive': isActive,
      'enrollmentDate': enrollmentDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Student copyWith({
    String? id,
    String? studentId,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? department,
    String? course,
    int? year,
    String? section,
    String? profileImage,
    bool? isActive,
    DateTime? enrollmentDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      department: department ?? this.department,
      course: course ?? this.course,
      year: year ?? this.year,
      section: section ?? this.section,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
