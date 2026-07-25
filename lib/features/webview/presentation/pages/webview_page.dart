import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:al_ezaby_webview_demo/core/core.dart';
import 'package:al_ezaby_webview_demo/features/webview/presentation/widgets/webview_container.dart';
import 'package:al_ezaby_webview_demo/features/webview/presentation/widgets/webview_navigation_bar.dart';
import 'package:al_ezaby_webview_demo/features/webview/services/webview_service.dart';

class WebViewPage extends StatefulWidget {
  const WebViewPage({super.key});

  @override
  State<WebViewPage> createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  final WebViewService _webViewService = WebViewService();
  final NetworkService _networkService = NetworkService();
  
  late final WebViewController _controller;
  StreamSubscription<bool>? _networkSubscription;

  bool _isLoading = true;
  int _loadingProgress = 0;
  bool _hasError = false;
  bool _isConnected = true;
  bool _canGoBack = false;
  bool _canGoForward = false;

  @override
  void initState() {
    super.initState();
    _initNetworkMonitoring();
    _initWebView();
  }

  @override
  void dispose() {
    _networkSubscription?.cancel();
    super.dispose();
  }

  void _initNetworkMonitoring() async {
    _isConnected = await _networkService.isConnected();
    if (mounted) {
      setState(() {});
    }

    _networkSubscription = _networkService.onConnectivityChanged.listen((isConnected) {
      if (mounted) {
        setState(() {
          _isConnected = isConnected;
        });

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        if (!isConnected) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.wifi_off_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text('انقطع الاتصال بالإنترنت'),
                ],
              ),
              backgroundColor: Colors.red,
              duration: Duration(days: 1),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.wifi_rounded, color: Colors.white),
                  SizedBox(width: 12),
                  Text('تم إعادة الاتصال بالإنترنت'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          _controller.reload();
        }
      }
    });
  }

  Future<void> _updateNavigationState() async {
    final canBack = await _controller.canGoBack();
    final canForward = await _controller.canGoForward();
    if (mounted) {
      setState(() {
        _canGoBack = canBack;
        _canGoForward = canForward;
      });
    }
  }

  void _initWebView() {
    _controller = _webViewService.createController(
      initialUrl: AppConstants.initialUrl,
      onProgress: (progress) {
        if (mounted) {
          setState(() {
            _loadingProgress = progress;
          });
        }
      },
      onPageStarted: (url) {
        if (mounted) {
          setState(() {
            _isLoading = true;
            _hasError = false;
          });
          _updateNavigationState();
        }
      },
      onPageFinished: (url) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          _updateNavigationState();
        }
      },
      onWebResourceError: (error) {
        if (mounted) {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
          _updateNavigationState();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (await _controller.canGoBack()) {
          await _controller.goBack();
          _updateNavigationState();
        } else {
          if (context.mounted) {
            Navigator.of(context).maybePop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppConstants.appName),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                _controller.reload();
                _updateNavigationState();
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            if (!_hasError && _isConnected) WebViewContainer(controller: _controller),
            if (!_isConnected)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 72, color: Colors.orangeAccent),
                    const SizedBox(height: 16),
                    const Text(
                      'لا يوجد اتصال بالإنترنت',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'يرجى التأكد من تشغيل الواي فاي أو بيانات الهاتف.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final isOnline = await _networkService.isConnected();
                        if (isOnline) {
                          _controller.reload();
                        }
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            if (_hasError && _isConnected)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 72, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    const Text(
                      'تعذر تحميل الصفحة',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'حدث خطأ أثناء الاتصال بالسيرفر.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => _controller.reload(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            if (_isLoading && !_hasError && _isConnected)
              Column(
                children: [
                  LinearProgressIndicator(
                    value: _loadingProgress / 100,
                    backgroundColor: Colors.transparent,
                  ),
                  const Expanded(child: CustomLoadingIndicator()),
                ],
              ),
          ],
        ),
        bottomNavigationBar: WebViewNavigationBar(
          controller: _controller,
          canGoBack: _canGoBack,
          canGoForward: _canGoForward,
          onNavigationAction: _updateNavigationState,
        ),
      ),
    );
  }
}
