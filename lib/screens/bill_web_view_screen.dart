import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/company.dart';
import '../ui/app_theme.dart';

/// Only HTTPS pages may load inside the web view. Plain-HTTP bill pages
/// (or redirects to them) are refused so reference numbers are never sent
/// over an unencrypted connection or shown with credentials/JS on a
/// network attacker-controlled page.
bool isSecureHttpsUrl(String url) =>
    Uri.tryParse(url)?.scheme.toLowerCase() == 'https';

///_HOSTS whose plain-HTTP bill pages the original app deliberately loads
/// (LESCO's BillNew.aspx and the net-metering site only exist over HTTP).
const _httpAllowedHosts = {'lesco.gov.pk', 'roshanpakistan.pk'};

/// Whether [url] may navigate inside the bill web view: any HTTPS page,
/// plus HTTP only for the known legacy bill hosts above.
bool isAllowedBillUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    return false;
  }
  final scheme = uri.scheme.toLowerCase();
  if (scheme == 'https') {
    return true;
  }
  if (scheme != 'http') {
    return false;
  }
  final host = uri.host.toLowerCase();
  return _httpAllowedHosts.contains(host) ||
      _httpAllowedHosts.any((allowed) => host.endsWith('.$allowed'));
}

/// URL schemes that must leave the in-app web view and open in the
/// corresponding external app (dialler, mail client, messaging app).
/// Utility bill pages commonly link to phone numbers and WhatsApp support
/// chats; navigating to those inside the web view just showed a blank page.
bool isExternalSchemeUrl(String url) {
  final scheme = Uri.tryParse(url)?.scheme.toLowerCase() ?? '';
  return scheme == 'tel' ||
      scheme == 'mailto' ||
      scheme == 'sms' ||
      scheme == 'whatsapp';
}

/// Element IDs the PITC bill search form uses; the original app fills the
/// reference into `#searchTextBox` and clicks `#btnSearch` (both were
/// remote-configurable there, these are its defaults).
const billSearchTextBoxId = 'searchTextBox';
const billSearchButtonId = 'btnSearch';
const billCaptchaInputId = 'captchaInput';
const billCaptchaImageId = 'captchaImage';

/// CSS class of the "Scan Charges QR" trigger button on PITC bill pages
/// (the original app could override it remotely; this is its default).
const billQrTriggerClass = 'qr-charges-trigger';

/// JavaScript ported from the original app's QR bridge: installs
/// `window.__billQrPopupState()` which reports whether the "Scan Charges
/// QR" popup is visible on the bill page and whether its QR image/canvas
/// has actually rendered yet.
String billQrPopupStateJs() => r'''
window.__billQrPopupState=function(){
  function visible(el){
    if(!el||!el.getClientRects().length)return false;
    var r=el.getBoundingClientRect();
    if(r.width<=0||r.height<=0||r.bottom<=0||r.top>=innerHeight||r.right<=0||r.left>=innerWidth)return false;
    for(var n=el;n&&n!==document.documentElement;n=n.parentElement){
      var s=getComputedStyle(n);
      if(s.display==='none'||s.visibility==='hidden'||parseFloat(s.opacity)<0.95)return false;
    }
    return true;
  }
  var marker=null,nodes=document.querySelectorAll('body *');
  for(var i=0;i<nodes.length;i++){
    var n=nodes[i];
    if(n.children.length===0&&n.textContent&&n.textContent.toLowerCase().indexOf('scan charges qr')!==-1&&visible(n)){marker=n;break;}
  }
  if(!marker)return {visible:false,ready:false};
  var ready=false;
  for(var root=marker.parentElement;root&&root!==document.body&&!ready;root=root.parentElement){
    var media=root.querySelectorAll('img,canvas,svg');
    for(var j=0;j<media.length;j++){
      var el=media[j],r=el.getBoundingClientRect();
      if(!visible(el)||r.width<80||r.height<80||Math.max(r.width/r.height,r.height/r.width)>1.35)continue;
      if(el.tagName==='IMG'){ready=el.complete&&el.naturalWidth>0&&el.naturalHeight>0;}
      else if(el.tagName==='CANVAS'){
        if(el.width>0&&el.height>0){
          try{
            var ctx=el.getContext('2d'),data=ctx.getImageData(0,0,el.width,el.height).data,dark=0,light=0;
            for(var y=0;y<8;y++)for(var x=0;x<8;x++){
              var p=(Math.floor((y+.5)*el.height/8)*el.width+Math.floor((x+.5)*el.width/8))*4;
              if(data[p+3]===0)continue;
              var lum=(data[p]+data[p+1]+data[p+2])/3;
              if(lum<80)dark++;if(lum>180)light++;
            }
            ready=dark>2&&light>2;
          }catch(e){ready=false;}
        }
      }else if(el.tagName==='SVG'){
        var paths=el.querySelectorAll('path,rect,polygon,use');
        ready=paths.length>4||(paths.length===1&&(paths[0].getAttribute('d')||'').length>100);
      }
      if(ready)break;
    }
  }
  return {visible:true,ready:ready};
};
''';

