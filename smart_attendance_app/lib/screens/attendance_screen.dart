import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool _isLoading = false;
  List<dynamic> _classes = [];
  List<dynamic> _students = [];
  int? _selectedClassId;
  String _selectedDate = '';
  Map<int, String> _attendanceStatus = {};

  @override
  void initState() {
    super.initState();
    _loadClasses();
    _selectedDate = DateTime.now().toString().split(
      ' ',
    )[0]; // Format: YYYY-MM-DD
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet('/teacher/my-classes');

      if (data.containsKey('classes')) {
        setState(() {
          _classes = data['classes'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Failed to load classes')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading classes: $e')));
    }
  }

  Future<void> _loadStudentsForClass(int classId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet(
        '/teacher/classes/$classId/students',
      );

      if (data.containsKey('students')) {
        setState(() {
          _students = data['students'];
          _attendanceStatus = {};
          for (final student in _students) {
            _attendanceStatus[student['id']] = 'present'; // Default to present
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Failed to load students')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading students: $e')));
    }
  }

  Future<void> _submitAttendance() async {
    if (_selectedClassId == null || _students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a class and load students')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final attendanceList = _attendanceStatus.entries.map((entry) {
        return {'student_id': entry.key, 'status': entry.value};
      }).toList();

      final data = await authService.authenticatedPost('/teacher/attendance', {
        'class_id': _selectedClassId,
        'date': _selectedDate,
        'attendances': attendanceList,
      });

      if (data['message'] != null && data['message'].contains('successfully')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Attendance submitted successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Failed to submit attendance'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting attendance: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mark Attendance')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(labelText: 'Select Class'),
                      value: _selectedClassId,
                      onChanged: (int? value) {
                        if (value != null) {
                          setState(() {
                            _selectedClassId = value;
                          });
                          _loadStudentsForClass(value);
                        }
                      },
                      items: _classes.map((classItem) {
                        return DropdownMenuItem<int>(
                          value: classItem['id'],
                          child: Text(
                            '${classItem['name']} (ID: ${classItem['id']})',
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            readOnly: true,
                            controller: TextEditingController(
                              text: _selectedDate,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Date',
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (date != null) {
                              setState(() {
                                _selectedDate = date.toString().split(' ')[0];
                              });
                            }
                          },
                          icon: Icon(Icons.calendar_today),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitAttendance,
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Text('Submit Attendance'),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _students.isEmpty
                  ? Center(child: Text('Select a class to load students'))
                  : ListView.builder(
                      itemCount: _students.length,
                      itemBuilder: (context, index) {
                        final student = _students[index];
                        return Card(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(student['name']),
                                Row(
                                  children: [
                                    Radio<String>(
                                      value: 'present',
                                      groupValue:
                                          _attendanceStatus[student['id']],
                                      onChanged: (value) {
                                        setState(() {
                                          _attendanceStatus[student['id']] =
                                              value!;
                                        });
                                      },
                                    ),
                                    Text('Present'),
                                    Radio<String>(
                                      value: 'absent',
                                      groupValue:
                                          _attendanceStatus[student['id']],
                                      onChanged: (value) {
                                        setState(() {
                                          _attendanceStatus[student['id']] =
                                              value!;
                                        });
                                      },
                                    ),
                                    Text('Absent'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
