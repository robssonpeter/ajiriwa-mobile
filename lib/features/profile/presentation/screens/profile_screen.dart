import 'delete_account_screen.dart';
import '../../../cv_assistant/presentation/start_cv_assistant.dart';
import '../../../../core/widgets/language_choice.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/bloc.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../auth/domain/entities/user_display.dart';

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
              title: Text(context.l10n.myProfile),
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
                    _buildSectionHeader(context.l10n.switchProfile),
                    const SizedBox(height: 16),
                    _buildProfileSwitcher(context, user),
                    const SizedBox(height: 24),
                  ],
                  _buildSectionHeader(context.l10n.myResume),
                  const SizedBox(height: 12),
                  _buildResumeCard(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context.l10n.jobSearch),
                  const SizedBox(height: 12),
                  _buildJobSearchCard(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context.l10n.account),
                  const SizedBox(height: 12),
                  _buildAccountOptions(context),
                  const SizedBox(height: 24),
                  _buildSectionHeader(context.l10n.support),
                  const SizedBox(height: 12),
                  _buildSupportOptions(context),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: Text(context.l10n.logOut),
                      onPressed: () => _showLogoutConfirmationDialog(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Google Play requires deleting the account from inside the app.
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DeleteAccountScreen()),
                      ),
                      style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                      child: Text(context.l10n.deleteAccount),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        } else if (state is AuthLoading) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.myProfile)),
            body: _buildProfileSkeleton(),
          );
        } else {
          Future.microtask(() => context.goNamed(AppRouter.login));
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.myProfile)),
            body: _buildProfileSkeleton(),
          );
        }
      },
    );
  }

  Widget _buildProfileHeader(BuildContext context, User user) {
    final photo = user.displayPhotoUrl;
    final hasPhoto = photo != null;
    final headline = user.headline?.trim();

    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.primaryDeep,
            // The photo sits over the initial, so a photo that fails to load falls back to it.
            foregroundImage: hasPhoto ? NetworkImage(photo) : null,
            onForegroundImageError: hasPhoto ? (_, __) {} : null,
            child: Text(
              user.displayFullName.isNotEmpty ? user.displayFullName[0].toUpperCase() : '?',
              style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            user.displayFullName,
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
            label: Text(context.l10n.editProfile),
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
        title: context.l10n.viewResume,
        onTap: () => context.pushNamed(AppRouter.resumeView),
      ),
      _menuTile(
        icon: Icons.edit_outlined,
        title: context.l10n.editResume,
        onTap: () => context.pushNamed(AppRouter.resumeEdit),
      ),
      _menuTile(
        icon: Icons.auto_awesome_outlined,
        title: context.l10n.makeCvForMe,
        subtitle: context.l10n.makeCvEntrySubtitle,
        onTap: () => startCvAssistant(context),
      ),
      _menuTile(
        icon: Icons.upload_file_outlined,
        title: context.l10n.certificationsAndAwards,
        onTap: () => context.pushNamed(AppRouter.resumeEditAwards),
      ),
    ]);
  }

  Widget _buildJobSearchCard(BuildContext context) {
    return _menuCard([
      _menuTile(
        icon: Icons.assignment_outlined,
        title: context.l10n.myAssessments,
        onTap: () => context.push(AppRouter.assessmentsPath),
      ),
      _menuTile(
        icon: Icons.event_available_outlined,
        title: context.l10n.myInterviews,
        onTap: () => context.push(AppRouter.interviewsPath),
      ),
      _menuTile(
        icon: Icons.auto_awesome_outlined,
        title: context.l10n.autoApply,
        subtitle: context.l10n.autoApplySubtitle,
        onTap: () => context.pushNamed(AppRouter.autoApply),
      ),
      _menuTile(
        icon: Icons.notifications_active_outlined,
        title: context.l10n.jobAlerts,
        subtitle: context.l10n.jobAlertsSubtitle,
        onTap: () => context.pushNamed(AppRouter.jobAlerts),
      ),
    ]);
  }

  Widget _buildAccountOptions(BuildContext context) {
    final language = sl<LocaleController>();

    return _menuCard([
      _menuTile(
        icon: Icons.translate,
        title: context.l10n.language,
        subtitle: language.value.languageCode == 'sw' ? 'Kiswahili' : 'English',
        onTap: () async {
          await _showLanguageSheet(context);
          if (mounted) setState(() {});
        },
      ),
      _menuTile(
        icon: Icons.person_outline,
        title: context.l10n.personalInformation,
        onTap: () => context.pushNamed(AppRouter.resumeEditPersonal),
      ),
      _menuTile(
        icon: Icons.lock_outline,
        title: context.l10n.changePassword,
        onTap: () => context.pushNamed(AppRouter.changePassword),
      ),
      _menuTile(
        icon: Icons.notifications_none,
        title: context.l10n.notificationSettings,
        onTap: () => context.pushNamed(AppRouter.notificationSettings),
      ),
      _menuTile(
        icon: Icons.brightness_6_outlined,
        title: context.l10n.appearance,
        subtitle: switch (sl<ThemeController>().value) {
          ThemeMode.light => context.l10n.appearanceLight,
          ThemeMode.dark => context.l10n.appearanceDark,
          ThemeMode.system => context.l10n.appearanceSystem,
        },
        onTap: () async {
          await _showAppearanceSheet(context);
          if (mounted) setState(() {});
        },
      ),
    ]);
  }

  Future<void> _showLanguageSheet(BuildContext context) {
    final controller = sl<LocaleController>();

    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  // In both languages, so someone in the wrong one can find it (it read "Language / Language").
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'sw' ? 'Lugha / Language' : 'Language / Lugha',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                ),
              ),
              LanguageOptions(
                selected: controller.value,
                onSelected: (locale) async {
                  await controller.set(locale);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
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
                    child: Text(context.l10n.appearance,
                        style: Theme.of(ctx).textTheme.titleMedium),
                  ),
                ),
                for (final option in [
                  (ThemeMode.system, context.l10n.appearanceSystem, Icons.smartphone),
                  (ThemeMode.light, context.l10n.appearanceLight, Icons.light_mode_outlined),
                  (ThemeMode.dark, context.l10n.appearanceDark, Icons.dark_mode_outlined),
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
        title: context.l10n.helpCenter,
        // /help does not exist on the website (it opened a 404); the FAQ page does.
        onTap: () => _launchUrl('https://www.ajiriwa.net/faqs'),
      ),
      _menuTile(
        icon: Icons.mail_outline,
        title: context.l10n.contactSupport,
        onTap: () => _launchUrl('mailto:support@ajiriwa.net'),
      ),
      _menuTile(
        icon: Icons.info_outline,
        title: context.l10n.aboutAjiriwa,
        onTap: () => _showAboutDialog(context),
      ),
    ]);
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      // Web pages open in an in-app tab, so Back returns to the app; mail opens the mail app.
      await launchUrl(uri, mode: uri.scheme.startsWith('http') ? LaunchMode.inAppBrowserView : LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.couldNotOpenUrl(url))),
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
        Text(
          context.l10n.aboutAjiriwaText,
        ),
        const SizedBox(height: 8),
        Text(context.l10n.visitUs),
      ],
    );
  }

  Widget _buildProfileSkeleton() {
    return Skeleton(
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
        title: Text(context.l10n.logOut),
        content: Text(context.l10n.logOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(LogoutEvent());
              Future.delayed(const Duration(milliseconds: 100), () {
                context.goNamed(AppRouter.login);
              });
            },
            child: Text(context.l10n.logOut),
          ),
        ],
      ),
    );
  }
}
