import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../auth/bloc/auth_bloc.dart';

/// Net-new screen — the website has no settings/profile page at all. Kept
/// intentionally minimal: theme, account email, sign out, app version.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final authState = context.watch<AuthBloc>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (authState.user?.email != null) ...[
            Text('ACCOUNT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
            const SizedBox(height: 8),
            _SettingsCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(authState.user!.email!),
                subtitle: const Text('Signed in'),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Text('APPEARANCE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
          const SizedBox(height: 8),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, mode) {
              return _SettingsCard(
                child: RadioGroup<ThemeMode>(
                  groupValue: mode,
                  onChanged: (m) => context.read<ThemeCubit>().setThemeMode(m!),
                  child: const Column(
                    children: [
                      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, title: Text('System'), value: ThemeMode.system),
                      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, title: Text('Light'), value: ThemeMode.light),
                      RadioListTile<ThemeMode>(contentPadding: EdgeInsets.zero, title: Text('Dark'), value: ThemeMode.dark),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('LEGAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4)),
          const SizedBox(height: 8),
          _SettingsCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy policy'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => context.push('/privacy'),
            ),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.support_agent_outlined),
              title: const Text('Support'),
              trailing: const Icon(Icons.chevron_right, size: 20),
              onTap: () => context.push('/support'),
            ),
          ),
          const SizedBox(height: 20),
          _SettingsCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.logout, color: t.destructive),
              title: Text('Sign out', style: TextStyle(color: t.destructive)),
              onTap: () => context.read<AuthBloc>().add(const AuthLogOutRequested()),
            ),
          ),
          const SizedBox(height: 8),
          _SettingsCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_forever_outlined, color: t.destructive),
              title: Text('Delete account', style: TextStyle(color: t.destructive)),
              onTap: () => _confirmDeleteAccount(context),
            ),
          ),
          const SizedBox(height: 24),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.data == null ? '' : 'v${snapshot.data!.version} (${snapshot.data!.buildNumber})';
              return Center(
                child: Text('Zen Chef · $version', style: TextStyle(fontSize: 11, color: t.mutedForeground)),
              );
            },
          ),
        ],
      ),
    );
  }
}

Future<void> _confirmDeleteAccount(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text(
        'This permanently deletes your account and all data — '
        'ingredients, recipes, menu items, and stock history. '
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Yes, delete everything'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await Supabase.instance.client.rpc('delete_own_account');
    if (!context.mounted) return;
    context.read<AuthBloc>().add(const AuthLogOutRequested());
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to delete account: $e')),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(color: t.card, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(kRadius + 4)),
      child: child,
    );
  }
}
