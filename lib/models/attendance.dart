import 'student.dart';
import 'user.dart';

enum AttendanceStatus {
  present,
  absent,
  late,
  excused,
}

enum SessionType {
  lecture,
  lab,
  tutorial,
  seminar,
  exam,
}

class Attendance {
  final String id;
  final String studentId;
  final String courseId;
  final String instructorId;
  final DateTime date;
  final AttendanceStatus status;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? notes;
  final String? location;
  final SessionType sessionType;
  final int? duration; // in minutes
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated fields
  final Student? student;
  final Course? course;
  final User? instructor;

  Attendance({
    required this.id,
    required this.studentId,
    required this.courseId,
    required this.instructorId,
    required this.date,
    required this.status,
    this.checkInTime,
    this.checkOutTime,
    this.notes,
    this.location,
    this.sessionType = SessionType.lecture,
    this.duration,
    required this.createdAt,
    required this.updatedAt,
    this.student,
    this.course,
    this.instructor,
  });

  String get statusString => status.name.toUpperCase();
  
  String get sessionTypeString => sessionType.name.toUpperCase();
  
  String get durationInHours => duration != null ? (duration! / 60).toStringAsFixed(2) : 'N/A';

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['_id'] ?? json['id'] ?? '',
      studentId: json['student'] is Map ? json['student']['_id'] : json['student'] ?? '',
      courseId: json['course'] is Map ? json['course']['_id'] : json['course'] ?? '',
      instructorId: json['instructor'] is Map ? json['instructor']['_id'] : json['instructor'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AttendanceStatus.present,
      ),
      checkInTime: json['checkInTime'] != null 
          ? DateTime.parse(json['checkInTime'])
          : null,
      checkOutTime: json['checkOutTime'] != null 
          ? DateTime.parse(json['checkOutTime'])
          : null,
      notes: json['notes'],
      location: json['location'],
      sessionType: SessionType.values.firstWhere(
        (e) => e.name == json['sessionType'],
        orElse: () => SessionType.lecture,
      ),
      duration: json['duration'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      student: json['student'] is Map ? Student.fromJson(json['student']) : null,
      course: json['course'] is Map ? Course.fromJson(json['course']) : null,
      instructor: json['instructor'] is Map ? User.fromJson(json['instructor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student': studentId,
      'course': courseId,
      'instructor': instructorId,
      'date': date.toIso8601String(),
      'status': status.name,
      'checkInTime': checkInTime?.toIso8601String(),
      'checkOutTime': checkOutTime?.toIso8601String(),
      'notes': notes,
      'location': location,
      'sessionType': sessionType.name,
      'duration': duration,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class Course {
  final String id;
  final String courseCode;
  final String courseName;
  final String department;
  final int credits;
  final String semester;
  final String academicYear;
  final String instructorId;
  final String? description;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated fields
  final User? instructor;

  Course({
    required this.id,
    required this.courseCode,
    required this.courseName,
    required this.department,
    required this.credits,
    required this.semester,
    required this.academicYear,
    required this.instructorId,
    this.description,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.instructor,
  });

  String get courseIdentifier => '$courseCode - $courseName';

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['_id'] ?? json['id'] ?? '',
      courseCode: json['courseCode'] ?? '',
      courseName: json['courseName'] ?? '',
      department: json['department'] ?? '',
      credits: json['credits'] ?? 1,
      semester: json['semester'] ?? '',
      academicYear: json['academicYear'] ?? '',
      instructorId: json['instructor'] is Map ? json['instructor']['_id'] : json['instructor'] ?? '',
      description: json['description'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      instructor: json['instructor'] is Map ? User.fromJson(json['instructor']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseCode': courseCode,
      'courseName': courseName,
      'department': department,
      'credits': credits,
      'semester': semester,
      'academicYear': academicYear,
      'instructor': instructorId,
      'description': description,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}


