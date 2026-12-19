import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../data/app_constants.dart';
import '../l10n/app_strings.dart';

/// Opens official vbgramg.dord.gov.in pages directly in WebView.
/// No scraping, no automated form filling, no captcha bypassing.
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.title,
    required this.url,
    required this.strings,
  });

  final String title;
  final String url;
  final AppStrings strings;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  double _progress = 0;
  bool _isLoading = true;
  bool _hasError = false;
  bool _canGoBack = false;
  String _currentUrl = '';

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() {
              _progress = progress / 100.0;
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (url) {
            if (!mounted) return;
            setState(() {
              _currentUrl = url;
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (url) async {
            final canBack = await _controller.canGoBack();
            if (!mounted) return;
            setState(() {
              _currentUrl = url;
              _isLoading = false;
              _canGoBack = canBack;
            });
          },
          onWebResourceError: (error) {
            if (!mounted) return;
            if (error.isForMainFrame ?? true) {
              setState(() {
                _hasError = true;
                _isLoading = false;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<void> _handleBackNavigation() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _handleBackNavigation();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _handleBackNavigation,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              Text(
                _currentUrl.isEmpty ? PortalUrls.baseUrl : _currentUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: s.reload,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                _controller.reload();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              color: const Color(AppColors.softGreenBgValue),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 16,
                    color: Color(AppColors.primaryGreenValue),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.webViewOfficialNote,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(AppColors.darkGreenValue),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isLoading)
              LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                minHeight: 4,
                color: const Color(AppColors.accentOrangeValue),
                backgroundColor: const Color(AppColors.softOrangeBgValue),
              ),
            Expanded(
              child: _hasError
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 60,
                              color: Color(AppColors.accentOrangeValue),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              s.webViewErrorTitle,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.webViewErrorSub,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.icon(
                              onPressed: () {
                                setState(() {
                                  _hasError = false;
                                  _isLoading = true;
                                });
                                _controller.loadRequest(Uri.parse(widget.url));
                              },
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(s.retry),
                            ),
                          ],
                        ),
                      ),
                    )
                  : WebViewWidget(controller: _controller),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: _handleBackNavigation,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  label: Text(s.t('వెనుకకు', 'Back')),
                ),
                TextButton.icon(
                  onPressed: () => _controller.loadRequest(Uri.parse(widget.url)),
                  icon: const Icon(Icons.home_rounded, size: 20),
                  label: Text(s.t('పోర్టల్ హోమ్', 'Portal Home')),
                ),
                TextButton.icon(
                  onPressed: () async {
                    if (await _controller.canGoForward()) {
                      await _controller.goForward();
                    }
                  },
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                  label: Text(s.t('ముందుకు', 'Forward')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
