import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../ui/app_theme.dart';
import '../ui/motion.dart';
import 'rate_us_dialog.dart';

enum DrawerAction { calculators, energySaving, about, disclaimer, privacy }

class AppDrawer extends StatelessWidget {
  const AppDrawer({required this.onAction, super.key});

  final ValueChanged<DrawerAction> onAction;

  // Same order as the original app's drawer menu, with the internally
  // handled Share / Rate Us / More Apps entries interleaved in `build`.
  static const _drawerItems = <(IconData, String, DrawerAction)>[
    (Icons.gavel_rounded, 'Disclaimer', DrawerAction.disclaimer),
    (
      Icons.calculate_outlined,
      'Electricity Calculator',
      DrawerAction.calculators,
    ),
    (
      Icons.energy_savings_leaf_outlined,
      'Energy Saving Tips',
      DrawerAction.energySaving,
    ),
  ];

  static const _aboutItem = (
    Icons.info_outline_rounded,
    'About Us',
    DrawerAction.about,
  );
  static const _privacyItem = (
    Icons.privacy_tip_outlined,
    'Privacy Policy',
    DrawerAction.privacy,
  );

  Future<void> _share(ScaffoldMessengerState messenger) async {
    try {
      // Same subject/body as the original app's share intent, with this
      // app's own Play Store id substituted in the link.
      await SharePlus.instance.share(
        ShareParams(
          subject:
              'Check Your Electricity Bill and Calculate Your Electricity Bill',
          text:
              '\nI just found this beautiful App Electricity Bill Viewer on '
              'PlayStore: Download Free Now\n'
              'https://play.google.com/store/apps/details?id=${AppInfo.playStoreAppId}\n',
        ),
      );
    } on Object {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the share sheet.')),
        );
      }
    }
  }

  Future<void> _moreApps(ScaffoldMessengerState messenger) async {
    // Original "More Apps" drawer item: the developer's Play Store page.
    var launched = false;
    try {
      launched = await launchUrl(
        Uri.parse(
          'https://play.google.com/store/apps/developer?id=Finance+Club',
        ),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      launched = false;
    }
    if (!launched && messenger.mounted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open the Play Store. Please try again later.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    void navigate(DrawerAction action) {
      Navigator.of(context).pop();
      onAction(action);
    }

    return Drawer(
      backgroundColor: AppColors.pale,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryLight],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset('assets/images/brand_mark.png'),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Electricity Bill Pakistan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'V: ${AppInfo.version}',
                    style: TextStyle(
                      // Ink passes AA on the header gradient; deepForest was
                      // only ~3.1-3.3:1 at this size.
                      color: AppColors.ink,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  for (var index = 0; index < _drawerItems.length; index++)
                    FadeSlideIn(
                      delay: Duration(milliseconds: 45 * index),
                      child: _DrawerItem(
                        icon: _drawerItems[index].$1,
                        label: _drawerItems[index].$2,
                        onTap: () => navigate(_drawerItems[index].$3),
                      ),
                    ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 135),
                    child: _DrawerItem(
                      icon: Icons.share_outlined,
                      label: 'Share App',
                      onTap: () {
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.of(context).pop();
                        _share(messenger);
                      },
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: _DrawerItem(
                      icon: Icons.star_outline_rounded,
                      label: 'Rate Us',
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        showRateUsDialog(navigator.context);
                      },
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 225),
                    child: _DrawerItem(
                      icon: _aboutItem.$1,
                      label: _aboutItem.$2,
                      onTap: () => navigate(_aboutItem.$3),
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 270),
                    child: _DrawerItem(
                      icon: Icons.apps_rounded,
                      label: 'More Apps',
                      onTap: () {
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.of(context).pop();
                        _moreApps(messenger);
                      },
                    ),
                  ),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 315),
                    child: _DrawerItem(
                      icon: _privacyItem.$1,
                      label: _privacyItem.$2,
                      onTap: () => navigate(_privacyItem.$3),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Text(
                'A convenient bill viewer and energy calculator. Bill data is supplied by the respective utility websites.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.985,
      child: ListTile(
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.forest, size: 20),
        ),
        title: Text(
          label,
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
