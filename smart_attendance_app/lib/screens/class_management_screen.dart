import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class ClassManagementScreen extends StatefulWidget {
  const ClassManagementScreen({super.key});

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _departmentController = TextEditingController();
  final TextEditingController _levelController = TextEditingController();
  int? _selectedTeacherId;
  bool _isLoading = false;
  List<dynamic> _classes = [];
  List<dynamic> _teachers = [];

  @override
  void initState() {
    super.initState();
    _loadClasses();
    _loadTeachers();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet('/admin/classes');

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

  Future<void> _loadTeachers() async {
    try {
      final authService = AuthService();
      final data = await authService.authenticatedGet('/admin/teachers');

      if (data.containsKey('teachers')) {
        setState(() {
          _teachers = data['teachers'];
        });
      }
    } catch (e) {
      // Silently handle error as this is background loading
    }
  }

  Future<void> _createClass() async {
    if (_nameController.text.isEmpty || _selectedTeacherId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter class name and select a teacher')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = AuthService();
      final data = await authService
          .authenticatedPost('/admin/classes-with-teacher', {
            'name': _nameController.text,
            'department': _departmentController.text,
            'level': _levelController.text,
            'teacher_id': _selectedTeacherId,
          });

      if (data.containsKey('class')) {
        setState(() {
          _classes.add(data['class']);
          _nameController.clear();
          _departmentController.clear();
          _levelController.clear();
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Class created successfully')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Failed to create class')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error creating class: $e')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Manage Classes')),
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
                      decoration: InputDecoration(labelText: 'Class Name'),
                    ),
                    TextField(
                      controller: _departmentController,
                      decoration: InputDecoration(labelText: 'Department'),
                    ),
                    TextField(
                      controller: _levelController,
                      decoration: InputDecoration(labelText: 'Level'),
                    ),
                    SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _selectedTeacherId,
                      decoration: const InputDecoration(
                        labelText: 'Assign Teacher',
                        border: OutlineInputBorder(),
                      ),
                      items: _teachers.map((teacher) {
                        return DropdownMenuItem<int>(
                          value: teacher['id'],
                          child: Text(
                            '${teacher['name']} (ID: ${teacher['id']}) - ${teacher['email']}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedTeacherId = value;
                        });
                      },
                      hint: const Text('Select a teacher'),
                    ),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _createClass,
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Text('Add Class'),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _classes.length,
                      itemBuilder: (context, index) {
                        final classItem = _classes[index];
                        return Card(
                          child: ListTile(
                            title: Text(classItem['name']),
                            subtitle: Text(
                              '${classItem['department']} - ${classItem['level']}\nTeacher: ${classItem['teacher']?['name'] ?? 'Not assigned'}',
                              maxLines: 2,
                            ),
                            isThreeLine: true,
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
    _departmentController.dispose();
    _levelController.dispose();
    super.dispose();
  }
}