/// JS that opens the QR popup if needed and reports what happened:
/// `open` (already visible), `clicked` (trigger clicked) or `missing`.
String buildQrTriggerJs(String triggerClass) =>
    '${billQrPopupStateJs()}'
    '(function(){'
    "if(window.__billQrPopupState().visible)return 'open';"
    'var buttons=document.getElementsByClassName(${jsonEncode(triggerClass)});'
    "if(!buttons.length)return 'missing';"
    "buttons[0].click();return 'clicked';"
    '})()';

/// JS that copies the `#captchaImage` element to a canvas and returns it
/// as a PNG data URL, exactly like the original app's CAPTCHA capture.
const billCaptchaCaptureJs =
    "(function(){try{var img=document.getElementById('captchaImage');"
    "if(!img)return '';"
    "var canvas=document.createElement('canvas');"
    'canvas.width=img.naturalWidth||img.width;'
    'canvas.height=img.naturalHeight||img.height;'
    "var ctx=canvas.getContext('2d');ctx.drawImage(img,0,0);"
    "return canvas.toDataURL('image/png');}catch(e){return '';}})()";

/// Decodes a `data:image/png;base64,...` URL (as returned by
/// [billCaptchaCaptureJs]) to bytes, or null when it is not one.
Uint8List? decodeCaptchaDataUrl(String dataUrl) {
  final comma = dataUrl.indexOf(',');
  if (comma < 0 || !dataUrl.substring(0, comma).contains('base64')) {
    return null;
  }
  try {
    return base64Decode(dataUrl.substring(comma + 1));
  } on Object {
    return null;
  }
}

