import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/company.dart';
import '../ui/app_theme.dart';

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
            if (error.isForMainFrame ?? true) {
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
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(widget.uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.company.name} Bill'),
        bottom: _progress < 100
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
                Text(
                  'Reference: ${widget.referenceNumber}',
                  style: const TextStyle(
                    color: AppColors.deepForest,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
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
                          setState(() => _error = null);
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
    );
  }
}
