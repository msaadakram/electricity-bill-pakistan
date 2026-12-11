import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/screens/battery_life_screen.dart';
import 'package:billchecker/screens/bill_web_view_screen.dart';
import 'package:billchecker/screens/reference_screen.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/design.dart';
import 'package:billchecker/ui/launch_reveal.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:billchecker/widgets/home_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _linear(double channel) {
  final s = channel <= 0.03928 ? channel / 12.92 : (channel + 0.055) / 1.055;
  return channel <= 0.03928 ? s : math.pow(s, 2.4).toDouble();
}

double _luminance(Color color) =>
    0.2126 * _linear(color.r) +
    0.7152 * _linear(color.g) +
    0.0722 * _linear(color.b);

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

/// Approximates painting [foreground] at [alpha] over an opaque [background].
Color _tint(Color foreground, double alpha, Color background) {
  double mix(double f, double b) => f * alpha + b * (1 - alpha);
  return Color.fromARGB(
    255,
    (mix(foreground.r, background.r) * 255).round(),
    (mix(foreground.g, background.g) * 255).round(),
    (mix(foreground.b, background.b) * 255).round(),
  );
}

void main() {
  group('color contrast (WCAG AA)', () {
    test('muted text passes AA on every light surface it is used on', () {
      for (final surface in [
        AppColors.pale,
        AppColors.surface,
        AppColors.background,
        AppColors.paleAlt,
      ]) {
        expect(
          _contrast(AppColors.muted, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'muted on $surface',
        );
      }
    });

    test('primaryText passes AA for accent display text on light', () {
      for (final surface in [
        AppColors.background,
        AppColors.surface,
        AppColors.paleAlt,
      ]) {
        expect(
          _contrast(AppColors.primaryText, surface),
          greaterThanOrEqualTo(4.5),
          reason: 'primaryText on $surface',
        );
      }
    });

    test('warning passes AA on white and on its status chip tint', () {
      expect(
        _contrast(AppColors.warning, Colors.white),
        greaterThanOrEqualTo(4.5),
      );
      final chip = _tint(AppColors.warning, 0.14, Colors.white);
      expect(_contrast(AppColors.warning, chip), greaterThanOrEqualTo(4.5));
    });

    test('danger passes AA on white, pale and its status chip tint', () {
      expect(
        _contrast(AppColors.danger, Colors.white),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.danger, AppColors.pale),
        greaterThanOrEqualTo(4.5),
      );
      final chip = _tint(AppColors.danger, 0.14, Colors.white);
      expect(_contrast(AppColors.danger, chip), greaterThanOrEqualTo(4.5));
    });

    test('ink and forest pass AA on the primary gradient and accents', () {
      for (final stop in [
        AppColors.primary,
        AppColors.primaryLight,
        AppColors.softGreen,
      ]) {
        expect(
          _contrast(AppColors.ink, stop),
          greaterThanOrEqualTo(4.5),
          reason: 'ink on $stop',
        );
        expect(
          _contrast(AppColors.forest, stop),
          greaterThanOrEqualTo(4.5),
          reason: 'forest on $stop',
        );
      }
      expect(
        _contrast(AppColors.deepForest, AppColors.mint),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.ink, AppColors.mint),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('white and mint pass AAA/AA on the dark surfaces', () {
      expect(_contrast(Colors.white, AppColors.ink), greaterThanOrEqualTo(7));
      expect(
        _contrast(Colors.white, AppColors.forest),
        greaterThanOrEqualTo(7),
      );
      expect(
        _contrast(AppColors.mint, AppColors.forest),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, String>{});
    AppMotion.ambientOverride = false;
    AppMotion.launchOverride = false;
  });
  tearDown(() {
    AppMotion.ambientOverride = null;
    AppMotion.launchOverride = null;
  });

  Widget wrapReduced(Widget child, {required bool reduced}) {
    return MaterialApp(
      theme: AppTheme.light,
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: widget!,
      ),
      home: Scaffold(body: child),
    );
  }

  testWidgets('ticker strip is static when animations are disabled', (
    tester,
  ) async {
    AppMotion.ambientOverride = true;
    await tester.pumpWidget(
      wrapReduced(const TickerStrip(items: ['One', 'Two']), reduced: true),
    );
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ticker strip uses the marquee when animations are allowed', (
    tester,
  ) async {
    AppMotion.ambientOverride = true;
    await tester.pumpWidget(
      wrapReduced(const TickerStrip(items: ['One', 'Two']), reduced: false),
    );
    await tester.pump();
    expect(find.byType(SingleChildScrollView), findsNothing);
    // Dispose the repeating ticker before the test ends.
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('fade-in renders immediately when animations are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapReduced(const FadeSlideIn(child: Text('ready')), reduced: true),
    );
    await tester.pump();
    expect(find.text('ready'), findsOneWidget);
    // Scoped to the subtree: the framework's own route transitions also use
    // FadeTransition widgets elsewhere in the tree.
    expect(
      find.descendant(
        of: find.byType(FadeSlideIn),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('launch reveal is skipped when animations are disabled', (
    tester,
  ) async {
    AppMotion.launchOverride = true;
    await tester.pumpWidget(
      wrapReduced(const LaunchReveal(child: Text('home')), reduced: true),
    );
    await tester.pump();
    expect(find.text('home'), findsOneWidget);
    expect(find.textContaining('ELECTRICITY BILL'), findsNothing);
  });

  testWidgets('category pill meets the 48dp minimum touch target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ReferenceScreen(company: pakistanCompanies.first),
      ),
    );
    await tester.pump();
    final pill = find.ancestor(
      of: find.text('Domestic'),
      matching: find.byType(Material),
    );
    expect(tester.getSize(pill.first).height, greaterThanOrEqualTo(48));
  });

  testWidgets('footer links meet the 48dp minimum touch target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: HomeFooter(
            onAbout: () {},
            onDisclaimer: () {},
            onPrivacy: () {},
          ),
        ),
      ),
    );
    await tester.pump();
    final link = find.ancestor(
      of: find.text('Privacy policy'),
      matching: find.byType(Material),
    );
    expect(tester.getSize(link.first).height, greaterThanOrEqualTo(48));
  });

  testWidgets('dropdown menu opens without overflow at 320dp/200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: const BatteryLifeScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    // BatteryLifeScreen has two dropdowns (connection + battery type), so
    // scrollUntilVisible on the type finder is ambiguous and `.first`
    // throws while the field is still off-screen/unbuilt. Drag the list
    // until the connection dropdown is built, then tap it.
    final dropdowns = find.byType(DropdownButtonFormField<String>);
    for (var drags = 0; drags < 10; drags++) {
      if (dropdowns.evaluate().isNotEmpty) {
        // Keep scrolling until the field is clear of the bottom action bar.
        final center = tester.getCenter(dropdowns.first);
        if (center.dy > 100 && center.dy < 480) {
          break;
        }
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(dropdowns, findsWidgets);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Parallel Batteries'), findsOneWidget);
  });

  testWidgets('history sheet lists ten saved references at 320dp/200%', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'bill_reference_history_${pakistanCompanies.first.historyKey}':
          jsonEncode([for (var i = 0; i < 10; i++) '1234567890${10 + i}']),
    });
    tester.view.physicalSize = const Size(960, 1680);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: ReferenceScreen(company: pakistanCompanies.first),
      ),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Saved reference numbers'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Saved reference numbers'), findsOneWidget);

    // Tap the sheet's ListTile (the same digits also exist in the reference
    // field behind the sheet, which a plain text finder would match first).
    await tester.tap(
      find.ancestor(
        of: find.text('123456789010'),
        matching: find.byType(ListTile),
      ),
    );
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(find.byType(TextField).first);
    expect(field.controller?.text, '123456789010');
  });

  test('only app-external schemes are handed out of the web view', () {
    expect(isExternalSchemeUrl('tel:+924212345678'), isTrue);
    expect(isExternalSchemeUrl('mailto:support@example.com'), isTrue);
    expect(isExternalSchemeUrl('sms:+924212345678'), isTrue);
    expect(isExternalSchemeUrl('whatsapp://send?phone=123'), isTrue);
    expect(isExternalSchemeUrl('https://example.com/bill'), isFalse);
    expect(isExternalSchemeUrl('http://example.com/bill'), isFalse);
    expect(
      isExternalSchemeUrl('intent://scan#Intent;scheme=zxing;end'),
      isFalse,
    );
    expect(isExternalSchemeUrl(''), isFalse);
    expect(isExternalSchemeUrl('not a uri'), isFalse);
  });

  test('only HTTPS pages may load inside the bill web view', () {
    expect(
      isSecureHttpsUrl('https://bill.pitc.com.pk/iescobill/general'),
      isTrue,
    );
    expect(isSecureHttpsUrl('HTTPS://example.com/bill'), isTrue);
    expect(isSecureHttpsUrl('http://example.com/bill'), isFalse);
    expect(isSecureHttpsUrl('tel:+924212345678'), isFalse);
    expect(isSecureHttpsUrl(''), isFalse);
    expect(isSecureHttpsUrl('not a uri'), isFalse);
  });

  test('legacy HTTP bill hosts are allowed, other HTTP hosts are not', () {
    // The original app loads LESCO's BillNew.aspx and the net-metering
    // site over plain HTTP; everything else stays HTTPS-only.
    expect(
      isAllowedBillUrl('http://www.lesco.gov.pk:36269/BillNew.aspx'),
      isTrue,
    );
    expect(isAllowedBillUrl('http://roshanpakistan.pk/net_metering/'), isTrue);
    expect(
      isAllowedBillUrl('https://bill.pitc.com.pk/iescobill/general'),
      isTrue,
    );
    expect(isAllowedBillUrl('http://example.com/bill'), isFalse);
    expect(isAllowedBillUrl('http://lesco.gov.pk.evil.example/bill'), isFalse);
    expect(isAllowedBillUrl('tel:+924212345678'), isFalse);
    expect(isAllowedBillUrl(''), isFalse);
  });

  test('QR trigger JS and CAPTCHA helpers match the original web flow', () {
    final triggerJs = buildQrTriggerJs(billQrTriggerClass);
    expect(triggerJs, contains('__billQrPopupState'));
    expect(triggerJs, contains(billQrTriggerClass));
    expect(triggerJs, contains('scan charges qr'));
    expect(billCaptchaCaptureJs, contains(billCaptchaImageId));
    expect(billCaptchaCaptureJs, contains('toDataURL'));

    // Base64 of the 8-byte PNG signature.
    final png = decodeCaptchaDataUrl('data:image/png;base64,iVBORw0KGgo=');
    expect(png, isNotNull);
    expect(png!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(decodeCaptchaDataUrl('not-a-data-url'), isNull);
    expect(decodeCaptchaDataUrl('data:image/png;base64,###'), isNull);

    expect(unwrapJsValue('"FOUND"'), 'FOUND');
    expect(unwrapJsValue('FOUND'), 'FOUND');
    expect(unwrapJsValue(null), '');
    expect(jsBoolResult(true), isTrue);
    expect(jsBoolResult('true'), isTrue);
    expect(jsBoolResult(false), isFalse);
  });

  test('cropPngToSelection crops and re-encodes PNG bytes', () async {
    // Build a tiny 4x2 PNG in-memory.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 4, 2),
      Paint()..color = const Color(0xFF116335),
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(4, 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = data!.buffer.asUint8List();

    final cropped = await cropPngToSelection(
      pngBytes,
      const Rect.fromLTRB(0, 0, 0.5, 1),
    );
    expect(cropped, isNotNull);
    final codec = await ui.instantiateImageCodec(cropped!);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 2);
    expect(frame.image.height, 2);
  });
}
