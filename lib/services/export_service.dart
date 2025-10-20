import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/attendance.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';
import '../services/student_service.dart';

class ExportService {
  // Export attendance data to CSV format (which can be opened in Excel)
  static Future<ExportResult> exportAttendanceToCsv({
    String? studentId,
    DateTime? startDate,
    DateTime? endDate,
    AttendanceStatus? status,
  }) async {
    try {
      // Get attendance records
      final attendanceResult = await AttendanceService.getAttendanceRecords(
        studentId: studentId,
        startDate: startDate,
        endDate: endDate,
        limit: 1000,
      );

      if (attendanceResult['success'] != true || attendanceResult['data'] == null) {
        return ExportResult(
          success: false,
          message: 'Failed to fetch attendance data',
        );
      }

      // Get student data for names
      final studentsResult = await StudentService.getStudents(limit: 1000);
      if (!studentsResult.success) {
        return ExportResult(
          success: false,
          message: 'Failed to fetch student data',
        );
      }

      final students = {
        for (var student in studentsResult.students)
          student.id: student
      };

      // Create CSV content
      final csvLines = <String>[];
      
      // Add header
      csvLines.add('Student ID,Student Name,Date,Time,Status,Course,Session Type,Location,Notes');
      
      // Add data rows
      for (final record in List<Map<String, dynamic>>.from(attendanceResult['data'])) {
        final studentId = record['student']['_id'] ?? record['student'];
        final student = students[studentId];
        final studentName = student != null 
            ? '${student.firstName} ${student.lastName}'
            : record['student']['firstName'] != null 
                ? '${record['student']['firstName']} ${record['student']['lastName']}'
                : 'Unknown Student';
        
        final date = DateTime.tryParse(record['date']) ?? DateTime.now();
        
        final line = [
          record['student']['studentId'] ?? 'Unknown',
          studentName,
          DateFormat('yyyy-MM-dd').format(date),
          DateFormat('HH:mm:ss').format(date),
          record['status'] ?? 'present',
          record['course']?['name'] ?? 'N/A',
          record['sessionType'] ?? 'lecture',
          record['location'] ?? 'N/A',
          (record['notes'] ?? '').replaceAll(',', ';'), // Replace commas to avoid CSV issues
        ].map((field) => '"$field"').join(',');
        
        csvLines.add(line);
      }

      final csvContent = csvLines.join('\n');
      final fileName = 'attendance_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

      return ExportResult(
        success: true,
        fileName: fileName,
        content: csvContent,
        contentType: 'text/csv',
        message: 'Attendance data exported successfully',
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Export failed: ${e.toString()}',
      );
    }
  }

  // Export student list to CSV
  static Future<ExportResult> exportStudentsToCsv({
    String? search,
    String? department,
  }) async {
    try {
      final result = await StudentService.getStudents(
        search: search,
        department: department,
        limit: 1000,
      );

      if (!result.success) {
        return ExportResult(
          success: false,
          message: 'Failed to fetch student data',
        );
      }

      // Create CSV content
      final csvLines = <String>[];
      
      // Add header
      csvLines.add('Student ID,First Name,Last Name,Email,Phone Number,Department,Registration Date');
      
      // Add data rows
      for (final student in result.students) {
        final line = [
          student.studentId,
          student.firstName,
          student.lastName,
          student.email ?? 'N/A',
          student.phoneNumber ?? 'N/A',
          student.department ?? 'N/A',
          DateFormat('yyyy-MM-dd').format(student.createdAt ?? DateTime.now()),
        ].map((field) => '"$field"').join(',');
        
        csvLines.add(line);
      }

      final csvContent = csvLines.join('\n');
      final fileName = 'students_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

      return ExportResult(
        success: true,
        fileName: fileName,
        content: csvContent,
        contentType: 'text/csv',
        message: 'Student data exported successfully',
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Export failed: ${e.toString()}',
      );
    }
  }

  // Generate attendance summary report
  static Future<ExportResult> generateAttendanceSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final attendanceResult = await AttendanceService.getAttendanceRecords(
        startDate: startDate,
        endDate: endDate,
        limit: 1000,
      );

      if (attendanceResult['success'] != true || attendanceResult['data'] == null) {
        return ExportResult(
          success: false,
          message: 'Failed to fetch attendance data',
        );
      }

      final studentsResult = await StudentService.getStudents(limit: 1000);
      if (!studentsResult.success) {
        return ExportResult(
          success: false,
          message: 'Failed to fetch student data',
        );
      }

      final students = {
        for (var student in studentsResult.students)
          student.id: student
      };

      // Calculate statistics
      final attendanceByStudent = <String, Map<AttendanceStatus, int>>{};
      
      for (final record in List<Map<String, dynamic>>.from(attendanceResult['data'])) {
        final studentId = record['student']['_id'] ?? record['student'];
        final status = AttendanceStatus.values.firstWhere(
          (s) => s.name == record['status'],
          orElse: () => AttendanceStatus.present,
        );
        
        attendanceByStudent.putIfAbsent(studentId, () => {
          for (var s in AttendanceStatus.values) s: 0
        });
        attendanceByStudent[studentId]![status] = 
            (attendanceByStudent[studentId]![status] ?? 0) + 1;
      }

      // Create summary CSV
      final csvLines = <String>[];
      
      // Add header
      csvLines.add('Student ID,Student Name,Total Sessions,Present,Absent,Late,Excused,Attendance Rate');
      
      // Add summary rows
      for (final entry in attendanceByStudent.entries) {
        final studentId = entry.key;
        final stats = entry.value;
        final student = students[studentId];
        
        final total = stats.values.fold(0, (sum, count) => sum + count);
        final present = stats[AttendanceStatus.present] ?? 0;
        final absent = stats[AttendanceStatus.absent] ?? 0;
        final late = stats[AttendanceStatus.late] ?? 0;
        final excused = stats[AttendanceStatus.excused] ?? 0;
        
        final attendanceRate = total > 0 ? ((present + late + excused) / total * 100) : 0;
        
        final line = [
          student?.studentId ?? 'Unknown',
          student != null ? '${student.firstName} ${student.lastName}' : 'Unknown Student',
          total.toString(),
          present.toString(),
          absent.toString(),
          late.toString(),
          excused.toString(),
          '${attendanceRate.toStringAsFixed(1)}%',
        ].map((field) => '"$field"').join(',');
        
        csvLines.add(line);
      }

      final csvContent = csvLines.join('\n');
      final fileName = 'attendance_summary_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv';

      return ExportResult(
        success: true,
        fileName: fileName,
        content: csvContent,
        contentType: 'text/csv',
        message: 'Attendance summary generated successfully',
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Summary generation failed: ${e.toString()}',
      );
    }
  }

  // Download file in web browser
  static void downloadFile(String content, String fileName, String mimeType) {
    if (kIsWeb) {
      // For web platform, we would use dart:html to trigger download
      // This is a simplified version - in a real app you'd use proper web download
      debugPrint('Download triggered: $fileName');
      debugPrint('Content preview: ${content.substring(0, content.length > 200 ? 200 : content.length)}...');
    } else {
      // For mobile/desktop, you would use file system APIs
      debugPrint('File would be saved: $fileName');
    }
  }
}

class ExportResult {
  final bool success;
  final String? fileName;
  final String? content;
  final String? contentType;
  final String? message;

  ExportResult({
    required this.success,
    this.fileName,
    this.content,
    this.contentType,
    this.message,
  });
}
