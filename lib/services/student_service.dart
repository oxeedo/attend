import '../models/student.dart';
import 'api_service.dart';

class StudentService {
  // Get all students with pagination and filters
  static Future<StudentListResult> getStudents({
    int page = 1,
    int limit = 10,
    String? department,
    String? course,
    int? year,
    String? section,
    String? search,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (department != null) queryParams['department'] = department;
      if (course != null) queryParams['course'] = course;
      if (year != null) queryParams['year'] = year.toString();
      if (section != null) queryParams['section'] = section;
      if (search != null) queryParams['search'] = search;
      if (isActive != null) queryParams['isActive'] = isActive.toString();

      final response = await ApiService.get('/students', queryParams: queryParams);

      if (response.isSuccess && response.data['success'] == true) {
        final List<dynamic> studentsJson = response.data['data'] ?? [];
        final students = studentsJson.map((json) => Student.fromJson(json)).toList();
        
        final pagination = response.data['pagination'];
        
        return StudentListResult(
          success: true,
          students: students,
          pagination: pagination != null ? PaginationInfo.fromJson(pagination) : null,
          message: response.data['message'],
        );
      } else {
        return StudentListResult(
          success: false,
          students: [],
          message: response.data['message'] ?? 'Failed to fetch students',
        );
      }
    } catch (e) {
      return StudentListResult(
        success: false,
        students: [],
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Get student by ID
  static Future<Student?> getStudent(String id) async {
    try {
      final response = await ApiService.get('/students/$id');

      if (response.isSuccess && response.data['success'] == true) {
        return Student.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get student by student ID
  static Future<Student?> getStudentByStudentId(String studentId) async {
    try {
      final response = await ApiService.get('/students/student-id/$studentId');

      if (response.isSuccess && response.data['success'] == true) {
        return Student.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Create student
  static Future<StudentResult> createStudent({
    String? studentId,
    required String firstName,
    required String lastName,
    String? email,
    String? phoneNumber,
    required String department,
    required String course,
    required int year,
    String? section,
    DateTime? enrollmentDate,
  }) async {
    try {
      final body = {
        'firstName': firstName,
        'lastName': lastName,
        'department': department,
        'course': course,
        'year': year,
      };

      if (studentId != null) body['studentId'] = studentId;
      if (email != null) body['email'] = email;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      if (section != null) body['section'] = section;
      if (enrollmentDate != null) body['enrollmentDate'] = enrollmentDate.toIso8601String();

      final response = await ApiService.post('/students', body: body);

      if (response.isSuccess && response.data['success'] == true) {
        return StudentResult(
          success: true,
          student: Student.fromJson(response.data['data']),
          message: response.data['message'],
        );
      } else {
        return StudentResult(
          success: false,
          message: response.data['message'] ?? 'Failed to create student',
        );
      }
    } catch (e) {
      return StudentResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Update student
  static Future<StudentResult> updateStudent({
    required String id,
    String? studentId,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? department,
    String? course,
    int? year,
    String? section,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (studentId != null) body['studentId'] = studentId;
      if (firstName != null) body['firstName'] = firstName;
      if (lastName != null) body['lastName'] = lastName;
      if (email != null) body['email'] = email;
      if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
      if (department != null) body['department'] = department;
      if (course != null) body['course'] = course;
      if (year != null) body['year'] = year;
      if (section != null) body['section'] = section;

      final response = await ApiService.put('/students/$id', body: body);

      if (response.isSuccess && response.data['success'] == true) {
        return StudentResult(
          success: true,
          student: Student.fromJson(response.data['data']),
          message: response.data['message'],
        );
      } else {
        return StudentResult(
          success: false,
          message: response.data['message'] ?? 'Failed to update student',
        );
      }
    } catch (e) {
      return StudentResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Delete student
  static Future<bool> deleteStudent(String id) async {
    try {
      final response = await ApiService.delete('/students/$id');
      return response.isSuccess && response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // Toggle student status
  static Future<StudentResult> toggleStudentStatus(String id) async {
    try {
      final response = await ApiService.patch('/students/$id/toggle-status');

      if (response.isSuccess && response.data['success'] == true) {
        return StudentResult(
          success: true,
          student: Student.fromJson(response.data['data']),
          message: response.data['message'],
        );
      } else {
        return StudentResult(
          success: false,
          message: response.data['message'] ?? 'Failed to toggle student status',
        );
      }
    } catch (e) {
      return StudentResult(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }

  // Bulk create students
  static Future<BulkStudentResult> bulkCreateStudents(List<Map<String, dynamic>> students) async {
    try {
      final response = await ApiService.post('/students/bulk', body: {
        'students': students,
      });

      if (response.isSuccess && response.data['success'] == true) {
        final data = response.data['data'];
        return BulkStudentResult(
          success: true,
          created: (data['created'] as List).length,
          failed: (data['failed'] as List).length,
          message: response.data['message'],
          details: data,
        );
      } else {
        return BulkStudentResult(
          success: false,
          created: 0,
          failed: 0,
          message: response.data['message'] ?? 'Bulk creation failed',
        );
      }
    } catch (e) {
      return BulkStudentResult(
        success: false,
        created: 0,
        failed: 0,
        message: 'Network error: ${e.toString()}',
      );
    }
  }
}

class StudentListResult {
  final bool success;
  final List<Student> students;
  final PaginationInfo? pagination;
  final String message;

  StudentListResult({
    required this.success,
    required this.students,
    this.pagination,
    required this.message,
  });
}

class StudentResult {
  final bool success;
  final Student? student;
  final String message;

  StudentResult({
    required this.success,
    this.student,
    required this.message,
  });
}

class BulkStudentResult {
  final bool success;
  final int created;
  final int failed;
  final String message;
  final Map<String, dynamic>? details;

  BulkStudentResult({
    required this.success,
    required this.created,
    required this.failed,
    required this.message,
    this.details,
  });
}

class PaginationInfo {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;

  PaginationInfo({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    return PaginationInfo(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 10,
    );
  }
}
