import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/attendance.dart';
import 'api_service.dart';
import 'student_service.dart';

class AttendanceService {
  // Record single attendance
  static Future<AttendanceResult> recordAttendance({
    required String studentId,
    required String courseId,
    AttendanceStatus status = AttendanceStatus.present,
    SessionType sessionType = SessionType.lecture,
    String? location,
    String? notes,
    DateTime? checkInTime,
    DateTime? date,
  }) async {
    try {
      final body = {
        'studentId': studentId,
        'courseId': courseId,
        'status': status.name,
        'sessionType': sessionType.name,
      };

      if (location != null) body['location'] = location;
      if (notes != null) body['notes'] = notes;
      if (checkInTime != null) body['checkInTime'] = checkInTime.toIso8601String();
      if (date != null) body['date'] = date.toIso8601String();

      final response = await ApiService.post('api/attendance', body: body);

      if (response.isSuccess && response.data['success'] == true) {
        return AttendanceResult(
          success: true,
          attendance: Attendance.fromJson(response.data['data']),
          message: response.data['message'],
        );
      }

      return AttendanceResult(
        success: false,
        message: response.data?['message'] ?? 'Failed to record attendance',
      );
    } catch (e) {
      return AttendanceResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Bulk record attendance
  static Future<BulkAttendanceResult> bulkRecordAttendance({
    required List<Map<String, dynamic>> attendanceData,
    required String courseId,
    SessionType sessionType = SessionType.lecture,
    String? location,
    DateTime? date,
  }) async {
    try {
      final body = {
        'attendanceData': attendanceData,
        'courseId': courseId,
        'sessionType': sessionType.name,
      };

      if (location != null) body['location'] = location;
      if (date != null) body['date'] = date.toIso8601String();

      final response = await ApiService.post('api/attendance/bulk', body: body);

      if (response.isSuccess && response.data['success'] == true) {
        final data = response.data['data'];
        return BulkAttendanceResult(
          success: true,
          recorded: (data['recorded'] as List).length,
          failed: (data['failed'] as List).length,
          message: response.data['message'],
          details: data,
        );
      } else {
        return BulkAttendanceResult(
          success: false,
          recorded: 0,
          failed: 0,
          message: response.data['message'] ?? 'Bulk attendance recording failed',
        );
      }
    } catch (e) {
      return BulkAttendanceResult(
        success: false,
        recorded: 0,
        failed: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get attendance records with filters
  static Future<AttendanceListResult> getAttendance({
    int page = 1,
    int limit = 10,
    String? courseId,
    String? studentId,
    AttendanceStatus? status,
    SessionType? sessionType,
    DateTime? startDate,
    DateTime? endDate,
    String? instructorId,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (courseId != null) queryParams['courseId'] = courseId;
      if (studentId != null) queryParams['studentId'] = studentId;
      if (status != null) queryParams['status'] = status.name;
      if (sessionType != null) queryParams['sessionType'] = sessionType.name;
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();
      if (instructorId != null) queryParams['instructorId'] = instructorId;

      final response = await ApiService.get('api/attendance', queryParams: queryParams);

      if (response.isSuccess && response.data['success'] == true) {
        final List<dynamic> attendanceJson = response.data['data'] ?? [];
        final attendance = attendanceJson.map((json) => Attendance.fromJson(json)).toList();
        
        final pagination = response.data['pagination'];
        
        return AttendanceListResult(
          success: true,
          attendance: attendance,
          pagination: pagination != null ? PaginationInfo.fromJson(pagination) : null,
          message: response.data['message'],
        );
      } else {
        return AttendanceListResult(
          success: false,
          attendance: [],
          message: response.data['message'] ?? 'Failed to fetch attendance',
        );
      }
    } catch (e) {
      return AttendanceListResult(
        success: false,
        attendance: [],
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get student attendance with statistics
  static Future<StudentAttendanceResult> getStudentAttendance({
    required String studentId,
    String? courseId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (courseId != null) queryParams['courseId'] = courseId;
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();

      final response = await ApiService.get('api/attendance/student/:studentId', queryParams: queryParams);

      if (response.isSuccess && response.data['success'] == true) {
        final data = response.data['data'];
        final List<dynamic> attendanceJson = data['attendance'] ?? [];
        final attendance = attendanceJson.map((json) => Attendance.fromJson(json)).toList();
        
        return StudentAttendanceResult(
          success: true,
          studentInfo: StudentInfo.fromJson(data['student']),
          statistics: AttendanceStatistics.fromJson(data['statistics']),
          attendance: attendance,
          message: response.data['message'],
        );
      } else {
        return StudentAttendanceResult(
          success: false,
          message: response.data['message'] ?? 'Failed to fetch student attendance',
        );
      }
    } catch (e) {
      return StudentAttendanceResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get course attendance
  static Future<CourseAttendanceResult> getCourseAttendance({
    required String courseId,
    DateTime? date,
    SessionType? sessionType,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (date != null) queryParams['date'] = date.toIso8601String();
      if (sessionType != null) queryParams['sessionType'] = sessionType.name;

      final response = await ApiService.get('api/attendance/course/$courseId', queryParams: queryParams);

      if (response.isSuccess && response.data['success'] == true) {
        final data = response.data['data'];
        final List<dynamic> attendanceJson = data['attendance'] ?? [];
        final attendance = attendanceJson.map((json) => Attendance.fromJson(json)).toList();
        
        return CourseAttendanceResult(
          success: true,
          courseInfo: CourseInfo.fromJson(data['course']),
          statistics: AttendanceStatistics.fromJson(data['statistics']),
          attendance: attendance,
          message: response.data['message'],
        );
      } else {
        return CourseAttendanceResult(
          success: false,
          message: response.data['message'] ?? 'Failed to fetch course attendance',
        );
      }
    } catch (e) {
      return CourseAttendanceResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Update attendance
  static Future<AttendanceResult> updateAttendance({
    required String id,
    AttendanceStatus? status,
    String? notes,
    DateTime? checkInTime,
    DateTime? checkOutTime,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (status != null) body['status'] = status.name;
      if (notes != null) body['notes'] = notes;
      if (checkInTime != null) body['checkInTime'] = checkInTime.toIso8601String();
      if (checkOutTime != null) body['checkOutTime'] = checkOutTime.toIso8601String();

      final response = await ApiService.put('/attendance/$id', body: body);

      if (response.isSuccess && response.data['success'] == true) {
        return AttendanceResult(
          success: true,
          attendance: Attendance.fromJson(response.data['data']),
          message: response.data['message'],
        );
      } else {
        return AttendanceResult(
          success: false,
          message: response.data['message'] ?? 'Failed to update attendance',
        );
      }
    } catch (e) {
      return AttendanceResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Delete attendance
  static Future<bool> deleteAttendance(String id) async {
    try {
      final response = await ApiService.delete('/attendance/$id');
      return response.isSuccess && response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // Get attendance statistics
  static Future<AttendanceStatistics?> getAttendanceStatistics({
    String? courseId,
    DateTime? startDate,
    DateTime? endDate,
    String? department,
  }) async {
    try {
      final queryParams = <String, String>{};

      if (courseId != null) queryParams['courseId'] = courseId;
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();
      if (department != null) queryParams['department'] = department;

      final response = await ApiService.get('/attendance/statistics', queryParams: queryParams);

      if (response.isSuccess && response.data['success'] == true) {
        return AttendanceStatistics.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getExternalAttendanceRecords({
    String? studentId,
    String? courseId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 10,
    AttendanceStatus? status,
    SessionType? sessionType,
    String? instructorId,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (studentId != null) queryParams['studentId'] = studentId;
      if (courseId != null) queryParams['courseId'] = courseId;
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();
      if (status != null) queryParams['status'] = status.name;
      if (sessionType != null) queryParams['sessionType'] = sessionType.name;
      if (instructorId != null) queryParams['instructorId'] = instructorId;

      final uri = Uri.parse('https://att-api.agropaddi.ng/api/attendance').replace(
        queryParameters: queryParams,
      );

      final response = await http.get(
        uri,
        headers: await ApiService.getHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'data': data['data'],
          'pagination': data['pagination'],
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to fetch attendance from external API',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}

// Result classes
class AttendanceResult {
  final bool success;
  final Attendance? attendance;
  final String message;

  AttendanceResult({
    required this.success,
    this.attendance,
    required this.message,
  });
}

class BulkAttendanceResult {
  final bool success;
  final int recorded;
  final int failed;
  final String message;
  final Map<String, dynamic>? details;

  BulkAttendanceResult({
    required this.success,
    required this.recorded,
    required this.failed,
    required this.message,
    this.details,
  });
}

class AttendanceListResult {
  final bool success;
  final List<Attendance> attendance;
  final PaginationInfo? pagination;
  final String message;

  AttendanceListResult({
    required this.success,
    required this.attendance,
    this.pagination,
    required this.message,
  });
}

class StudentAttendanceResult {
  final bool success;
  final StudentInfo? studentInfo;
  final AttendanceStatistics? statistics;
  final List<Attendance>? attendance;
  final String message;

  StudentAttendanceResult({
    required this.success,
    this.studentInfo,
    this.statistics,
    this.attendance,
    required this.message,
  });
}

class CourseAttendanceResult {
  final bool success;
  final CourseInfo? courseInfo;
  final AttendanceStatistics? statistics;
  final List<Attendance>? attendance;
  final String message;

  CourseAttendanceResult({
    required this.success,
    this.courseInfo,
    this.statistics,
    this.attendance,
    required this.message,
  });
}

// Helper classes
class StudentInfo {
  final String studentId;
  final String name;
  final String department;
  final String course;
  final int year;
  final String? section;

  StudentInfo({
    required this.studentId,
    required this.name,
    required this.department,
    required this.course,
    required this.year,
    this.section,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      studentId: json['studentId'] ?? '',
      name: json['name'] ?? '',
      department: json['department'] ?? '',
      course: json['course'] ?? '',
      year: json['year'] ?? 1,
      section: json['section'],
    );
  }
}

class CourseInfo {
  final String courseId;
  final String courseCode;
  final String courseName;
  final String department;

  CourseInfo({
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.department,
  });

  factory CourseInfo.fromJson(Map<String, dynamic> json) {
    return CourseInfo(
      courseId: json['courseId'] ?? '',
      courseCode: json['courseCode'] ?? '',
      courseName: json['courseName'] ?? '',
      department: json['department'] ?? '',
    );
  }
}

class AttendanceStatistics {
  final int totalRecords;
  final int presentCount;
  final int absentCount;
  final int lateCount;
  final int excusedCount;
  final double attendancePercentage;

  AttendanceStatistics({
    required this.totalRecords,
    required this.presentCount,
    required this.absentCount,
    required this.lateCount,
    required this.excusedCount,
    required this.attendancePercentage,
  });

  factory AttendanceStatistics.fromJson(Map<String, dynamic> json) {
    return AttendanceStatistics(
      totalRecords: json['totalRecords'] ?? json['totalClasses'] ?? 0,
      presentCount: json['presentCount'] ?? json['presentClasses'] ?? 0,
      absentCount: json['absentCount'] ?? json['absentClasses'] ?? 0,
      lateCount: json['lateCount'] ?? json['lateClasses'] ?? 0,
      excusedCount: json['excusedCount'] ?? json['excusedClasses'] ?? 0,
      attendancePercentage: (json['attendancePercentage'] ?? 0.0).toDouble(),
    );
  }
}
