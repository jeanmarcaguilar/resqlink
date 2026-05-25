import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text_styles.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _biometricEnabled = false;
  String _language = 'English';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool('darkMode') ?? false;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      _locationEnabled = prefs.getBool('locationEnabled') ?? true;
      _biometricEnabled = prefs.getBool('biometricEnabled') ?? false;
      _language = prefs.getString('language') ?? 'English';
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _signOut() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _authService.signOut();
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed('/');
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        children: [
          // Account Section
          _SectionHeader(title: 'Account'),
          _SettingsTile(
            icon: Icons.person,
            title: 'Edit Profile',
            onTap: () {
              // Navigate to profile edit
            },
          ),
          _SettingsTile(
            icon: Icons.lock,
            title: 'Change Password',
            onTap: () {
              // Navigate to password change
            },
          ),
          _SettingsTile(
            icon: Icons.security,
            title: 'Privacy Settings',
            onTap: () {
              // Navigate to privacy settings
            },
          ),

          // App Settings
          _SectionHeader(title: 'App Settings'),
          _SwitchTile(
            icon: Icons.dark_mode,
            title: 'Dark Mode',
            subtitle: 'Use dark theme',
            value: _darkMode,
            onChanged: (value) {
              setState(() {
                _darkMode = value;
              });
              _saveSetting('darkMode', value);
            },
          ),
          _SettingsTile(
            icon: Icons.language,
            title: 'Language',
            trailing: Text(_language),
            onTap: () {
              // Show language selection
            },
          ),

          // Notifications
          _SectionHeader(title: 'Notifications'),
          _SwitchTile(
            icon: Icons.notifications,
            title: 'Push Notifications',
            subtitle: 'Receive emergency alerts',
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _saveSetting('notificationsEnabled', value);
            },
          ),
          _SwitchTile(
            icon: Icons.volume_up,
            title: 'Sound',
            subtitle: 'Alert sounds',
            value: true,
            onChanged: (value) {
              // Toggle sound
            },
          ),
          _SwitchTile(
            icon: Icons.vibration,
            title: 'Vibration',
            subtitle: 'Vibrate on alerts',
            value: true,
            onChanged: (value) {
              // Toggle vibration
            },
          ),

          // Location
          _SectionHeader(title: 'Location'),
          _SwitchTile(
            icon: Icons.location_on,
            title: 'Location Services',
            subtitle: 'Share location during emergencies',
            value: _locationEnabled,
            onChanged: (value) {
              setState(() {
                _locationEnabled = value;
              });
              _saveSetting('locationEnabled', value);
            },
          ),

          // Security
          _SectionHeader(title: 'Security'),
          _SwitchTile(
            icon: Icons.fingerprint,
            title: 'Biometric Login',
            subtitle: 'Use fingerprint or face ID',
            value: _biometricEnabled,
            onChanged: (value) {
              setState(() {
                _biometricEnabled = value;
              });
              _saveSetting('biometricEnabled', value);
            },
          ),

          // Emergency Settings
          _SectionHeader(title: 'Emergency Settings'),
          _SettingsTile(
            icon: Icons.timer,
            title: 'SOS Timer',
            subtitle: 'Adjust long-press duration',
            onTap: () {
              // Show timer settings
            },
          ),
          _SettingsTile(
            icon: Icons.contacts,
            title: 'Emergency Contacts',
            subtitle: 'Manage emergency contacts',
            onTap: () {
              // Navigate to contacts
            },
          ),

          // About
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info,
            title: 'About ResQLink',
            subtitle: 'Version 1.0.0',
            onTap: () {
              // Show about dialog
            },
          ),
          _SettingsTile(
            icon: Icons.description,
            title: 'Terms & Conditions',
            onTap: () {
              // Show terms
            },
          ),
          _SettingsTile(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            onTap: () {
              // Show privacy policy
            },
          ),

          const SizedBox(height: AppSpacing.xl),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ElevatedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
              label: const Text('Sign Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Text(
        title,
        style: AppTextStyles.headlineSmall(context).copyWith(
          color: AppColors.primary,
          fontSize: 16,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final Function(bool) onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      value: value,
      onChanged: onChanged,
    );
  }
}
