import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:flutter/material.dart';

class DashboardWebController extends GetxController {
  final AuthController _authController = AuthController();

  WebViewController? webViewController;
  final isLoading = true.obs;

  late final String targetUrl;

  @override
  void onInit() {
    super.onInit();
    targetUrl = Get.arguments as String;
    _initWebView();
  }

  Future<void> _initWebView() async {
    final token = await _authController.getToken();
    debugPrint('DashboardWeb token => $token');

    final url =
        'https://hrms.turnkeyinfotech.live/mobile-login'
        '?token=$token'
        '&redirect=${Uri.encodeComponent(targetUrl)}';

    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => isLoading.value = false,
        ),
      )
      ..loadRequest(Uri.parse(url));

    update();
  }
}
