import 'package:bloc_examples/privacy_policy/model/privay_policy_model.dart';
import 'package:bloc_examples/privacy_policy/views/privacy_tile.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const String _lastUpdated = 'September 24, 2026';
  static const String _appName = 'App Name';
  static const String _companyName = 'Your Company Name';
  static const String _contactEmail = 'support@yourapp.com';

  static List<PrivayPolicyModel> list = [
    PrivayPolicyModel(
      id: 1,
      title: 'Introduction',
      description:
          '$_companyName ("we", "our", or "us") operates the $_appName mobile application. '
          'This Privacy Policy explains how we collect, use, and protect your information '
          'when you use our app.',
    ),
    PrivayPolicyModel(
      id: 2,
      title: 'Information We Collect',
      description:
          'We may collect the following types of information:\n\n'
          '• Account information: email address and password when you sign up\n'
          '• Usage data: gameplay statistics, scores, and app interactions\n'
          '• Device information: device type, operating system, and app version\n'
          '• Log data: IP address, access times, and crash reports',
    ),
    PrivayPolicyModel(
      id: 3,
      title: 'How We Use Your Information',
      description:
          'We use the collected information to:\n\n'
          '• Provide, operate, and maintain the app\n'
          '• Authenticate your account and keep it secure\n'
          '• Improve and personalize your experience\n'
          '• Communicate with you, including password resets and updates\n'
          '• Monitor usage and detect, prevent technical issues',
    ),
    PrivayPolicyModel(
      id: 4,
      title: 'Data Storage & Security',
      description:
          'Your data is stored securely using Supabase infrastructure. We implement '
          'industry-standard security measures, including encrypted connections and '
          'hashed passwords, to protect your information from unauthorized access, '
          'alteration, or disclosure.',
    ),
    PrivayPolicyModel(
      id: 5,
      title: 'Third-Party Services',
      description:
          'We may use third-party services (such as Supabase for authentication and '
          'database services) that collect information used to identify you. These '
          'third parties have their own privacy policies governing the use of such '
          'information.',
    ),
    PrivayPolicyModel(
      id: 6,
      title: 'Your Data Rights',
      description:
          'You have the right to:\n\n'
          '• Access the personal data we hold about you\n'
          '• Request correction of inaccurate data\n'
          '• Request deletion of your account and associated data\n'
          '• Withdraw consent for data processing at any time',
    ),
    PrivayPolicyModel(
      id: 7,
      title: 'Data Retention',
      description:
          'We retain your personal information only for as long as necessary to '
          'provide our services and fulfill the purposes outlined in this policy, '
          'unless a longer retention period is required by law.',
    ),
    PrivayPolicyModel(
      id: 8,
      title: 'Children\'s Privacy',
      description:
          'Our app is not directed to children under 13. We do not knowingly collect '
          'personal information from children under 13. If you believe a child has '
          'provided us with personal information, please contact us.',
    ),
    PrivayPolicyModel(
      id: 9,
      title: 'Changes to This Policy',
      description:
          'We may update this Privacy Policy from time to time. We will notify you of '
          'any changes by posting the new policy on this page and updating the '
          '"Last updated" date.',
    ),
    PrivayPolicyModel(
      id: 10,
      title: 'Contact Us',
      description:
          'If you have any questions about this Privacy Policy, please contact us at:\n\n',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      title: 'Privacy Policy',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 50),
        physics: const BouncingScrollPhysics(),
        children: [
          Text(
            _appName,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Last updated: $_lastUpdated',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 24),

          ...List.generate(list.length, (i) {
            return PrivacyTile(rule: list[i]);
          }),
          const Align(
            alignment: AlignmentGeometry.center,
            child: Text(
              _contactEmail,
              style: TextStyle(color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
