import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/bloc.dart';

/// Profile screen
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          final user = state.user;
          return Scaffold(
            appBar: AppBar(
              title: const Text('My Profile'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () =>
                      context.pushNamed(AppRouter.notificationSettings),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(context, user),
                  const SizedBox(height: 24),
                  if (user.candidates != null &&
                      user.candidates!.length > 1) ...[
                    _buildSectionHeader('Switch Profile'),
                    const SizedBox(height: 16),
                    _buildProfileSwitcher(context, user),
                    const SizedBox(height: 24),
                  ],
                  _buildSectionHeader('My Resume'),
                  const SizedBox(height: 12),
                  _buildResumeCard(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Job Search'),
                  const SizedBox(height: 12),
                  _buildJobSearchCard(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Account'),
                  const SizedBox(height: 12),
                  _buildAccountOptions(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Support'),
                  const SizedBox(height: 12),
                  _buildSupportOptions(context),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Log out'),
                      onPressed: () => _showLogoutConfirmationDialog(context),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        } else if (state is AuthLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Profile')),
            body: _buildProfileSkeleton(),
          );
        } else {
          Future.microtask(() => context.goNamed(AppRouter.login));
          return Scaffold(
            appBar: AppBar(title: const Text('My Profile')),
            body: _buildProfileSkeleton(),
          );
        }
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context, User user) {
    final hasPhoto = user.photoUrl != null &&
        user.photoUrl!.isNotEmpty &&
        !user.photoUrl!.contains('ui-avatars.com');
    final headline = user.headline?.trim();

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.primaryDeep,
            // The photo sits over the initial, so a photo that fails to load falls back to it.
            foregroundImage: hasPhoto ? NetworkImage(user.photoUrl!) : null,
            onForegroundImageError: hasPhoto ? (_, __) {} : null,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface),
          ),
          if (headline != null && headline.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 2),
          Text(user.email, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit Profile'),
            onPressed: () => context.pushNamed(AppRouter.resumeEditPersonal),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }

  /// A menu row with the icon in a tinted tile.
  Widget _menuTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 22, color: Theme.of(context).colorScheme.secondary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: onTap,
    );
  }

  Widget _menuCard(List<Widget> tiles) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const Divider(indent: 72),
            tiles[i],
          ],
        ],
      ),
    );
  }

  Widget _buildProfileSwitcher(BuildContext context, User user) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: user.candidates!.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final candidate = user.candidates![index];
          final isSelected = candidate['id'] == user.selectedCandidateId;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isSelected
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.person,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            title: Text(
              candidate['label'] ?? 'CV #${candidate['id']}',
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color:
                    isSelected ? Theme.of(context).colorScheme.primary : null,
              ),
            ),
            subtitle:
                candidate['title'] != null ? Text(candidate['title']) : null,
            trailing: isSelected
                ? Icon(Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary)
                : null,
            onTap: isSelected
                ? null
                : () => context
                    .read<AuthBloc>()
                    .add(SwitchCandidateEvent(candidate['id'])),
          );
        },
      ),
    );
  }

  Widget _buildResumeCard(BuildContext context) {
    return _menuCard([
      _menuTile(
        icon: Icons.description_outlined,
        title: 'View Resume',
        onTap: () => context.pushNamed(AppRouter.resumeView),
      ),
      _menuTile(
        icon: Icons.edit_outlined,
        title: 'Edit Resume',
        onTap: () => context.pushNamed(AppRouter.resumeEdit),
      ),
      _menuTile(
        icon: Icons.upload_file_outlined,
        title: 'Upload Documents',
        onTap: () => context.pushNamed(AppRouter.resumeEditAwards),
      ),
    ]);
  }

  Widget _buildJobSearchCard(BuildContext context) {
    return _menuCard([
      _menuTile(
        icon: Icons.auto_awesome_outlined,
        title: 'Auto-Apply',
        subtitle: 'Apply to matching jobs automatically',
        onTap: () => context.pushNamed(AppRouter.autoApply),
      ),
      _menuTile(
        icon: Icons.notifications_active_outlined,
        title: 'Job Alerts',
        subtitle: 'Get notified about matching jobs',
        onTap: () => context.pushNamed(AppRouter.jobAlerts),
      ),
    ]);
  }

  Widget _buildAccountOptions(BuildContext context) {
    return _menuCard([
      _menuTile(
        icon: Icons.person_outline,
        title: 'Personal Information',
        onTap: () => context.pushNamed(AppRouter.resumeEditPersonal),
      ),
      _menuTile(
        icon: Icons.lock_outline,
        title: 'Change Password',
        onTap: () => context.pushNamed(AppRouter.changePassword),
      ),
      _menuTile(
        icon: Icons.notifications_none,
        title: 'Notification Settings',
        onTap: () => context.pushNamed(AppRouter.notificationSettings),
      ),
      _menuTile(
        icon: Icons.brightness_6_outlined,
        title: 'Appearance',
        subtitle: switch (sl<ThemeController>().value) {
          ThemeMode.light => 'Light',
          ThemeMode.dark => 'Dark',
          ThemeMode.system => 'Match my phone',
        },
        onTap: () async {
          await _showAppearanceSheet(context);
          if (mounted) setState(() {});
        },
      ),
    ]);
  }

  Future<void> _showAppearanceSheet(BuildContext context) {
    final controller = sl<ThemeController>();

    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: StatefulBuilder(
            builder: (ctx, setSheetState) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Appearance',
                        style: Theme.of(ctx).textTheme.titleMedium),
                  ),
                ),
                for (final option in const [
                  (ThemeMode.system, 'Match my phone', Icons.smartphone),
                  (ThemeMode.light, 'Light', Icons.light_mode_outlined),
                  (ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
                ])
                  RadioListTile<ThemeMode>(
                    value: option.$1,
                    groupValue: controller.value,
                    title: Text(option.$2),
                    secondary: Icon(option.$3),
                    onChanged: (mode) async {
                      if (mode == null) return;
                      await controller.set(mode);
                      setSheetState(() {});
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSupportOptions(BuildContext context) {
    return _menuCard([
      _menuTile(
        icon: Icons.help_outline,
        title: 'Help Center',
        onTap: () => _launchUrl('https://ajiriwa.net/help'),
      ),
      _menuTile(
        icon: Icons.mail_outline,
        title: 'Contact Support',
        onTap: () => _launchUrl('mailto:support@ajiriwa.net'),
      ),
      _menuTile(
        icon: Icons.info_outline,
        title: 'About Ajiriwa',
        onTap: () => _showAboutDialog(context),
      ),
    ]);
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $url')),
      );
    }
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Ajiriwa',
      applicationVersion: '1.0.0',
      applicationIcon: const FlutterLogo(size: 48),
      children: [
        const Text(
          'Ajiriwa is a job board platform connecting job seekers with employers across Africa.',
        ),
        const SizedBox(height: 8),
        const Text('Visit us at ajiriwa.net'),
      ],
    );
  }

  Widget _buildProfileSkeleton() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.outlineVariant,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface, shape: BoxShape.circle)),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        width: 180,
                        height: 20,
                        decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(4))),
                    const SizedBox(height: 8),
                    Container(
                        width: 140,
                        height: 14,
                        decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(4))),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            ...List.generate(
              4,
              (index) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      width: 100,
                      height: 18,
                      decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 16),
                  Container(
                      width: double.infinity,
                      height: 70,
                      decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12))),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(LogoutEvent());
              Future.delayed(const Duration(milliseconds: 100), () {
                context.goNamed(AppRouter.login);
              });
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
