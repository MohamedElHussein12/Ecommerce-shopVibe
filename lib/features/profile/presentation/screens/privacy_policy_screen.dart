import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';

/// Formatted static Privacy Policy page.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Last updated: December 2026',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 16),
          const _PolicySection(
            title: '1. Information We Collect',
            body:
                '${AppConstants.appName} stores only the profile details you choose to provide (such as your full name, email address, and optional avatar photo) locally on your device via SharedPreferences. When you browse products, requests are sent directly to the configured product API.',
          ),
          const _PolicySection(
            title: '2. How We Use Your Data',
            body:
                'Your saved information is used solely to personalize your experience, keep you signed in across sessions, persist your Light/Dark theme preference, and remember that you have completed onboarding.',
          ),
          const _PolicySection(
            title: '3. Local Storage & Security',
            body:
                'Session flags and theme settings are kept strictly on your device. Signing out clears your active session token and profile snapshot while keeping your onboarding completion flag intact.',
          ),
          const _PolicySection(
            title: '4. Third-Party Services',
            body:
                'Product catalog data is fetched from DummyJSON (https://dummyjson.com). We do not sell, rent, or trade your personal information to third-party advertisers.',
          ),
          const _PolicySection(
            title: '5. Contact Regarding Privacy',
            body:
                'If you have questions about this policy or want to request removal of your local account data, please contact us at ${AppConstants.supportEmail}.',
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  height: 1.55,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
