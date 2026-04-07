import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _soundEnabled = true;
  bool _notificationsEnabled = true;
  bool _vibrationEnabled = true;
  String _language = 'uk';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      _language = prefs.getString('language') ??
          context.read<UserProvider>().user?.preferredLanguage ??
          'uk';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Налаштування')),
      body: ListView(
        children: [
          // Sound settings
          _sectionHeader('Звук та вібрація'),
          SwitchListTile(
            title: const Text('Звуки гри'),
            subtitle: const Text('Звуки при ходах та подіях'),
            value: _soundEnabled,
            secondary: const Icon(Icons.volume_up),
            onChanged: (val) {
              setState(() => _soundEnabled = val);
              _saveSetting('sound_enabled', val);
            },
          ),
          SwitchListTile(
            title: const Text('Вібрація'),
            subtitle: const Text('Тактильний відгук'),
            value: _vibrationEnabled,
            secondary: const Icon(Icons.vibration),
            onChanged: (val) {
              setState(() => _vibrationEnabled = val);
              _saveSetting('vibration_enabled', val);
            },
          ),
          const Divider(),
          // Notification settings
          _sectionHeader('Сповіщення'),
          SwitchListTile(
            title: const Text('Push-сповіщення'),
            subtitle: const Text('Запрошення та оновлення ігор'),
            value: _notificationsEnabled,
            secondary: const Icon(Icons.notifications),
            onChanged: (val) {
              setState(() => _notificationsEnabled = val);
              _saveSetting('notifications_enabled', val);
            },
          ),
          const Divider(),
          // Language settings
          _sectionHeader('Мова'),
          RadioListTile<String>(
            title: const Text('Українська'),
            value: 'uk',
            groupValue: _language,
            secondary: const Text('🇺🇦'),
            onChanged: (val) {
              setState(() => _language = val!);
              _saveSetting('language', val!);
              context.read<UserProvider>().updateProfile(preferredLanguage: val);
            },
          ),
          RadioListTile<String>(
            title: const Text('English'),
            value: 'en',
            groupValue: _language,
            secondary: const Text('🇬🇧'),
            onChanged: (val) {
              setState(() => _language = val!);
              _saveSetting('language', val!);
              context.read<UserProvider>().updateProfile(preferredLanguage: val);
            },
          ),
          const Divider(),
          // Account settings
          _sectionHeader('Акаунт'),
          ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Змінити пароль'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showChangePasswordDialog(),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Видалити акаунт', style: TextStyle(color: Colors.red)),
            onTap: () => _showDeleteAccountDialog(),
          ),
          const Divider(),
          // About section
          _sectionHeader('Про додаток'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Версія'),
            trailing: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Політика конфіденційності'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Змінити пароль'),
        content: Text(
          'Надіслати лист для зміни паролю на ${user.email}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await authProvider.sendPasswordReset(user.email);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Лист відправлено!')),
                );
              }
            },
            child: const Text('Надіслати'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити акаунт?'),
        content: const Text(
          'Цю дію неможливо скасувати. Всі ваші дані будуть видалені.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Implement account deletion
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
  }
}