/// Normalises a `runJavaScriptReturningResult` value: Android returns
/// strings still wrapped in double quotes, other platforms decode them.
/// Strips one pair of surrounding quotes and unescapes.
String unwrapJsValue(Object? value) {
  if (value == null) {
    return '';
  }
  var text = value.toString();
  if (text.length >= 2 && text.startsWith('"') && text.endsWith('"')) {
    text = text.substring(1, text.length - 1);
  }
  return text.replaceAll(r'\"', '"').replaceAll(r'\\', r'\');
}

bool jsBoolResult(Object? value) =>
    value == true || unwrapJsValue(value) == 'true';

/// Crops [pngBytes] to a normalized (0..1) [selection] rect and
/// re-encodes it as PNG bytes. A full-image selection returns the
/// original bytes unchanged.
Future<Uint8List?> cropPngToSelection(
  Uint8List pngBytes,
  Rect selection,
) async {
  try {
    final codec = await ui.instantiateImageCodec(pngBytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final src = Rect.fromLTRB(
      (selection.left.clamp(0.0, 1.0) * image.width).roundToDouble(),
      (selection.top.clamp(0.0, 1.0) * image.height).roundToDouble(),
      (selection.right.clamp(0.0, 1.0) * image.width).roundToDouble(),
      (selection.bottom.clamp(0.0, 1.0) * image.height).roundToDouble(),
    );
    if (src.width < 1 || src.height < 1) {
      image.dispose();
      return pngBytes;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      image,
      src,
      Rect.fromLTWH(0, 0, src.width, src.height),
      Paint(),
    );
    final picture = recorder.endRecording();
    final croppedImage = await picture.toImage(
      src.width.round(),
      src.height.round(),
    );
    picture.dispose();
    image.dispose();
    final data = await croppedImage.toByteData(format: ui.ImageByteFormat.png);
    croppedImage.dispose();
    return data?.buffer.asUint8List();
  } on Object {
    return null;
  }
}

class BillWebViewScreen extends StatefulWidget {
  const BillWebViewScreen({
    required this.company,
    required this.uri,
    required this.referenceNumber,
    this.onPageLoadedSuccessfully,
    this.userAgent,
    this.appBarTitle,
    this.showQrButton = false,
    super.key,
  });

  final Company company;
  final Uri uri;
  final String referenceNumber;

  /// Invoked when a page finishes loading without a main-frame error, so
  /// the caller can remember the reference number only for lookups that
  /// actually produced a bill page.
  final VoidCallback? onPageLoadedSuccessfully;

  /// Browser user agent to present (K-Electric/net-metering pages in the
  /// original app identify as desktop Safari).
  final String? userAgent;

  /// Overrides the default `'$company Bill'` app-bar title.
  final String? appBarTitle;

  /// Shows the amber "Scan QR from bill" FAB (original app: only on the
  /// main PITC web-view activity, driven by a remote-config flag).
  final bool showQrButton;

  @override
  State<BillWebViewScreen> createState() => _BillWebViewScreenState();
}

class _BillWebViewScreenState extends State<BillWebViewScreen> {
  static const _channel = MethodChannel('electricity_bill/webview');

  late final WebViewController _controller;
  int _progress = 0;
  String? _error;
  bool _loaded = false;
  bool _waitingForCaptchaResult = false;
  bool _captchaDialogShowing = false;
  bool _billErrorShown = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _progress = progress);
            }
          },
          onWebResourceError: (error) {
            if ((error.isForMainFrame ?? true) && mounted) {
              setState(() {
                _error = error.description;
                _loaded = false;
              });
            }
          },
          onPageFinished: (_) {
            // onPageFinished also fires for error pages; only report a
            // success when no main-frame error has been recorded.
            if (_error == null) {
              widget.onPageLoadedSuccessfully?.call();
            }
            if (mounted) {
              setState(() => _loaded = true);
            }
            unawaited(_afterPageFinished());
          },
          onNavigationRequest: (request) {
            if (isAllowedBillUrl(request.url)) {
              return NavigationDecision.navigate;
            }
            if (isExternalSchemeUrl(request.url)) {
              final uri = Uri.tryParse(request.url);
              if (uri != null) {
                _launchExternal(uri);
              }
            }
            return NavigationDecision.prevent;
          },
        ),
      );
    if (widget.userAgent != null) {
      _controller.setUserAgent(widget.userAgent!);
    }
    _controller.loadRequest(widget.uri);
  }

  Future<void> _launchExternal(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } on Object {
      // A link the device cannot open is simply ignored, matching the
      // previous behaviour of preventing the navigation.
    }
  }

  // ---------------------------------------------------------------------------
  // Post-load checks ported from the original web-view activities: bill
  // not-found detection, then CAPTCHA handling for search-form pages.
  // ---------------------------------------------------------------------------

  Future<void> _afterPageFinished() async {
    await _checkForBillError();
    if (!mounted || widget.referenceNumber.isEmpty) {
      return;
    }
    if (_waitingForCaptchaResult) {
      _waitingForCaptchaResult = false;
      await _checkCaptchaResult();
    } else {
      await _checkForCaptchaPresence();
    }
  }

  Future<void> _checkForBillError() async {
    if (_billErrorShown || widget.referenceNumber.isEmpty) {
      return;
    }
    final Object? result;
    try {
      result = await _controller.runJavaScriptReturningResult(
        "document.documentElement.innerHTML.includes('does not belongs to')",
      );
    } on Object {
      return;
    }
    if (!mounted || !jsBoolResult(result)) {
      return;
    }
    _billErrorShown = true;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Bill not found. Please check your reference number and try again.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _checkForCaptchaPresence() async {
    final Object? result;
    try {
      result = await _controller.runJavaScriptReturningResult(
        "(function(){var img=document.getElementById('$billCaptchaImageId');"
        "return img?'FOUND':'NONE';})()",
      );
    } on Object {
      return;
    }
    if (!mounted) {
      return;
    }
    if (unwrapJsValue(result).contains('FOUND')) {
      await _captureCaptchaImage(null);
    }
  }

  Future<void> _checkCaptchaResult() async {
    final Object? result;
    try {
      result = await _controller.runJavaScriptReturningResult(
        "(function(){var err=document.getElementById('ua');"
        'return err?err.innerText:\'\';})()',
      );
    } on Object {
      return;
    }
    if (!mounted) {
      return;
    }
    final errorText = unwrapJsValue(result).trim();
    if (errorText.isNotEmpty) {
      await _captureCaptchaImage(errorText);
    }
  }

  Future<void> _captureCaptchaImage(String? errorText) async {
    if (_captchaDialogShowing || !mounted) {
      return;
    }
    final Object? result;
    try {
      result = await _controller.runJavaScriptReturningResult(
        billCaptchaCaptureJs,
      );
    } on Object {
      return;
    }
    if (!mounted) {
      return;
    }
    final imageBytes = decodeCaptchaDataUrl(unwrapJsValue(result));
    _captchaDialogShowing = true;
    try {
      final code = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            _CaptchaDialog(imageBytes: imageBytes, errorText: errorText),
      );
      if (code != null) {
        await _submitCaptcha(code);
      }
    } finally {
      _captchaDialogShowing = false;
    }
  }

  Future<void> _submitCaptcha(String code) async {
    _waitingForCaptchaResult = true;
    try {
      await _controller.runJavaScript(
        "document.getElementById('$billSearchTextBoxId').value="
        '${jsonEncode(widget.referenceNumber)};',
      );
      await _controller.runJavaScript(
        "document.getElementById('$billCaptchaInputId').value="
        '${jsonEncode(code)};',
      );
      await _controller.runJavaScript(
        "document.getElementById('$billSearchButtonId').click();",
      );
    } on Object {
      _waitingForCaptchaResult = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Print / share-screenshot / QR-scan actions (original top-bar buttons).
  // ---------------------------------------------------------------------------

  Future<void> _printBillPage() async {
    final messenger = ScaffoldMessenger.of(context);
    bool printed = false;
    try {
      printed = await _channel.invokeMethod<bool>('printCurrentPage') ?? false;
    } on Object {
      printed = false;
    }
    if (!printed) {
      try {
        await _controller.runJavaScript('window.print();');
        printed = true;
      } on Object {
        printed = false;
      }
    }
    if (!printed && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not print the bill page.')),
      );
    }
  }

  Future<Uint8List?> _captureWebViewPng() async {
    try {
      return await _channel.invokeMethod<Uint8List>('captureWebViewPng');
    } on Object {
      return null;
    }
  }

  Future<void> _shareBillScreenshot() async {
    final messenger = ScaffoldMessenger.of(context);
    final bytes = await _captureWebViewPng();
    if (bytes == null || bytes.isEmpty) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to capture bill page.')),
        );
      }
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          title: 'Share Image',
          files: [
            XFile.fromData(bytes, name: 'bill.png', mimeType: 'image/png'),
          ],
        ),
      );
    } on Object {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not share the bill image.')),
        );
      }
    }
  }

  Future<void> _onQrFabTap() async {
    final messenger = ScaffoldMessenger.of(context);
    final Object? triggerResult;
    try {
      triggerResult = await _controller.runJavaScriptReturningResult(
        buildQrTriggerJs(billQrTriggerClass),
      );
    } on Object {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open QR code.')),
        );
      }
      return;
    }
    final trigger = unwrapJsValue(triggerResult);
    if (!mounted) {
      return;
    }
    if (trigger == 'missing') {
      messenger.showSnackBar(
        const SnackBar(content: Text('QR button was not found')),
      );
      return;
    }
    if (trigger != 'clicked' && trigger != 'open') {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open QR code')),
      );
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Opening QR code...')));

    // Poll every 120ms for up to 8s, like the original, until the QR
    // image/canvas has actually rendered.
    final deadline = DateTime.now().add(const Duration(seconds: 8));
    var ready = false;
    while (mounted && DateTime.now().isBefore(deadline)) {
      try {
        final poll = await _controller.runJavaScriptReturningResult(
          'window.__billQrPopupState().ready',
        );
        if (jsBoolResult(poll)) {
          ready = true;
          break;
        }
      } on Object {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 120));
    }
    if (!mounted) {
      return;
    }
    if (!ready) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('QR code did not load. Please try again.'),
        ),
      );
      return;
    }

    final bytes = await _captureWebViewPng();
    if (!mounted) {
      return;
    }
    if (bytes == null || bytes.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to capture bill')),
      );
      return;
    }

    final selection = await _showRegionSelector(bytes);
    if (selection == null || !mounted) {
      return;
    }
    final cropped = await _cropPngBytes(bytes, selection);
    if (cropped == null || !mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Failed to capture bill')),
      );
      return;
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Preparing QR scan...')),
    );
    try {
      await _channel.invokeMethod<bool>('sendImageToQrScanner', {
        'png': cropped,
      });
    } on Object {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to send screenshot')),
        );
      }
    }
  }

  Future<Rect?> _showRegionSelector(Uint8List pngBytes) {
    return showDialog<Rect>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RegionSelectorDialog(pngBytes: pngBytes),
    );
  }

  Future<Uint8List?> _cropPngBytes(Uint8List pngBytes, Rect selection) {
    return cropPngToSelection(pngBytes, selection);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Intercept back presses so they walk back through the bill page's
      // history before the screen is popped.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        var canGoBack = false;
        try {
          canGoBack = await _controller.canGoBack();
        } on Object {
          canGoBack = false;
        }
        if (!mounted) {
          return;
        }
        if (canGoBack) {
          try {
            await _controller.goBack();
            return;
          } on Object {
            // If the page cannot navigate, fall through and close the screen.
          }
        }
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(
            widget.appBarTitle ?? '${widget.company.name} Bill',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (_loaded && _error == null) ...[
              IconButton(
                tooltip: 'Print or save as PDF',
                icon: const Icon(Icons.print_outlined),
                onPressed: () => unawaited(_printBillPage()),
              ),
              if (!kIsWeb)
                IconButton(
                  tooltip: 'Share bill image',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => unawaited(_shareBillScreenshot()),
                ),
            ],
          ],
          bottom: _error == null && _progress < 100
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    backgroundColor: AppColors.mint,
                    color: AppColors.ink,
                  ),
                )
              : null,
        ),
        floatingActionButton:
            widget.showQrButton && !kIsWeb && _loaded && _error == null
            ? FloatingActionButton(
                tooltip: 'Scan QR from bill',
                backgroundColor: const Color(0xFFF6B335),
                onPressed: () => unawaited(_onQrFabTap()),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppColors.ink,
                ),
              )
            : null,
        body: Column(
          children: [
            if (widget.referenceNumber.isNotEmpty)
              Container(
                width: double.infinity,
                color: AppColors.pale,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      size: 16,
                      color: AppColors.deepForest,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Reference: ${widget.referenceNumber}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.deepForest,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_error != null)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            color: AppColors.pale,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.cloud_off_outlined,
                            size: 42,
                            color: AppColors.deepForest,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'The bill page could not be loaded. Check your internet connection and try again.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _error = null;
                              _progress = 0;
                              _loaded = false;
                            });
                            _controller.loadRequest(widget.uri);
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(child: WebViewWidget(controller: _controller)),
          ],
        ),
      ),
    );
  }
}

