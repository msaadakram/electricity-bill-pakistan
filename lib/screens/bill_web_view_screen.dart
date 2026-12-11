import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/company.dart';
import '../ui/app_theme.dart';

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

class BillWebViewScreen extends StatefulWidget {
  const BillWebViewScreen({
    required this.company,
    required this.uri,
    required this.referenceNumber,
    super.key,
  });

  final Company company;
  final Uri uri;
  final String referenceNumber;

  @override
  State<BillWebViewScreen> createState() => _BillWebViewScreenState();
}

class _BillWebViewScreenState extends State<BillWebViewScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  String? _error;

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
              });
            }
          },
          onNavigationRequest: (request) {
            if (request.url.startsWith('http://') ||
                request.url.startsWith('https://')) {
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
      )
      ..loadRequest(widget.uri);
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
            '${widget.company.name} Bill',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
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
        body: Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.pale,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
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
