import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// In-app copy of the public /privacy page. Hosted URL is still required for
/// App Store Connect; this lets users read the policy without leaving the app.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  static const lastUpdated = 'July 29, 2026';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            'Last updated: $lastUpdated',
            style: TextStyle(fontSize: 13, color: t.mutedForeground),
          ),
          const SizedBox(height: 20),
          const _Section(
            title: 'Overview',
            body:
                'Zen Chef (“we”, “our”, or “the app”) helps restaurants track ingredient costs, '
                'recipes, menu pricing, and stock. This policy explains what information we collect, '
                'how we use it, and the choices you have.',
          ),
          const _Section(
            title: 'Information we collect',
            body:
                'We collect only what is needed to run the product:\n\n'
                '• Account information — email address and password when you create an account. '
                'Passwords are handled by our authentication provider and are never stored in plain text by us.\n\n'
                '• Kitchen data you enter — ingredients, recipes, menu items, stock levels, stock '
                'adjustments, costs, and related notes you save in the app.\n\n'
                '• Device preferences — theme preference is stored on your device. Low-stock alerts '
                'use local notifications on your device and are not sent to our servers as push messages.\n\n'
                'We do not collect precise location, contacts, photos, health data, or advertising identifiers.',
          ),
          const _Section(
            title: 'How we use information',
            body:
                '• To authenticate you and keep your kitchen data private to your account\n'
                '• To calculate costs, margins, and stock insights you request in the app\n'
                '• To show local low-stock alerts on your device\n'
                '• To operate, secure, and improve the service\n\n'
                'We do not sell your personal information. We do not use your kitchen data for '
                'third-party advertising.',
          ),
          const _Section(
            title: 'Service providers',
            body:
                'We use Supabase to provide authentication and database hosting. Your account and '
                'kitchen data are stored in that infrastructure. Access is restricted by row-level '
                'security so other users cannot read your kitchen records.',
          ),
          const _Section(
            title: 'Data retention',
            body:
                'We retain your account and kitchen data while your account is active. If you delete '
                'your account from Settings → Delete account, we permanently remove your profile, '
                'authentication record, and associated kitchen data.',
          ),
          const _Section(
            title: 'Your choices',
            body:
                '• Access and update the kitchen data you store in the app at any time\n'
                '• Sign out from Settings\n'
                '• Permanently delete your account and data from Settings\n'
                '• Disable notification permission in your device settings',
          ),
          const _Section(
            title: 'Children’s privacy',
            body:
                'Zen Chef is intended for business use by adults. We do not knowingly collect '
                'personal information from children under 13.',
          ),
          const _Section(
            title: 'Security',
            body:
                'We use industry-standard measures including encrypted connections (HTTPS) and '
                'authenticated, user-scoped database access. Please use a strong, unique password.',
          ),
          const _Section(
            title: 'Contact',
            body:
                'For privacy questions or data requests, email privacy@zenchef.app, or delete your '
                'account from within the app. If you use a different support address on your App '
                'Store listing, that address also applies for privacy inquiries.',
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(fontSize: 14, height: 1.5, color: t.foreground.withValues(alpha: 0.9))),
        ],
      ),
    );
  }
}