/// CAPTCHA dialog matching the original app's `dialog_captcha` layout:
/// the site's CAPTCHA image (200x60), an optional error line, a code
/// field capped at 6 characters and a Search button.
class _CaptchaDialog extends StatefulWidget {
  const _CaptchaDialog({required this.imageBytes, required this.errorText});

  final Uint8List? imageBytes;
  final String? errorText;

  @override
  State<_CaptchaDialog> createState() => _CaptchaDialogState();
}

class _CaptchaDialogState extends State<_CaptchaDialog> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter CAPTCHA'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.imageBytes != null)
              Image.memory(
                widget.imageBytes!,
                width: 200,
                height: 60,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.image_not_supported_outlined, size: 40),
              )
            else
              const Icon(Icons.image_not_supported_outlined, size: 40),
            if (widget.errorText != null &&
                widget.errorText!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.errorText!.trim(),
                style: const TextStyle(color: AppColors.danger, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              maxLength: 6,
              keyboardType: TextInputType.visiblePassword,
              decoration: const InputDecoration(
                labelText: 'CAPTCHA code',
                hintText: 'Enter CAPTCHA code',
                counterText: '',
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (_) =>
                  Navigator.of(context).pop(_codeController.text.trim()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.of(context).pop(_codeController.text.trim()),
          child: const Text('Search'),
        ),
      ],
    );
  }
}

