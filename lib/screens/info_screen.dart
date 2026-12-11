import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({
    required this.title,
    required this.icon,
    required this.sections,
    this.onlineUrl,
    super.key,
  });

  factory InfoScreen.about() => const InfoScreen(
    title: 'About Us',
    icon: Icons.info_outline_rounded,
    sections: [
      InfoSection(
        heading: 'Electricity Bill Pakistan',
        body: 'Finance Club develops practical software for Pakistan and international customers. This app brings together electricity bill viewing and energy planning tools in one convenient place.',
      ),
      InfoSection(
        heading: 'What you can do',
        body: '• View a duplicate electricity bill from supported distribution companies.\n• Estimate household electricity consumption and cost.\n• Calculate generator, solar, battery, AC and water-pump requirements.\n• Learn practical ways to reduce energy use.',
      ),
    ],
  );

  factory InfoScreen.disclaimer() => const InfoScreen(
    title: 'Disclaimer',
    icon: Icons.gavel_rounded,
    sections: [
      InfoSection(
        heading: 'Information source',
        body: 'This app does not represent a government entity. It is an online electricity bill viewer and convenience tool. Bill information is obtained from the relevant utility websites and is also publicly available online.',
      ),
      InfoSection(
        heading: 'No responsibility for bill authenticity',
        body: 'The information displayed is provided for convenience. The authors assume no liability or responsibility for errors, omissions, or the genuineness of a bill or document. The information is not applicable in a court or for any legal determination.',
      ),
    ],
  );

  factory InfoScreen.privacy() => const InfoScreen(
    title: 'Privacy Policy',
    icon: Icons.privacy_tip_outlined,
    onlineUrl: AppInfo.privacyPolicyUrl,
    sections: [
      InfoSection(
        heading: 'Your privacy',
        body: 'The app stores the reference numbers you enter so that they can be reused on your device. Calculator inputs and preferences remain on your device unless you explicitly share a result.',
      ),
      InfoSection(
        heading: 'Bill information',
        body: 'When you request a bill, the selected company website receives the reference number and bill category needed to display that bill. No bill data is sold by this app.',
      ),
      InfoSection(
        heading: 'Personal information',
        body: 'The app does not require a user account. Any information handled by a linked utility website is governed by that website\'s own privacy policy.',
      ),
    ],
  );

  final String title;
  final IconData icon;
  final List<InfoSection> sections;

  /// Optional public web URL for the full text of this page.
  final String? onlineUrl;

  Future<void> _openOnline(BuildContext context) async {
    final url = onlineUrl;
    if (url == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    var launched = false;
    try {
      launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      launched = false;
    }
    if (!launched) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not open the privacy policy page.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          FadeSlideIn(
            child: AmbientPulse(
              minScale: 0.94,
              maxScale: 1.06,
              child: Container(
                width: 92,
                height: 92,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 42, color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(height: 20),
          for (var index = 0; index < sections.length; index++)
            FadeSlideIn(
              delay: Duration(milliseconds: 90 + 70 * index),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SoftCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sections[index].heading,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sections[index].body,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (onlineUrl != null)
            FadeSlideIn(
              delay: Duration(milliseconds: 90 + 70 * sections.length),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: OutlinedButton.icon(
                  onPressed: () => _openOnline(context),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('View online privacy policy'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class InfoSection {
  const InfoSection({required this.heading, required this.body});

  final String heading;
  final String body;
}
