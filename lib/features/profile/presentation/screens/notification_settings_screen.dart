import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../data/notification_preferences_api.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_loader.dart';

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

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  Map<String, bool> get _current => {
        'job_alerts': _jobAlerts,
        'application_updates': _applicationUpdates,
        'messages': _messages,
      };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _apply(Map<String, bool> values) {
    _jobAlerts = values['job_alerts'] ?? true;
    _applicationUpdates = values['application_updates'] ?? true;
    _messages = values['messages'] ?? true;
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
        _loadError = context.l10n.couldntLoadSettings;
      });
    }
  }

  /// A switch saves the moment it is tapped. If the server cannot be reached the switch goes
  /// back to where it was, so what the screen shows is always what is saved.
  Future<void> _toggle(void Function(bool) set, bool previous, bool value) async {
    setState(() {
      set(value);
      _isSaving = true;
    });
    try {
      final values = await sl<NotificationPreferencesApi>().save(_current);
      if (!mounted) return;
      setState(() {
        _apply(values);
        _isSaving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.saved), duration: Duration(seconds: 1)));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        set(previous);
        _isSaving = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.couldntSaveThat)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notificationSettings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(AppRouter.profile),
        ),
      ),
      body: ContentReveal(
        ready: !_isLoading,
        child: _isLoading
          ? const Center(child: AppLoader())
          : _loadError != null
              ? EmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: _loadError!,
                  actionLabel: context.l10n.tryAgain,
                  onAction: _loadSettings,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.nsIntro,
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
                              title: context.l10n.jobAlerts,
                              subtitle: context.l10n.nsJobAlertsSub,
                              value: _jobAlerts,
                              onChanged: (v) => _toggle((x) => _jobAlerts = x, _jobAlerts, v),
                            ),
                            const Divider(indent: 72),
                            _buildNotificationOption(
                              icon: Icons.description_outlined,
                              title: context.l10n.applicationUpdates,
                              subtitle: context.l10n.nsApplicationUpdatesSub,
                              value: _applicationUpdates,
                              onChanged: (v) => _toggle((x) => _applicationUpdates = x, _applicationUpdates, v),
                            ),
                            const Divider(indent: 72),
                            _buildNotificationOption(
                              icon: Icons.chat_bubble_outline,
                              title: context.l10n.messages,
                              subtitle: context.l10n.nsMessagesSub,
                              value: _messages,
                              onChanged: (v) => _toggle((x) => _messages = x, _messages, v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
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
      onChanged: _isSaving ? null : onChanged,
    );
  }
}
