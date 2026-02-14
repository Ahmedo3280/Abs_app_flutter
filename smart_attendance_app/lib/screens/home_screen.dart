import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'admin_statistics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              await authProvider.logout();

              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.user;

          if (user == null) {
            return const Center(child: Text('No user data'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            user.name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.email,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Chip(
                          label: Text(
                            user.role.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: user.isAdmin
                              ? Colors.red
                              : Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Features Coming Soon:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (user.isAdmin) ...[
                  _FeatureTile(
                    icon: Icons.bar_chart,
                    title: 'View Statistics',
                    subtitle: 'Overall system statistics',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminStatisticsScreen(),
                        ),
                      );
                    },
                  ),
                  _FeatureTile(
                    icon: Icons.person_add,
                    title: 'Manage Teachers',
                    subtitle: 'Create and manage teacher accounts',
                    onTap: () {
                      Navigator.pushNamed(context, '/teacher-management');
                    },
                  ),
                  _FeatureTile(
                    icon: Icons.class_,
                    title: 'Manage Classes',
                    subtitle: 'Create classes and assign teachers',
                    onTap: () {
                      Navigator.pushNamed(context, '/class-management');
                    },
                  ),
                  _FeatureTile(
                    icon: Icons.people,
                    title: 'Manage Students',
                    subtitle: 'Add students to classes',
                    onTap: () {
                      Navigator.pushNamed(context, '/student-management');
                    },
                  ),
                ] else if (user.isTeacher) ...[
                  _FeatureTile(
                    icon: Icons.class_,
                    title: 'My Classes',
                    subtitle: 'View your assigned classes',
                    onTap: () {},
                  ),
                  _FeatureTile(
                    icon: Icons.check_circle,
                    title: 'Mark Attendance',
                    subtitle: 'Record student attendance',
                    onTap: () {
                      Navigator.pushNamed(context, '/attendance');
                    },
                  ),
                  _FeatureTile(
                    icon: Icons.analytics,
                    title: 'Class Statistics',
                    subtitle: 'View attendance reports',
                    onTap: () {},
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, size: 40, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feature coming soon!')),
              );
            },
      ),
    );
  }
}
