import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/export_service.dart';
import '../models/attendance.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String _exportType = 'attendance';
  AttendanceStatus? _statusFilter;
  bool _isExporting = false;

  final List<String> _exportTypes = [
    'attendance',
    'students',
    'summary',
  ];

  final List<AttendanceStatus?> _statusOptions = [
    null,
    AttendanceStatus.present,
    AttendanceStatus.absent,
    AttendanceStatus.late,
    AttendanceStatus.excused,
  ];

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _performExport() async {
    setState(() {
      _isExporting = true;
    });

    try {
      ExportResult result;

      switch (_exportType) {
        case 'attendance':
          result = await ExportService.exportAttendanceToCsv(
            startDate: _startDate,
            status: _statusFilter,
          );
          break;
        case 'students':
          result = await ExportService.exportStudentsToCsv();
          break;
        case 'summary':
          result = await ExportService.generateAttendanceSummary(
            startDate: _startDate,
            endDate: _endDate,
          );
          break;
        default:
          result = ExportResult(
            success: false,
            message: 'Invalid export type',
          );
      }

      if (result.success && result.content != null && result.fileName != null) {
        // Trigger download
        ExportService.downloadFile(
          result.content!,
          result.fileName!,
          result.contentType ?? 'text/csv',
        );

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message ?? 'Export completed successfully'),
              backgroundColor: Colors.green,
              action: SnackBarAction(
                label: 'View Content',
                onPressed: () => _showExportPreview(result.content!, result.fileName!),
              ),
            ),
          );
        }
      } else {
        _showError(result.message ?? 'Export failed');
      }
    } catch (e) {
      _showError('Export failed: ${e.toString()}');
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showExportPreview(String content, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Preview: $fileName'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: SingleChildScrollView(
            child: SelectableText(
              content.length > 2000 
                  ? '${content.substring(0, 2000)}...\n\n[Content truncated for preview]'
                  : content,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Data'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Export Options',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Generate and download reports in CSV format',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            
            const SizedBox(height: 32),

            // Export Type Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Export Type',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    ...ListTile.divideTiles(
                      context: context,
                      tiles: [
                        RadioListTile<String>(
                          title: const Text('Attendance Records'),
                          subtitle: const Text('Detailed attendance data with timestamps'),
                          value: 'attendance',
                          groupValue: _exportType,
                          onChanged: (value) {
                            setState(() {
                              _exportType = value!;
                            });
                          },
                        ),
                        RadioListTile<String>(
                          title: const Text('Student List'),
                          subtitle: const Text('Complete student directory with contact info'),
                          value: 'students',
                          groupValue: _exportType,
                          onChanged: (value) {
                            setState(() {
                              _exportType = value!;
                            });
                          },
                        ),
                        RadioListTile<String>(
                          title: const Text('Attendance Summary'),
                          subtitle: const Text('Statistical overview with attendance rates'),
                          value: 'summary',
                          groupValue: _exportType,
                          onChanged: (value) {
                            setState(() {
                              _exportType = value!;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Filters Section
            if (_exportType == 'attendance' || _exportType == 'summary') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filters',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date Range
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selectStartDate,
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                                _startDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_startDate!)
                                    : 'Start Date (Optional)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selectEndDate,
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                                _endDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_endDate!)
                                    : 'End Date (Optional)',
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Status Filter (only for attendance export)
                      if (_exportType == 'attendance') ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<AttendanceStatus?>(
                          value: _statusFilter,
                          decoration: const InputDecoration(
                            labelText: 'Status Filter',
                            border: OutlineInputBorder(),
                          ),
                          items: _statusOptions.map((status) {
                            return DropdownMenuItem<AttendanceStatus?>(
                              value: status,
                              child: Text(status?.name.toUpperCase() ?? 'ALL STATUSES'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _statusFilter = value;
                            });
                          },
                        ),
                      ],

                      // Clear filters
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _startDate = null;
                            _endDate = null;
                            _statusFilter = null;
                          });
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear Filters'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Export Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isExporting ? null : _performExport,
                icon: _isExporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.download),
                label: Text(
                  _isExporting ? 'Exporting...' : 'Generate & Download CSV',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Info Card
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Export Information',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '• Files are generated in CSV format, compatible with Excel and Google Sheets\n'
                      '• Large datasets may take a few moments to process\n'
                      '• Date filters are optional - leave blank to export all data\n'
                      '• Exported files include timestamps for reference',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
