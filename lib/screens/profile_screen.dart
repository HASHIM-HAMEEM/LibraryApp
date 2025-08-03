import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/app_theme.dart';

import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  // Helper methods for status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final user = authProvider.currentUser;
          
          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Profile picture section
                Center(
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    backgroundImage: user.profileImage != null
                        ? NetworkImage(user.profileImage!)
                        : null,
                    child: user.profileImage == null
                        ? Icon(
                            Icons.person,
                            size: 60,
                            color: Theme.of(context).primaryColor,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 32),

                // User info card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Information',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Name info
                        _buildInfoRow('Full Name', user.name),
                        const Divider(),
                        
                        // Email info
                        _buildInfoRow('Email', user.email),
                        const Divider(),
                        
                        // Phone info
                        _buildInfoRow('Phone', user.phone ?? 'Not provided'),
                        const Divider(),
                        
                        // Role info
                        _buildInfoRow('Role', user.role.toUpperCase()),
                        const Divider(),
                        
                        // Status info
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Status',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getStatusColor(user.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                user.status.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
// Account info card
Card(
  child: Padding(
    padding: const EdgeInsets.all(20.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Information',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),

        _buildInfoRow('User ID',    user.id),
        _buildInfoRow('User Type',  user.role.toUpperCase()),
        _buildInfoRow(
          'Member Since',
          '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
        ),
        _buildInfoRow('Status',     user.isActive ? 'Active' : 'Inactive'),
       ],
            ),
  ),
),
const SizedBox(height: 24),
                  // Help & Support card
                  Card(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Icon(
                                Icons.help_center,
                                color: Theme.of(context).colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Help & Support',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ListTile(
                          leading: Icon(
                            Icons.question_answer,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('FAQ'),
                          subtitle: const Text('Frequently asked questions'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openHelpSupport('faq'),
                        ),
                        Divider(color: Theme.of(context).colorScheme.outline),
                        ListTile(
                          leading: Icon(
                            Icons.contact_support,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('Contact Support'),
                          subtitle: const Text('Get in touch with our support team'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openHelpSupport('contact'),
                        ),
                        Divider(color: Theme.of(context).colorScheme.outline),
                        ListTile(
                          leading: Icon(
                            Icons.bug_report,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('Report Issue'),
                          subtitle: const Text('Report a bug or technical issue'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openHelpSupport('report'),
                        ),
                        Divider(color: Theme.of(context).colorScheme.outline),
                        ListTile(
                          leading: Icon(
                            Icons.feedback,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('Send Feedback'),
                          subtitle: const Text('Share your thoughts and suggestions'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openHelpSupport('feedback'),
                        ),
                        Divider(color: Theme.of(context).colorScheme.outline),
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return ListTile(
                              leading: Icon(
                                themeProvider.themeMode == ThemeMode.dark
                                    ? Icons.light_mode
                                    : Icons.dark_mode,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              title: const Text('Theme'),
                              subtitle: Text(
                                themeProvider.themeMode == ThemeMode.dark
                                    ? 'Dark Mode'
                                    : 'Light Mode',
                              ),
                              trailing: Switch(
                                value: themeProvider.themeMode == ThemeMode.dark,
                                onChanged: (value) {
                                  themeProvider.setTheme(
                                    value ? ThemeMode.dark : ThemeMode.light,
                                  );
                                },
                              ),
                              onTap: () {
                                themeProvider.toggleTheme();
                              },
                            );
                          },
                        ),
                        Divider(color: Theme.of(context).colorScheme.outline),
                        ListTile(
                          leading: Icon(
                            Icons.info,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: const Text('About'),
                          subtitle: const Text('App version and information'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _showAboutDialog,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        if (authProvider.currentUser?.isActive ?? false) {
                          await _logout();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Logout'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openHelpSupport(String type) {
    String title = '';
    String content = '';
    IconData icon = Icons.help;
    
    switch (type) {
      case 'faq':
        title = 'Frequently Asked Questions';
        icon = Icons.question_answer;
        content = '''Q: How do I renew my library membership?
A: Your membership is automatically managed by the admin. Contact support if you need assistance.

Q: How do I report a lost book?
A: Use the "Report Issue" option in Help & Support to report any lost items.

Q: Can I extend my library hours?
A: Library hours are set by the administration. Contact support for special requests.

Q: How do I update my contact information?
A: Your personal information is read-only for security. Contact admin to make changes.''';
        break;
      case 'contact':
        title = 'Contact Support';
        icon = Icons.contact_support;
        content = '''📧 Email: support@library.com
📞 Phone: +1 (555) 123-4567
🕒 Hours: Mon-Fri 9AM-5PM

📍 Address:
Library Management System
123 Main Street
City, State 12345

For urgent issues, please call during business hours. For general inquiries, email is preferred.''';
        break;
      case 'report':
        title = 'Report an Issue';
        icon = Icons.bug_report;
        content = '''To report a technical issue or bug:

1. Describe the problem in detail
2. Include steps to reproduce the issue
3. Mention your device and app version
4. Take screenshots if applicable

📧 Send reports to: bugs@library.com

Our technical team will respond within 24-48 hours.''';
        break;
      case 'feedback':
        title = 'Send Feedback';
        icon = Icons.feedback;
        content = '''We value your feedback! Help us improve the app:

• Share your suggestions for new features
• Tell us about your user experience
• Report any usability issues
• Rate your overall satisfaction

📧 Feedback: feedback@library.com

Your input helps us make the app better for everyone!''';
        break;
    }
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.5,
              ),
            ),
          ),
          actions: [
            if (type == 'contact' || type == 'report' || type == 'feedback')
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  // Here you could implement email launching functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Opening email app...'),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.email),
                label: const Text('Send Email'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
  

  


  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Library App',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.local_library,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      children: [
        Text(
          'A modern library management system for users to manage their library experience.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          title: Text(
            'Logout',
            style: AppTextStyles.heading3,
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: AppTextStyles.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}