/// Full-screen region selector over a bill-page screenshot, mirroring
/// the original app's crop step before the QR image is sent to the
/// scanner app. Returns the selection as a normalized (0..1) rect;
/// no selection means the whole image.
class _RegionSelectorDialog extends StatefulWidget {
  const _RegionSelectorDialog({required this.pngBytes});

  final Uint8List pngBytes;

  @override
  State<_RegionSelectorDialog> createState() => _RegionSelectorDialogState();
}

class _RegionSelectorDialogState extends State<_RegionSelectorDialog> {
  Offset? _start;
  Offset? _end;
  Offset _imageOrigin = Offset.zero;
  Size _imageDisplaySize = Size.zero;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Text(
              'Select the QR region on the bill',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Drag a box around the QR code, or use the whole bill image.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: FutureBuilder<ui.Image>(
              future: _decode(widget.pngBytes),
              builder: (context, snapshot) {
                final image = snapshot.data;
                if (image == null) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  );
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final scale = (constraints.maxWidth / image.width).clamp(
                      0.0,
                      constraints.maxHeight / image.height,
                    );
                    final displayWidth = image.width * scale;
                    final displayHeight = image.height * scale;
                    final origin = Offset(
                      (constraints.maxWidth - displayWidth) / 2,
                      (constraints.maxHeight - displayHeight) / 2,
                    );
                    // Remembered for the normalized mapping on confirm.
                    _imageOrigin = origin;
                    _imageDisplaySize = Size(displayWidth, displayHeight);
                    return GestureDetector(
                      onPanStart: (details) {
                        setState(() {
                          _start = details.localPosition;
                          _end = details.localPosition;
                        });
                      },
                      onPanUpdate: (details) {
                        setState(() => _end = details.localPosition);
                      },
                      onPanEnd: (_) {},
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.memory(
                            widget.pngBytes,
                            width: displayWidth,
                            height: displayHeight,
                            fit: BoxFit.contain,
                          ),
                          if (_start != null && _end != null)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _SelectionPainter(
                                  _rectFromPoints(_start!, _end!),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(
                  _normalizedSelection() ?? const Rect.fromLTRB(0, 0, 1, 1),
                ),
                child: const Text('Send QR image'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  Rect _rectFromPoints(Offset a, Offset b) {
    return Rect.fromPoints(a, b);
  }

  /// Maps the dragged box to a normalized (0..1) rect over the image,
  /// using the centered BoxFit.contain display rect captured during
  /// layout. A missing/tiny selection sends the whole image instead.
  Rect? _normalizedSelection() {
    final start = _start;
    final end = _end;
    if (start == null || end == null) {
      return null;
    }
    final rect = Rect.fromPoints(start, end);
    if (rect.width < 8 || rect.height < 8) {
      return null;
    }
    if (_imageDisplaySize.width <= 0 || _imageDisplaySize.height <= 0) {
      return null;
    }
    double normX(double x) =>
        ((x - _imageOrigin.dx) / _imageDisplaySize.width).clamp(0.0, 1.0);
    double normY(double y) =>
        ((y - _imageOrigin.dy) / _imageDisplaySize.height).clamp(0.0, 1.0);
    final normalized = Rect.fromLTRB(
      normX(rect.left),
      normY(rect.top),
      normX(rect.right),
      normY(rect.bottom),
    );
    if (normalized.width < 0.01 || normalized.height < 0.01) {
      return null;
    }
    return normalized;
  }
}

class _SelectionPainter extends CustomPainter {
  const _SelectionPainter(this.rect);

  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0x33F6B335);
    final border = Paint()
      ..color = const Color(0xFFF6B335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, border);
  }

  @override
  bool shouldRepaint(_SelectionPainter oldDelegate) => oldDelegate.rect != rect;
}
