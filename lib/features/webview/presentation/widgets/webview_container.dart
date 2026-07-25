import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewContainer extends StatelessWidget {
  final WebViewController controller;

  const WebViewContainer({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: controller);
  }
}
