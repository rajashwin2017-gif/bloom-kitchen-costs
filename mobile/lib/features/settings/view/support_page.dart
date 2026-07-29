import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  static final _supportEmail = Uri.parse('mailto:support@zenchef.app');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            'Help with your Zen Chef account, data, and kitchen costing tools.',
            style: TextStyle(fontSize: 14, height: 1.45, color: t.mutedForeground),
          ),
          const SizedBox(height: 20),
          _SettingsCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline),
              title: const Text('Email support'),
              subtitle: const Text('support@zenchef.app'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => launchUrl(_supportEmail),
            ),
          ),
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
          const SizedBox(height: 28),
          Text(
            'COMMON QUESTIONS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.mutedForeground, letterSpacing: 0.4),
          ),
          const SizedBox(height: 12),
          const _Faq(
            q: 'How do I delete my account?',
            a: 'Go to Settings → Delete account and confirm. This permanently removes your login '
                'and all kitchen data. It cannot be undone.',
          ),
          const _Faq(
            q: 'Why am I asked for notification permission?',
            a: 'Zen Chef can show local low-stock alerts on this device when an ingredient drops '
                'to or below its threshold. These stay on your phone — we do not send remote push '
                'notifications. You can change this anytime in iOS Settings.',
          ),
          const _Faq(
            q: 'Is my kitchen data shared with other restaurants?',
            a: 'No. Each account only sees its own ingredients, recipes, menu items, and stock.',
          ),
          const _Faq(
            q: 'How do I export my data?',
            a: 'Use the CSV export / share actions in the app (for example from Stock). For a full '
                'wipe, use Delete account.',
          ),
        ],
      ),
    );
  }
}

class _Faq extends StatelessWidget {
  final String q;
  final String a;

  const _Faq({required this.q, required this.a});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(a, style: TextStyle(fontSize: 14, height: 1.45, color: t.mutedForeground)),
        ],
      ),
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
      decoration: BoxDecoration(
        color: t.card,
        border: Border.all(color: t.border),
        borderRadius: BorderRadius.circular(kRadius + 4),
      ),
      child: child,
    );
  }
}
