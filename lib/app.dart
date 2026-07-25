import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:al_ezaby_webview_demo/core/core.dart';
import 'package:al_ezaby_webview_demo/features/webview/presentation/pages/webview_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      home: const WebViewPage(),
    );
  }
}
