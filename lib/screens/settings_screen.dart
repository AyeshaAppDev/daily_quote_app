import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);
  
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = false;
  TimeOfDay _notificationTime = const TimeOfDay(hour: 9, minute: 0);
  final List<String> _fontOptions = ['Roboto', 'Poppins', 'Lato', 'Open Sans', 'Montserrat'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    _notificationsEnabled = DatabaseService.getSetting<bool>('notifications_enabled', defaultValue: false) ?? false;
    final hour = DatabaseService.getSetting<int>('notification_hour', defaultValue: 9) ?? 9;
    final minute = DatabaseService.getSetting<int>('notification_minute', defaultValue: 0) ?? 0;
    _notificationTime = TimeOfDay(hour: hour, minute: minute);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: themeProvider.isDarkMode
                ? [Colors.grey[900]!, Colors.grey[800]!]
                : [Colors.blue[50]!, Colors.white],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSectionHeader('Appearance'),
            _buildThemeToggle(themeProvider),
            _buildFontSelector(themeProvider),
            _buildFontSizeSlider(themeProvider),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Notifications'),
            _buildNotificationToggle(),
            if (_notificationsEnabled) _buildNotificationTime(),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('Data'),
            _buildClearDataOption(),
            
            const SizedBox(height: 24),
            
            _buildSectionHeader('About'),
            _buildAboutInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildThemeToggle(ThemeProvider themeProvider) {
    return Card(
      child: ListTile(
        leading: Icon(
          themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
          color: Theme.of(context).primaryColor,
        ),
        title: const Text('Dark Mode'),
        subtitle: Text(themeProvider.isDarkMode ? 'Enabled' : 'Disabled'),
        trailing: Switch(
          value: themeProvider.isDarkMode,
          onChanged: (value) => themeProvider.toggleTheme(),
        ),
      ),
    );
  }

  Widget _buildFontSelector(ThemeProvider themeProvider) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.font_download,
          color: Theme.of(context).primaryColor,
        ),
        title: const Text('Font Family'),
        subtitle: Text(themeProvider.selectedFont),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => _showFontSelector(themeProvider),
      ),
    );
  }

  Widget _buildFontSizeSlider(ThemeProvider themeProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.format_size,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 16),
                const Text(
                  'Font Size',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('A', style: TextStyle(fontSize: 12)),
                Expanded(
                  child: Slider(
                    value: themeProvider.fontSize,
                    min: 14.0,
                    max: 24.0,
                    divisions: 10,
                    label: '${themeProvider.fontSize.round()}',
                    onChanged: (value) => themeProvider.setFontSize(value),
                  ),
                ),
                const Text('A', style: TextStyle(fontSize: 20)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationToggle() {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.notifications,
          color: Theme.of(context).primaryColor,
        ),
        title: const Text('Daily Notifications'),
        subtitle: Text(_notificationsEnabled ? 'Enabled' : 'Disabled'),
        trailing: Switch(
          value: _notificationsEnabled,
          onChanged: _toggleNotifications,
        ),
      ),
    );
  }

  Widget _buildNotificationTime() {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.schedule,
          color: Theme.of(context).primaryColor,
        ),
        title: const Text('Notification Time'),
        subtitle: Text(_notificationTime.format(context)),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: _selectNotificationTime,
      ),
    );
  }

  Widget _buildClearDataOption() {
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.delete_forever,
          color: Colors.red,
        ),
        title: const Text('Clear All Data'),
        subtitle: const Text('Remove all saved quotes and settings'),
        onTap: _showClearDataDialog,
      ),
    );
  }

  Widget _buildAboutInfo() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.info,
              color: Theme.of(context).primaryColor,
            ),
            title: const Text('Daily Quote App'),
            subtitle: const Text('Version 1.0.0'),
          ),
          const Divider(),
          ListTile(
            leading: Icon(
              Icons.code,
              color: Theme.of(context).primaryColor,
            ),
            title: const Text('Made with Flutter'),
            subtitle: const Text('Inspire your day, every day'),
          ),
        ],
      ),
    );
  }

  void _showFontSelector(ThemeProvider themeProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _fontOptions.map((font) {
            return ListTile(
              title: Text(font),
              leading: Radio<String>(
                value: font,
                groupValue: themeProvider.selectedFont,
                onChanged: (value) {
                  if (value != null) {
                    themeProvider.setFont(value);
                    Navigator.pop(context);
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await DatabaseService.saveSetting('notifications_enabled', value);
    
    if (value) {
      await NotificationService.scheduleDailyNotification(
        _notificationTime.hour,
        _notificationTime.minute,
      );
    } else {
      await NotificationService.cancelAllNotifications();
    }
  }

  void _selectNotificationTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _notificationTime,
    );
    
    if (picked != null && picked != _notificationTime) {
      setState(() => _notificationTime = picked);
      await DatabaseService.saveSetting('notification_hour', picked.hour);
      await DatabaseService.saveSetting('notification_minute', picked.minute);
      
      if (_notificationsEnabled) {
        await NotificationService.scheduleDailyNotification(
          picked.hour,
          picked.minute,
        );
      }
    }
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will remove all your saved quotes, favorites, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearAllData();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _clearAllData() async {
    // Clear all data logic would go here
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All data cleared'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}