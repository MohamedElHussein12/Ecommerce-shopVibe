import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_logo.dart';

/// Formatted static About Us page showcasing app mission and highlights.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: AppLogo(size: 84, showText: true, showTagline: true),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                '${AppConstants.appName} is a modern, fast, and thoughtfully crafted mobile shopping experience designed to connect you with everyday essentials, trending tech, beauty, and lifestyle finds — all in one clean interface.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.55,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const _FeatureCard(
            icon: Icons.verified_outlined,
            title: 'Verified Reviews',
            subtitle:
                'Make confident purchases with authentic buyer ratings and detailed feedback on every product.',
          ),
          const SizedBox(height: 12),
          const _FeatureCard(
            icon: Icons.local_offer_outlined,
            title: 'Daily Special Offers',
            subtitle:
                'Discover curated items with 10%+ discounts right from the home carousel.',
          ),
          const SizedBox(height: 12),
          const _FeatureCard(
            icon: Icons.brightness_6_outlined,
            title: 'Adaptive Material 3 Design',
            subtitle:
                'Switch effortlessly between crisp Light and comfortable Dark themes anytime.',
          ),
          const SizedBox(height: 24),
          Text(
            'Version ${AppConstants.appVersion}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle),
        ),
      ),
    );
  }
}
