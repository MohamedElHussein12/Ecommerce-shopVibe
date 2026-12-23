import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/validators.dart';

/// Formatted Contact Us page with support details and an inquiry form.
class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    _subjectController.clear();
    _messageController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Message received! Our support team will get back to you shortly.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Contact Us')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: [
                const _ContactTile(
                  icon: Icons.email_outlined,
                  label: 'Email Support',
                  value: AppConstants.supportEmail,
                ),
                const Divider(indent: 56),
                const _ContactTile(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: AppConstants.supportPhone,
                ),
                const Divider(indent: 56),
                const _ContactTile(
                  icon: Icons.location_on_outlined,
                  label: 'Office',
                  value: AppConstants.companyAddress,
                ),
                const Divider(indent: 56),
                const _ContactTile(
                  icon: Icons.language_rounded,
                  label: 'Website',
                  value: AppConstants.websiteUrl,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Send Us a Message',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _subjectController,
                      validator: (v) =>
                          Validators.requiredField(v, fieldName: 'Subject'),
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        hintText: 'Order inquiry, feedback...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _messageController,
                      maxLines: 4,
                      validator: (v) =>
                          Validators.requiredField(v, fieldName: 'Message'),
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        hintText: 'How can we help you today?',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _sendMessage,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Send Message'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
      subtitle: Text(
        value,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
