import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:al_ezaby_webview_demo/core/core.dart';

class WebViewNavigationBar extends StatelessWidget {
  final WebViewController controller;
  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback onNavigationAction;

  const WebViewNavigationBar({
    super.key,
    required this.controller,
    required this.canGoBack,
    required this.canGoForward,
    required this.onNavigationAction,
  });

  Future<void> _openExternalBrowser(BuildContext context) async {
    try {
      final currentUrl = await controller.currentUrl();
      final uri = Uri.parse(currentUrl ?? AppConstants.initialUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open external browser')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                tooltip: 'Back',
                onPressed: canGoBack
                    ? () async {
                        await controller.goBack();
                        onNavigationAction();
                      }
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded),
                tooltip: 'Forward',
                onPressed: canGoForward
                    ? () async {
                        await controller.goForward();
                        onNavigationAction();
                      }
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.home_rounded),
                tooltip: 'Home',
                onPressed: () {
                  controller.loadRequest(Uri.parse(AppConstants.initialUrl));
                  onNavigationAction();
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Reload',
                onPressed: () {
                  controller.reload();
                  onNavigationAction();
                },
              ),
              IconButton(
                icon: const Icon(Icons.open_in_browser_rounded),
                tooltip: 'Open in Browser',
                onPressed: () => _openExternalBrowser(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
