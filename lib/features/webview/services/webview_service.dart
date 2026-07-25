import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewService {
  WebViewController createController({
    required String initialUrl,
    required void Function(int progress) onProgress,
    required void Function(String url) onPageStarted,
    required void Function(String url) onPageFinished,
    required void Function(WebResourceError error) onWebResourceError,
  }) {
    final controller = WebViewController();

    // Mobile platform specific configurations
    if (!kIsWeb) {
      try {
        controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      } catch (_) {}
      try {
        controller.setBackgroundColor(const Color(0x00000000));
      } catch (_) {}
    }

    try {
      controller.setNavigationDelegate(
        NavigationDelegate(
          onProgress: onProgress,
          onPageStarted: onPageStarted,
          onPageFinished: onPageFinished,
          onHttpError: (HttpResponseError error) {},
          onWebResourceError: onWebResourceError,
          onNavigationRequest: (NavigationRequest request) async {
            final String url = request.url;
            final Uri uri = Uri.parse(url);

            // Check for external link schemes (tel, mailto, whatsapp, SMS, intents, external apps)
            if (_isExternalScheme(uri)) {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      );
    } catch (_) {}

    controller.loadRequest(Uri.parse(initialUrl));

    return controller;
  }

  bool _isExternalScheme(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();

    // Handle custom protocols
    if (scheme == 'tel' ||
        scheme == 'mailto' ||
        scheme == 'sms' ||
        scheme == 'whatsapp' ||
        scheme == 'intent' ||
        scheme == 'market') {
      return true;
    }

    // Handle WhatsApp web links
    if (host.contains('wa.me') || host.contains('whatsapp.com')) {
      return true;
    }

    return false;
  }
}
