import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_info.dart';
import '../ui/app_theme.dart';

/// Opens the Play Store listing (market:// first, web fallback), exactly
/// like the original app's `Utils.rateUsx`. Returns whether something
/// was launched.
Future<bool> launchPlayStore() async {
  var launched = false;
  try {
    launched = await launchUrl(
      AppInfo.playStoreMarketUri,
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    launched = false;
  }
  if (!launched) {
    try {
      launched = await launchUrl(
        AppInfo.playStoreWebUri,
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      launched = false;
    }
  }
  return launched;
}

/// Shows the original app's rating dialog: five stars where rating more
/// than 3 stars opens the Play Store, 3 stars or fewer just thanks the
/// user, and "Not Now" dismisses.
///
/// With [exitAfter] (used from the back-press exit dialog) the app is
/// closed after an explicit Rate/Not-Now/<=3-star choice.
Future<void> showRateUsDialog(BuildContext context, {bool exitAfter = false}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _RateUsDialog(exitAfter: exitAfter),
  );
}

class _RateUsDialog extends StatefulWidget {
  const _RateUsDialog({required this.exitAfter});

  final bool exitAfter;

  @override
  State<_RateUsDialog> createState() => _RateUsDialogState();
}

class _RateUsDialogState extends State<_RateUsDialog> {
  int _rating = 0;

  Future<void> _finish() async {
    Navigator.of(context).pop();
    if (widget.exitAfter) {
      await SystemNavigator.pop();
    }
  }

  Future<void> _onStarTap(int stars) async {
    setState(() => _rating = stars);
    if (stars > 3) {
      final launched = await launchPlayStore();
      if (!mounted) {
        return;
      }
      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not open the Play Store. Please try again later.',
            ),
          ),
        );
        return;
      }
      await _finish();
    } else {
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Thank You for Rating Us')),
      );
      await _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'THANK YOU !',
              style: TextStyle(
                fontFamily: AppTheme.bodyFont,
                fontWeight: FontWeight.w800,
                fontSize: 15,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Image.asset('assets/images/brand_mark.png', width: 72, height: 72),
            const SizedBox(height: 10),
            const Text(
              'Would you like to Rate Us ?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star star${star == 1 ? '' : 's'}',
                    icon: Icon(
                      star <= _rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: const Color(0xFFF6B335),
                      size: 36,
                    ),
                    onPressed: () => _onStarTap(star),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: _finish, child: const Text('Not Now')),
          ],
        ),
      ),
    );
  }
}
