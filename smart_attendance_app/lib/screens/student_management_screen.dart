import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class StudentManagementScreen extends StatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  State<StudentManagementScreen> createState() =>
      _StudentManagementScreenState();
}

class _StudentManagementScreenState extends State<StudentManagementScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  int? _selectedClassId;
  bool _isLoading = false;
  List<dynamic> _students = [];
  List<dynamic> _classes = [];
  List<dynamic> _groupedStudents = [];

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _loadClasses();
  }

  Future<void> _loadStudents() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet('/admin/students');

      if (data.containsKey('students')) {
        setState(() {
          _students = data['students'];
          _groupedStudents = data['grouped_students'] ?? [];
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

  Future<void> _loadClasses() async {
    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet('/admin/classes');

      if (data.containsKey('classes')) {
        setState(() {
          _classes = data['classes'];
        });
      }
    } catch (e) {
      // Silently handle error as this is background loading
    }
  }

  Future<void> _createStudent() async {
    if (_nameController.text.isEmpty || _selectedClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter student name and select a class')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService.authenticatedPost('/admin/students', {
        'name': _nameController.text,
        'email': _emailController.text.isEmpty ? null : _emailController.text,
        'class_id': _selectedClassId!,
      });

      if (data.containsKey('student')) {
        setState(() {
          _students.add(data['student']);
          _nameController.clear();
          _emailController.clear();
          _selectedClassId = null;
        });
        // Refresh the student list to show the new student
        _loadStudents();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Student created successfully')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Failed to create student'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error creating student: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Students')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(labelText: 'Student Name'),
                    ),
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email (optional)',
                      ),
                    ),
                    DropdownButtonFormField<int>(
                      value: _selectedClassId,
                      decoration: const InputDecoration(
                        labelText: 'Class',
                        border: OutlineInputBorder(),
                      ),
                      items: _classes.map((classItem) {
                        return DropdownMenuItem<int>(
                          value: classItem['id'],
                          child: Text(
                            '${classItem['name']} - ID: ${classItem['id']} (${classItem['department']})',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedClassId = value;
                        });
                      },
                      hint: const Text('Select a class'),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _createStudent,
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Text('Add Student'),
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
                  ? Center(child: Text('No students added yet'))
                  : ListView.builder(
                      itemCount: _groupedStudents.length,
                      itemBuilder: (context, classIndex) {
                        final classGroup = _groupedStudents[classIndex];
                        final className = classGroup['class_name'];
                        final students = classGroup['students'] ?? [];

                        return Card(
                          margin: EdgeInsets.only(bottom: 16),
                          child: ExpansionTile(
                            title: Text(
                              className,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text('${students.length} students'),
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: students.length,
                                itemBuilder: (context, studentIndex) {
                                  final student = students[studentIndex];
                                  return ListTile(
                                    leading: Icon(
                                      Icons.person,
                                      color: Colors.blue,
                                    ),
                                    title: Text(student['name']),
                                    subtitle: Text(
                                      student['email'] ?? 'No email',
                                    ),
                                  );
                                },
                              ),
                            ],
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }
}
