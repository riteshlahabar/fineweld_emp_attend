import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../auth/controllers/auth_controller.dart';

class DashboardWebView extends StatefulWidget {
  final String url; // attendance / salary / dashboard

  const DashboardWebView({
    super.key,
    required this.url,
  });

  @override
  State<DashboardWebView> createState() => _DashboardWebViewState();
}

class _DashboardWebViewState extends State<DashboardWebView> {
  final AuthController _authController = AuthController();
  late final WebViewController _controller;

  bool _loading = true;
  String? _lastLoadedUrl; // prevents unwanted reloads

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
        ),
      );

    _loadTargetPage(); // 🔥 first load
  }

  @override
  void didUpdateWidget(covariant DashboardWebView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 🔥 IMPORTANT: reload ONLY if target page changes
    if (oldWidget.url != widget.url) {
      _loadTargetPage();
    }
  }

  Future<void> _loadTargetPage() async {
    setState(() => _loading = true);

    final token = await _authController.getToken();

    if (token == null || token.isEmpty) {
      debugPrint('DashboardWebView: token missing');
      return;
    }

    /// 🔥 THIS IS THE KEY
    /// login ONCE and redirect to attendance / salary / dashboard
    final fullUrl =
        'https://hrms.turnkeyinfotech.live/mobile-login'
        '?token=$token'
        '&redirect=${Uri.encodeComponent(widget.url)}';

    // prevent reloading same page again
    if (_lastLoadedUrl == fullUrl) return;

    _lastLoadedUrl = fullUrl;

    debugPrint('DashboardWebView loading => $fullUrl');

    await _controller.loadRequest(Uri.parse(fullUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_loading)
          const Center(
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }
}
