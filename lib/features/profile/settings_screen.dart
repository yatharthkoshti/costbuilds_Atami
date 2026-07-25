import 'package:flutter/material.dart';
import '../../core/theme/atami_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _batteryOpt = false;
  String _language = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AtamiTheme.background,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildToggle(Icons.notifications, 'Notifications', 'Receive push alerts', _notifications, (v) => setState(() => _notifications = v)),
          _buildToggle(Icons.battery_charging_full, 'Battery Optimization', 'Allow background tracking', _batteryOpt, (v) => setState(() => _batteryOpt = v)),
          ListTile(
            leading: const Icon(Icons.language, color: AtamiTheme.text),
            title: const Text('Language', style: TextStyle(color: AtamiTheme.text)),
            subtitle: Text(_language, style: const TextStyle(color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Language settings coming soon.')));
            },
          ),
          ListTile(
            leading: const Icon(Icons.color_lens, color: AtamiTheme.text),
            title: const Text('Theme', style: TextStyle(color: AtamiTheme.text)),
            subtitle: const Text('Dark Mode (Default)', style: TextStyle(color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Theme customization coming soon.')));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildToggle(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AtamiTheme.primary,
      secondary: Icon(icon, color: AtamiTheme.text),
      title: Text(title, style: const TextStyle(color: AtamiTheme.text)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey)),
    );
  }
}
