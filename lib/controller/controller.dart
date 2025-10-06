// lib/controllers/auth_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AuthController extends GetxController {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final RxBool isLoading = true.obs;
  final RxString token = ''.obs;

  final String callbackScheme = 'tippleauth'; // must match Android/iOS & Bubble
  late final WebViewController webViewController;

  void initWebViewController({required String initialUrl}) {
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final url = request.url;
            if (_shouldInterceptOAuth(url)) {
              _startExternalOAuth(url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (_) => isLoading.value = true,
          onPageFinished: (_) => isLoading.value = false,
          onWebResourceError: (err) => debugPrint('Web error: $err'),
        ),
      )
      ..loadRequest(Uri.parse(initialUrl));
  }

  bool _shouldInterceptOAuth(String url) {
    final u = url.toLowerCase();
    // tweak these checks to match how Bubble generates the provider URLs
    return u.contains('accounts.google.com') ||
           u.contains('appleid.apple.com') ||
           u.contains('/oauth') ||
           u.contains('/authorize') ||
           u.contains('accounts.google');
  }

  Future<void> _startExternalOAuth(String authUrl) async {
    try {
      final result = await FlutterWebAuth2.authenticate(
        url: authUrl,
        callbackUrlScheme: callbackScheme,
      );

      // result examples:
      // tippleauth://auth#access_token=ABC...
      // tippleauth://auth?access_token=ABC...
      final uri = Uri.parse(result);

      String? accessToken;
      if (uri.fragment.isNotEmpty) {
        final frag = Uri.splitQueryString(uri.fragment);
        accessToken = frag['access_token'] ?? frag['token'];
      }
      accessToken ??= uri.queryParameters['access_token'] ?? uri.queryParameters['token'];

      if (accessToken == null) {
        Get.snackbar('Login', 'No access token returned');
        return;
      }

      await _storage.write(key: 'bubble_access_token', value: accessToken);
      token.value = accessToken;

final restoreUrl =
  'https://web.tippledrinks.com/mobile-auth?access_token=${Uri.encodeComponent(accessToken)}';

await webViewController.loadRequest(Uri.parse(restoreUrl));
    } catch (e) {
      Get.snackbar('OAuth failed', e.toString());
      debugPrint('OAuth error: $e');
    }
  }

  String _escapeForJs(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll("\n", r'\n');
}
