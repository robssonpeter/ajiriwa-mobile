import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../data/notification_preferences_api.dart';
import '../../../../core/theme/app_theme.dart';

/// Notification Settings Screen - allows users to configure their notification preferences
class NotificationSettingsScreen extends StatefulWidget {
  /// Constructor
  const NotificationSettingsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // Server-side preferences: they decide which pushes are sent to this account.
  bool _jobAlerts = true;
  bool _applicationUpdates = true;
  bool _messages = true;

  // Last values known to be saved, to tell whether anything changed.
  Map<String, bool> _saved = const {};
  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  Map<String, bool> get _current => {
        'job_alerts': _jobAlerts,
        'application_updates': _applicationUpdates,
        'messages': _messages,
      };

  bool get _dirty =>
      !_isLoading && _loadError == null && !mapEquals(_current, _saved);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _apply(Map<String, bool> values) {
    _jobAlerts = values['job_alerts'] ?? true;
    _applicationUpdates = values['application_updates'] ?? true;
    _messages = values['messages'] ?? true;
    _saved = Map.of(_current);
  }

  Future<void> _loadSettings() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final values = await sl<NotificationPreferencesApi>().load();
      if (!mounted) return;
      setState(() {
        _apply(values);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = "We couldn't load your settings.";
      });
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);
    try {
      final values = await sl<NotificationPreferencesApi>().save(_current);
      if (!mounted) return;
      setState(() {
        _apply(values);
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notification settings saved')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Couldn't save your settings. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(AppRouter.profile),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? EmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: _loadError!,
                  actionLabel: 'Try again',
                  onAction: _loadSettings,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Choose which updates are sent to your phone. Everything still appears in your notifications list.',
                        style: TextStyle(
                            fontSize: 15, color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _buildNotificationOption(
                              icon: Icons.notifications_active_outlined,
                              title: 'Job Alerts',
                              subtitle: 'New jobs that match your profile',
                              value: _jobAlerts,
                              onChanged: (v) => setState(() => _jobAlerts = v),
                            ),
                            const Divider(indent: 72),
                            _buildNotificationOption(
                              icon: Icons.description_outlined,
                              title: 'Application Updates',
                              subtitle: 'Changes to your job applications',
                              value: _applicationUpdates,
                              onChanged: (v) =>
                                  setState(() => _applicationUpdates = v),
                            ),
                            const Divider(indent: 72),
                            _buildNotificationOption(
                              icon: Icons.chat_bubble_outline,
                              title: 'Messages',
                              subtitle: 'New messages from employers',
                              value: _messages,
                              onChanged: (v) => setState(() => _messages = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed:
                              _dirty && !_isSaving ? _saveSettings : null,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2.5, color: Colors.white),
                                )
                              : const Text('Save Settings'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildNotificationOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22, color: Theme.of(context).colorScheme.secondary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}
