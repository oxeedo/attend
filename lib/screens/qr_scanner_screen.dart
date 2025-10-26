import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../services/attendance_service.dart';
import '../services/student_service.dart';
import '../models/attendance.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _isRecording = false;
  final TextEditingController _studentIdController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final MobileScannerController _scannerController = MobileScannerController();
  bool _hasScanned = false;

  @override
  void dispose() {
    _scannerController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Attendance'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // QR Scanner
            Expanded(
              flex: 2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    MobileScanner(
                      controller: _scannerController,
                      // MobileScanner returns a BarcodeCapture with a list of barcodes
                      onDetect: (capture) {
                        if (_hasScanned || _isRecording) return;
                        final barcodes = capture.barcodes;
                        if (barcodes.isEmpty) return;
                        final value = barcodes.first.rawValue;
                        if (value == null || value.isEmpty) return;

                        setState(() {
                          _hasScanned = true;
                        });

                        Fluttertoast.showToast(
                          msg: 'Scanned: $value',
                          toastLength: Toast.LENGTH_SHORT,
                        );

                        // Assume QR contains Student ID directly
                        _recordAttendance(value.trim());
                      },
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.flash_on),
                            color: Colors.white,
                            onPressed: () => _scannerController.toggleTorch(),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.cameraswitch),
                            color: Colors.white,
                            onPressed: () => _scannerController.switchCamera(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            Text(
              'Manual Entry',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Manual Entry Form
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _studentIdController,
                    decoration: InputDecoration(
                      labelText: 'Student ID',
                      hintText: 'Enter student ID (e.g., ST001234)',
                      prefixIcon: const Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter a student ID';
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) => _recordAttendanceFromForm(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isRecording ? null : _recordAttendanceFromForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isRecording
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Mark Present',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Enter the student ID to record their attendance for today\'s session.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _recordAttendanceFromForm() {
    if (_formKey.currentState?.validate() ?? false) {
      final studentId = _studentIdController.text.trim();
      _recordAttendance(studentId);
    }
  }

  Future<void> _recordAttendance(String studentId) async {
    if (_isRecording) return;

    setState(() {
      _isRecording = true;
    });

    try {
      // First, verify the student exists
      final studentsResult = await StudentService.getStudents(search: studentId);
      if (!studentsResult.success) {
        throw Exception('Failed to verify student');
      }

      final student = studentsResult.students.firstWhere(
        (s) => s.studentId == studentId,
        orElse: () => throw Exception('Student not found'),
      );

      // Record attendance
      final result = await AttendanceService.recordAttendance(
        studentId: student.id,
        courseId: 'default-course', // TODO: Allow course selection
        status: AttendanceStatus.present,
      );

      if (result.success) {
        Fluttertoast.showToast(
          msg: 'Attendance recorded for ${student.firstName} ${student.lastName}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        
        // Clear the form
        _studentIdController.clear();
        
        // Navigate back to dashboard after a short delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          context.go('/dashboard');
        }
      } else {
        throw Exception(result.message ?? 'Failed to record attendance');
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: ${e.toString()}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _hasScanned = false; // allow new scans after each attempt
        });
      }
    }
  }
}
