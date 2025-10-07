




// // import 'dart:convert';
// // import 'dart:math';
// // import 'package:crypto/crypto.dart';
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';
// // import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

// // class BubbleWrapperPage extends StatefulWidget {
// //   const BubbleWrapperPage({super.key});

// //   @override
// //   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// // }

// // class _BubbleWrapperPageState extends State<BubbleWrapperPage> {
// //   late final WebViewController _controller;

// //   // --- Base configuration ---
// //   static const bubbleBase = 'https://web.tippledrinks.com';
// //   static const deepLinkScheme = 'tipple'; // must match AndroidManifest
// //   static const deepLinkHost = 'survey_role'; // must match AndroidManifest

// //   // in-memory storage while OAuth is in progress:
// //   String? _pendingState;
// //   String? _pendingCodeVerifier;

// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onNavigationRequest: (NavigationRequest request) {
// //             final uri = Uri.tryParse(request.url);
// //             if (uri == null) return NavigationDecision.navigate;

// //             // Detect Google / Apple OAuth URLs and intercept
// //             if (_isOauthUrl(uri) || uri.scheme == 'intent') {
// //               _startOAuth(provider: _detectProvider(uri));
// //               return NavigationDecision.prevent;
// //             }

// //             return NavigationDecision.navigate;
// //           },
// //         ),
// //       )
// //       ..loadRequest(Uri.parse(bubbleBase));
// //   }

// //   bool _isOauthUrl(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     final path = uri.path.toLowerCase();
// //     final query = uri.query.toLowerCase();
// //     return host.contains('accounts.google.com') ||
// //         host.contains('appleid.apple.com') ||
// //         path.contains('oauth') ||
// //         query.contains('oauth') ||
// //         host.contains('oauth');
// //   }

// //   String _detectProvider(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     if (host.contains('accounts.google.com')) return 'google';
// //     if (host.contains('appleid.apple.com')) return 'apple';
// //     return 'oauth';
// //   }

// //   // ---------------- PKCE + State helpers ----------------
// //   String _randomBase64Url(int length) {
// //     final rnd = Random.secure();
// //     final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
// //     return base64UrlEncode(bytes).replaceAll('=', '');
// //   }

// //   String _generateState() => _randomBase64Url(16);
// //   String _createCodeVerifier() => _randomBase64Url(64);

// //   String _codeChallengeFromVerifier(String verifier) {
// //     final bytes = utf8.encode(verifier);
// //     final digest = sha256.convert(bytes);
// //     return base64UrlEncode(digest.bytes).replaceAll('=', '');
// //   }

// //   // ---------------- OAuth Starter ----------------
// //   Future<void> _startOAuth({required String provider}) async {
// //     try {
// //       final state = _generateState();
// //       final codeVerifier = _createCodeVerifier();
// //       final codeChallenge = _codeChallengeFromVerifier(codeVerifier);

// //       _pendingState = state;
// //       _pendingCodeVerifier = codeVerifier;

// //       // ✅ Redirect URI must point to your deep link
// //       final redirectUri = '$deepLinkScheme://$deepLinkHost';

// //       final startUrl = Uri.parse('$bubbleBase/login_screen').replace(queryParameters: {
// //         'provider': provider,
// //         'redirect_uri': redirectUri,
// //         'state': state,
// //         'code_challenge': codeChallenge,
// //         'code_challenge_method': 'S256',
// //       });

// //       debugPrint('[OAuth] Starting login for $provider');
// //       debugPrint('[OAuth] URL: $startUrl');

// //       // Launch system browser, wait for callback via deep link
// //       final result = await FlutterWebAuth2.authenticate(
// //         url: startUrl.toString(),
// //         callbackUrlScheme: deepLinkScheme,
// //       );

// //       debugPrint('[OAuth] Callback received: $result');

// //       final callbackUri = Uri.parse(result);

// //       // Optional: finalize URL if returned by provider
// //       final finalizeUrlParam = callbackUri.queryParameters['finalize_url'];
// //       if (finalizeUrlParam != null && finalizeUrlParam.isNotEmpty) {
// //         debugPrint('[OAuth] Finalizing session via Bubble finalize_url...');
// //         await _controller.loadRequest(Uri.parse(finalizeUrlParam));

// //         await Future.delayed(const Duration(seconds: 2));

// //         final homeUrl = Uri.parse('$bubbleBase/home_screen_bartender');
// //         debugPrint('[OAuth] Redirecting to home page: $homeUrl');
// //         await _controller.loadRequest(homeUrl);
// //         return;
// //       }

// //       // Verify returned state
// //       final returnedState = callbackUri.queryParameters['state'];
// //       if (returnedState == null || returnedState != _pendingState) {
// //         debugPrint('[OAuth] ⚠️ State mismatch. Aborting.');
// //         return;
// //       }

// //       // Process code and finalize session
// //       final code = callbackUri.queryParameters['code'];
// //       if (code != null && code.isNotEmpty) {
// //         final finalizeUrl = Uri.parse('$bubbleBase/oauth/callback').replace(queryParameters: {
// //           'code': code,
// //           'state': returnedState,
// //         });

// //         debugPrint('[OAuth] Finalizing via Bubble: $finalizeUrl');
// //         await _controller.loadRequest(finalizeUrl);

// //         await Future.delayed(const Duration(seconds: 2));

// //         // ✅ Redirect user to the bartender home page
// //         final homeUrl = Uri.parse('$bubbleBase/home_screen_bartender');
// //         debugPrint('[OAuth] Redirecting to: $homeUrl');
// //         await _controller.loadRequest(homeUrl);
// //         return;
// //       }

// //       // If no code returned, just reload
// //       debugPrint('[OAuth] No code or finalize_url found. Reloading WebView.');
// //       await _controller.reload();
// //     } catch (err, st) {
// //       debugPrint('[OAuth] Error: $err\n$st');
// //       try {
// //         await _controller.reload();
// //       } catch (_) {}
// //     } finally {
// //       _pendingState = null;
// //       _pendingCodeVerifier = null;
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(
// //         child: WebViewWidget(controller: _controller),
// //       ),
// //     );
// //   }
// // }



// // import 'package:flutter/cupertino.dart';
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';

// // class BubbleWebView extends StatefulWidget {
// //   const BubbleWebView({super.key});

// //   @override
// //   State<BubbleWebView> createState() => _BubbleWebViewState();
// // }

// // class _BubbleWebViewState extends State<BubbleWebView> {
// //   bool _isLoading = true;
// //   final _controller = WebViewController()
// //     ..setJavaScriptMode(JavaScriptMode.unrestricted);

// //   @override
// //   void initState() {
// //     super.initState();
// //     _controller
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onPageStarted: (_) => setState(() => _isLoading = true),
// //           onPageFinished: (_) => setState(() => _isLoading = false),
// //         ),
// //       )
// //       ..loadRequest(Uri.parse("https://web.tippledrinks.com/"));
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(
// //         child:
        
// //          Stack(
// //           children: [
// //             WebViewWidget(controller: _controller),
// //             if (_isLoading) const Center(child: CupertinoActivityIndicator()),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// // lib/pages/bubble_webview.dart
// // import 'package:flutter/material.dart';
// // import 'package:get/get.dart';
// // import 'package:tipple_drinks/controller/controller.dart';
// // import 'package:webview_flutter/webview_flutter.dart';

// // class BubbleWebViewPage extends StatelessWidget {
// //   final AuthController auth = Get.put(AuthController());

// //   BubbleWebViewPage({super.key}) {
// //     // Initialize the controller with your Bubble URL
// //     auth.initWebViewController(initialUrl: 'https://web.tippledrinks.com/');
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(
// //         child: Obx(() {
// //           return Stack(
// //             children: [
// //               WebViewWidget(controller: auth.webViewController),
// //               if (auth.isLoading.value) const Center(child: CircularProgressIndicator()),
// //             ],
// //           );
// //         }),
// //       ),
// //     );
// //   }
// // }
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';

// // class TippleDrinksWebView extends StatefulWidget {
// //   const TippleDrinksWebView({super.key});

// //   @override
// //   State<TippleDrinksWebView> createState() => _TippleDrinksWebViewState();
// // }

// // class _TippleDrinksWebViewState extends State<TippleDrinksWebView> {
// //   late final WebViewController _controller;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..loadRequest(Uri.parse('https://web.tippledrinks.com/'));
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text('Tipple Drinks')),
// //       body: WebViewWidget(controller: _controller),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
// // import 'package:fwfh_webview/fwfh_webview.dart';

// // class TippleDrinksWebView extends StatelessWidget {
// //   const TippleDrinksWebView({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(

// //       body: SingleChildScrollView(
// //         child: HtmlWidget(
// //           '''
// //           <iframe
// //             src="https://web.tippledrinks.com/authentication_screen"
// //             width="100%"
// //             height="1500"
// //             style="border:none;"
// //           ></iframe>
// //           ''',
// //           factoryBuilder: () => MyWidgetFactory(),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class MyWidgetFactory extends WidgetFactory with WebViewFactory {}

// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';

// // class TippleDrinksWebView extends StatefulWidget {
// //   const TippleDrinksWebView({super.key});

// //   @override
// //   State<TippleDrinksWebView> createState() => _TippleDrinksWebViewState();
// // }

// // class _TippleDrinksWebViewState extends State<TippleDrinksWebView> {
// //   late final WebViewController _controller;
// //   bool _isLoading = true;

// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onPageStarted: (_) => setState(() => _isLoading = true),
// //           onPageFinished: (_) => setState(() => _isLoading = false),
// //           onWebResourceError: (error) {
// //             debugPrint("WebView error: ${error.description}");
// //           },
// //           onNavigationRequest: (request) {
// //             // Allow all https requests
// //             if (request.url.startsWith('https://')) {
// //               return NavigationDecision.navigate;
// //             }
// //             return NavigationDecision.prevent;
// //           },
// //         ),
// //       )
// //       ..enableZoom(true)
// //       ..loadRequest(Uri.parse('https://web.tippledrinks.com/authentication_screen'));
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Stack(
// //         children: [
// //           WebViewWidget(controller: _controller),
// //           if (_isLoading)
// //             const Center(child: CircularProgressIndicator()),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';
// // import 'package:url_launcher/url_launcher.dart';

// // class BubbleWrapperPage extends StatefulWidget {
// //   const BubbleWrapperPage({super.key});

// //   @override
// //   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// // }

// // class _BubbleWrapperPageState extends State<BubbleWrapperPage> with WidgetsBindingObserver {
// //   late final WebViewController _controller;

// //   @override
// //   void initState() {
// //     super.initState();
// //     WidgetsBinding.instance.addObserver(this);

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onNavigationRequest: (request) async {
// //             final uri = Uri.parse(request.url);

// //             // Handle Android intent:// links (common in Google flows)
// //             if (uri.scheme == 'intent') {
// //               final fallback = _extractFallbackFromIntent(uri);
// //               if (fallback != null) {
// //                 await _openSystemBrowser(Uri.parse(fallback));
// //               }
// //               return NavigationDecision.prevent;
// //             }

// //             // Intercept Google/Apple OAuth flows and open in system browser context
// //             if (_isOauthUrl(uri)) {
// //               await _openSystemBrowser(uri);
// //               return NavigationDecision.prevent;
// //             }

// //             return NavigationDecision.navigate;
// //           },
// //         ),
// //       )
// //       ..loadRequest(Uri.parse('https://web.tippledrinks.com/')); // <-- change this
// //   }

// //   // When returning from external browser, reload WebView to pick up session
// //   @override
// //   void didChangeAppLifecycleState(AppLifecycleState state) {
// //     if (state == AppLifecycleState.resumed) {
// //       _controller.reload();
// //     }
// //   }

// //   bool _isOauthUrl(Uri uri) {
// //     final h = uri.host.toLowerCase();
// //     final path = uri.path.toLowerCase();
// //     final q = uri.query.toLowerCase();
// //     return h.contains('accounts.google.com') ||
// //         h.contains('appleid.apple.com') ||
// //         path.contains('oauth') ||
// //         q.contains('oauth');
// //   }

// //   String? _extractFallbackFromIntent(Uri intentUri) {
// //     // Example: intent://...#Intent;S.browser_fallback_url=https%3A%2F%2Faccounts.google.com%2F...;end
// //     final frag = intentUri.fragment; // after '#'
// //     if (frag.isEmpty) return null;
// //     for (final part in frag.split(';')) {
// //       if (part.startsWith('S.browser_fallback_url=')) {
// //         final encoded = part.substring('S.browser_fallback_url='.length);
// //         return Uri.decodeComponent(encoded);
// //       }
// //     }
// //     return null;
// //   }

// //   Future<void> _openSystemBrowser(Uri uri) async {
// //     // Use in-app browser view: Chrome Custom Tabs (Android) / SFSafariViewController (iOS)
// //     final launched = await launchUrl(
// //       uri,
// //       mode: LaunchMode.inAppBrowserView,
// //       webViewConfiguration: const WebViewConfiguration(), // OK on both platforms
// //     );

// //     if (!launched) {
// //       // Fallback: fully external browser app
// //       await launchUrl(uri, mode: LaunchMode.externalApplication);
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     WidgetsBinding.instance.removeObserver(this);
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(child: WebViewWidget(controller: _controller)),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:url_launcher/url_launcher.dart';

// // class BubbleLauncher extends StatelessWidget {
// //   const BubbleLauncher({super.key});

// //   static const bubbleUrl = 'https://web.tippledrinks.com/';

// //   Future<void> _openSite() async {
// //     final uri = Uri.parse(bubbleUrl);
// //     final ok = await launchUrl(
// //       uri,
// //       mode: LaunchMode.inAppBrowserView, // CCT on Android, SFSafariVC on iOS
// //       webViewConfiguration: const WebViewConfiguration(),
// //     );
// //     if (!ok) {
// //       await launchUrl(uri, mode: LaunchMode.externalApplication);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Center(
// //         child: ElevatedButton(
// //           onPressed: _openSite,
// //           child: const Text('Open App'),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';
// // import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

// // class BubbleWrapperPage extends StatefulWidget {
// //   const BubbleWrapperPage({super.key});
// //   @override
// //   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// // }

// // class _BubbleWrapperPageState extends State<BubbleWrapperPage> {
// //   late final WebViewController _controller;

// //   static const bubbleBase = 'https://web.tippledrinks.com/';
// //   static const deepLinkScheme = 'myapp'; // myapp://auth
// //   static const deepLinkHost = 'auth';

// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(NavigationDelegate(
// //         onNavigationRequest: (request) async {
// //           final uri = Uri.parse(request.url);

// //           // Intercept Google/Apple OAuth anywhere in your Bubble app
// //           if (_isOauthUrl(uri)) {
// //             await _startOAuth(provider: _detectProvider(uri));
// //             return NavigationDecision.prevent;
// //           }

// //           if (uri.scheme == 'intent') {
// //             await _startOAuth(provider: 'google');
// //             return NavigationDecision.prevent;
// //           }

// //           return NavigationDecision.navigate;
// //         },
// //       ))
// //       ..loadRequest(Uri.parse(bubbleBase));
// //   }

// //   bool _isOauthUrl(Uri uri) {
// //     final h = uri.host.toLowerCase();
// //     final p = uri.path.toLowerCase();
// //     final q = uri.query.toLowerCase();
// //     return h.contains('accounts.google.com') ||
// //            h.contains('appleid.apple.com') ||
// //            p.contains('oauth') ||
// //            q.contains('oauth');
// //   }

// //   String _detectProvider(Uri uri) {
// //     final h = uri.host.toLowerCase();
// //     if (h.contains('accounts.google.com')) return 'google';
// //     if (h.contains('appleid.apple.com')) return 'apple';
// //     return 'oauth';
// //   }

// //   Future<void> _startOAuth({required String provider}) async {

// //     final startUrl = Uri.parse(
// //       '$bubbleBase/start-login?provider=$provider&redirect_uri=$deepLinkScheme://$deepLinkHost',
// //     );

// //     try {
// //       // 2) Launch system auth sheet (ASWebAuthenticationSession / Custom Tabs)
// //       final result = await FlutterWebAuth2.authenticate(
// //         url: startUrl.toString(),
// //         callbackUrlScheme: deepLinkScheme, // "myapp"
// //       );

// //       final callbackUri = Uri.parse(result);

// //       final finalizeUrlParam = callbackUri.queryParameters['finalize_url'];
// //       if (finalizeUrlParam != null) {
// //         await _controller.loadRequest(Uri.parse(finalizeUrlParam));
// //         return;
// //       }

// //       final code = callbackUri.queryParameters['code'];
// //       final state = callbackUri.queryParameters['state'];

// //       if (code != null && state != null) {
// //         final finalizeUrl = Uri.parse('$bubbleBase/oauth/callback?code=$code&state=$state');
// //         await _controller.loadRequest(finalizeUrl);
// //       } else {
// //         await _controller.reload();
// //       }
// //     } catch (_) {
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(body: SafeArea(child: WebViewWidget(controller: _controller)));
// //   }
// // }
// // import 'dart:convert';
// // import 'dart:math';
// // import 'package:crypto/crypto.dart';
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';
// // import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
// // class BubbleWrapperPage extends StatefulWidget {
// //   const BubbleWrapperPage({super.key});
// //   @override
// //   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// // }

// // class _BubbleWrapperPageState extends State<BubbleWrapperPage> {
// //   late final WebViewController _controller;

// //   // --- Customize these:
// //   static const bubbleBase = 'https://web.tippledrinks.com';
// //   static const deepLinkScheme = 'survey_role'; // myapp://auth
// //   static const deepLinkHost = 'survey_role';

// //   // in-memory storage while flow is in progress:
// //   String? _pendingState;
// //   String? _pendingCodeVerifier;

// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(NavigationDelegate(
// //         onNavigationRequest: (NavigationRequest request) {
// //           final uri = Uri.tryParse(request.url);
// //           if (uri == null) return NavigationDecision.navigate;

// //           // If we detect any OAuth provider link inside the WebView, intercept it:
// //           if (_isOauthUrl(uri) || uri.scheme == 'intent') {
// //             // Launch the external browser OAuth flow (do not await here).
// //             _startOAuth(provider: _detectProvider(uri));
// //             return NavigationDecision.prevent;
// //           }

// //           return NavigationDecision.navigate;
// //         },
// //       ))
// //       ..loadRequest(Uri.parse(bubbleBase));
// //   }

// //   bool _isOauthUrl(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     final path = uri.path.toLowerCase();
// //     final query = uri.query.toLowerCase();
// //     return host.contains('accounts.google.com') ||
// //         host.contains('appleid.apple.com') ||
// //         path.contains('oauth') ||
// //         query.contains('oauth') ||
// //         host.contains('oauth');
// //   }

// //   String _detectProvider(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     if (host.contains('accounts.google.com')) return 'google';
// //     if (host.contains('appleid.apple.com')) return 'apple';
// //     return 'oauth';
// //   }

// //   // ---------------- PKCE & state helpers ----------------
// //   String _randomBase64Url(int length) {
// //     final rnd = Random.secure();
// //     final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
// //     return base64UrlEncode(bytes).replaceAll('=', '');
// //   }

// //   String _generateState() => _randomBase64Url(16);

// //   String _createCodeVerifier() => _randomBase64Url(64);

// //   String _codeChallengeFromVerifier(String verifier) {
// //     final bytes = utf8.encode(verifier);
// //     final digest = sha256.convert(bytes);
// //     return base64UrlEncode(digest.bytes).replaceAll('=', '');
// //   }

// //   // ---------------- Core OAuth starter ----------------
// //   Future<void> _startOAuth({required String provider}) async {
// //     try {
// //       final state = _generateState();
// //       final codeVerifier = _createCodeVerifier();
// //       final codeChallenge = _codeChallengeFromVerifier(codeVerifier);

// //       // persist for verification later (in-memory; move to secure storage if desired)
// //       _pendingState = state;
// //       _pendingCodeVerifier = codeVerifier;

// //       final startUrl = Uri.parse('$bubbleBase/login_screen').replace(queryParameters: {
// //         'provider': provider,
// //         // deep link back to native app:
// //         'redirect_uri': '$deepLinkScheme://$deepLinkHost',
// //         'state': state,
// //         // PKCE values — optional but recommended
// //         'code_challenge': codeChallenge,
// //         'code_challenge_method': 'S256',
// //       });

// //       debugPrint('[OAuth] starting: $startUrl');

// //       // Launch system browser; returns the full callback URL (myapp://auth?...).
// //       final result = await FlutterWebAuth2.authenticate(
// //         url: startUrl.toString(),
// //         callbackUrlScheme: deepLinkScheme,
// //       );

// //       debugPrint('[OAuth] returned callback: $result');

// //       final callbackUri = Uri.parse(result);

// //       // Optional: provider included a finalize_url which points back to Bubble UI and already finalizes session.
// //       final finalizeUrlParam = callbackUri.queryParameters['finalize_url'];
// //       if (finalizeUrlParam != null && finalizeUrlParam.isNotEmpty) {
// //         debugPrint('[OAuth] loading finalize_url into WebView');
// //         await _controller.loadRequest(Uri.parse(finalizeUrlParam));
// //         return;
// //       }

// //       // Verify state
// //       final returnedState = callbackUri.queryParameters['state'];
// //       if (returnedState == null || returnedState != _pendingState) {
// //         debugPrint('[OAuth] state mismatch (expected $_pendingState, got $returnedState)');
// //         // security: abort. You can show an error UI
// //         return;
// //       }

// //       // Classic: provider returned code & state — load Bubble finalize page in WebView so Bubble sets a cookie
// //       final code = callbackUri.queryParameters['code'];
// //       if (code != null && code.isNotEmpty) {
// //         final finalizeUrl = Uri.parse('$bubbleBase/oauth/callback').replace(queryParameters: {
// //           'code': code,
// //           'state': returnedState ?? '',
// //         });
// //         debugPrint('[OAuth] loading Bubble finalize url: $finalizeUrl');
// //         await _controller.loadRequest(finalizeUrl);
// //         return;
// //       }

// //       // If we get here: nothing useful returned — reload WebView to keep app usable
// //       await _controller.reload();
// //     } catch (err, st) {
// //       debugPrint('[OAuth] error: $err\n$st');
// //       // handle / show error to user
// //       try {
// //         await _controller.reload();
// //       } catch (_) {}
// //     } finally {
// //       // clear temporary values
// //       _pendingState = null;
// //       _pendingCodeVerifier = null;
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(child: WebViewWidget(controller: _controller)),
// //     );
// //   }
// // }
// // import 'dart:convert';
// // import 'dart:math';
// // import 'package:crypto/crypto.dart';
// // import 'package:flutter/material.dart';
// // import 'package:webview_flutter/webview_flutter.dart';
// // import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

// // class BubbleWrapperPage extends StatefulWidget {
// //   const BubbleWrapperPage({super.key});

// //   @override
// //   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// // }

// // class _BubbleWrapperPageState extends State<BubbleWrapperPage> {
// //   late final WebViewController _controller;

// //   // --- Customize these:
// //   static const bubbleBase = 'https://web.tippledrinks.com';
// //   static const deepLinkScheme = 'tipple'; // your app name or ID
// // static const deepLinkHost = 'survey_role'; // the action/path


// //   // in-memory storage while flow is in progress:
// //   String? _pendingState;
// //   String? _pendingCodeVerifier;

// //   @override
// //   void initState() {
// //     super.initState();

// //     _controller = WebViewController()
// //       ..setJavaScriptMode(JavaScriptMode.unrestricted)
// //       ..setBackgroundColor(Colors.transparent)
// //       ..setNavigationDelegate(
// //         NavigationDelegate(
// //           onNavigationRequest: (NavigationRequest request) {
// //             final uri = Uri.tryParse(request.url);
// //             if (uri == null) return NavigationDecision.navigate;

// //             // If we detect any OAuth provider link inside the WebView, intercept it:
// //             if (_isOauthUrl(uri) || uri.scheme == 'intent') {
// //               // Launch the external browser OAuth flow (do not await here).
// //               _startOAuth(provider: _detectProvider(uri));
// //               return NavigationDecision.prevent;
// //             }

// //             return NavigationDecision.navigate;
// //           },
// //         ),
// //       )
// //       ..loadRequest(Uri.parse(bubbleBase));
// //   }

// //   bool _isOauthUrl(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     final path = uri.path.toLowerCase();
// //     final query = uri.query.toLowerCase();
// //     return host.contains('accounts.google.com') ||
// //         host.contains('appleid.apple.com') ||
// //         path.contains('oauth') ||
// //         query.contains('oauth') ||
// //         host.contains('oauth');
// //   }

// //   String _detectProvider(Uri uri) {
// //     final host = uri.host.toLowerCase();
// //     if (host.contains('accounts.google.com')) return 'google';
// //     if (host.contains('appleid.apple.com')) return 'apple';
// //     return 'oauth';
// //   }

// //   // ---------------- PKCE & state helpers ----------------
// //   String _randomBase64Url(int length) {
// //     final rnd = Random.secure();
// //     final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
// //     return base64UrlEncode(bytes).replaceAll('=', '');
// //   }

// //   String _generateState() => _randomBase64Url(16);

// //   String _createCodeVerifier() => _randomBase64Url(64);

// //   String _codeChallengeFromVerifier(String verifier) {
// //     final bytes = utf8.encode(verifier);
// //     final digest = sha256.convert(bytes);
// //     return base64UrlEncode(digest.bytes).replaceAll('=', '');
// //   }

// //   // ---------------- Core OAuth starter ----------------
// //   Future<void> _startOAuth({required String provider}) async {
// //     try {
// //       final state = _generateState();
// //       final codeVerifier = _createCodeVerifier();
// //       final codeChallenge = _codeChallengeFromVerifier(codeVerifier);

// //       // persist for verification later (in-memory; move to secure storage if desired)
// //       _pendingState = state;
// //       _pendingCodeVerifier = codeVerifier;

// //       final startUrl = Uri.parse('$bubbleBase/login_screen').replace(queryParameters: {
// //         'provider': provider,
// //         // deep link back to native app:
// //         'redirect_uri': '$bubbleBase/home_screen_bartender',
// //         'state': state,
// //         // PKCE values — optional but recommended
// //         'code_challenge': codeChallenge,
// //         'code_challenge_method': 'S256',
// //       });

// //       debugPrint('[OAuth] starting: $startUrl');

// //       // Launch system browser; returns the full callback URL (myapp://auth?...).
// //       final result = await FlutterWebAuth2.authenticate(
// //         url: startUrl.toString(),
// //         callbackUrlScheme: deepLinkScheme,
// //       );

// //       debugPrint('[OAuth] returned callback: $result');

// //       final callbackUri = Uri.parse(result);

// //       // Optional: provider included a finalize_url which points back to Bubble UI and already finalizes session.
// //       final finalizeUrlParam = callbackUri.queryParameters['finalize_url'];
// //       if (finalizeUrlParam != null && finalizeUrlParam.isNotEmpty) {
// //         debugPrint('[OAuth] loading finalize_url into WebView');
// //         await _controller.loadRequest(Uri.parse(finalizeUrlParam));

// //         // Wait briefly for Bubble to complete session setup
// //         await Future.delayed(const Duration(seconds: 2));

// //         // ✅ Redirect to your Bubble survey_role page
// //         final surveyUrl = Uri.parse('$bubbleBase/survey_role');
// //         debugPrint('[OAuth] redirecting to survey_role page: $surveyUrl');
// //         await _controller.loadRequest(surveyUrl);
// //         return;
// //       }

// //       // Verify state
// //       final returnedState = callbackUri.queryParameters['state'];
// //       if (returnedState == null || returnedState != _pendingState) {
// //         debugPrint('[OAuth] state mismatch (expected $_pendingState, got $returnedState)');
// //         // security: abort. You can show an error UI
// //         return;
// //       }

// //       // Classic: provider returned code & state — load Bubble finalize page in WebView so Bubble sets a cookie
// //       final code = callbackUri.queryParameters['code'];
// //       if (code != null && code.isNotEmpty) {
// //         final finalizeUrl = Uri.parse('$bubbleBase/oauth/callback').replace(queryParameters: {
// //           'code': code,
// //           'state': returnedState ?? '',
// //         });
// //         debugPrint('[OAuth] loading Bubble finalize url: $finalizeUrl');
// //         await _controller.loadRequest(finalizeUrl);

// //         await Future.delayed(const Duration(seconds: 2));

// //         final surveyUrl = Uri.parse('$bubbleBase/home_screen_bartender');
// //         debugPrint('[OAuth] redirecting to home_screen_bartender page: $surveyUrl');
// //         await _controller.loadRequest(surveyUrl);
// //         return;
// //       }

// //       // If we get here: nothing useful returned — reload WebView to keep app usable
// //       await _controller.reload();
// //     } catch (err, st) {
// //       debugPrint('[OAuth] error: $err\n$st');
// //       // handle / show error to user
// //       try {
// //         await _controller.reload();
// //       } catch (_) {}
// //     } finally {
// //       // clear temporary values
// //       _pendingState = null;
// //       _pendingCodeVerifier = null;
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: SafeArea(
// //         child: WebViewWidget(controller: _controller),
// //       ),
// //     );
// //   }
// // }
// import 'dart:convert';
// import 'dart:math';
// import 'package:crypto/crypto.dart';
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

// class BubbleWrapperPage extends StatefulWidget {
//   const BubbleWrapperPage({super.key});

//   @override
//   State<BubbleWrapperPage> createState() => _BubbleWrapperPageState();
// }

// class _BubbleWrapperPageState extends State<BubbleWrapperPage> {
//   late final WebViewController _controller;

//   // --- Customize these:
//   static const bubbleBase = 'https://web.tippledrinks.com'; // Your Bubble domain
//   static const deepLinkScheme = 'tipple'; // Your app scheme (from Android/iOS config)
//   static const deepLinkHost = 'auth'; // The host part of your redirect URI (tipple://auth)

//   // in-memory storage while flow is in progress:
//   String? _pendingState;
//   String? _pendingCodeVerifier;

//   @override
//   void initState() {
//     super.initState();

//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(Colors.transparent)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onNavigationRequest: (NavigationRequest request) {
//             final uri = Uri.tryParse(request.url);
//             if (uri == null) return NavigationDecision.navigate;

//             // Detect OAuth URLs (Google/Apple)
//             if (_isOauthUrl(uri) || uri.scheme == 'intent') {
//               _startOAuth(provider: _detectProvider(uri));
//               return NavigationDecision.prevent;
//             }

//             return NavigationDecision.navigate;
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(bubbleBase));
//   }

//   bool _isOauthUrl(Uri uri) {
//     final host = uri.host.toLowerCase();
//     final path = uri.path.toLowerCase();
//     final query = uri.query.toLowerCase();
//     return host.contains('accounts.google.com') ||
//         host.contains('appleid.apple.com') ||
//         path.contains('oauth') ||
//         query.contains('oauth') ||
//         host.contains('oauth');
//   }

//   String _detectProvider(Uri uri) {
//     final host = uri.host.toLowerCase();
//     if (host.contains('accounts.google.com')) return 'google';
//     if (host.contains('appleid.apple.com')) return 'apple';
//     return 'oauth';
//   }

//   // ---------------- PKCE & state helpers ----------------
//   String _randomBase64Url(int length) {
//     final rnd = Random.secure();
//     final bytes = List<int>.generate(length, (_) => rnd.nextInt(256));
//     return base64UrlEncode(bytes).replaceAll('=', '');
//   }

//   String _generateState() => _randomBase64Url(16);

//   String _createCodeVerifier() => _randomBase64Url(64);

//   String _codeChallengeFromVerifier(String verifier) {
//     final bytes = utf8.encode(verifier);
//     final digest = sha256.convert(bytes);
//     return base64UrlEncode(digest.bytes).replaceAll('=', '');
//   }

//   // ---------------- Core OAuth starter ----------------
//   Future<void> _startOAuth({required String provider}) async {
//     try {
//       final state = _generateState();
//       final codeVerifier = _createCodeVerifier();
//       final codeChallenge = _codeChallengeFromVerifier(codeVerifier);

//       // persist temporarily
//       _pendingState = state;
//       _pendingCodeVerifier = codeVerifier;

//       // Bubble login page with PKCE & redirect
//       final startUrl = Uri.parse('$bubbleBase/login_screen').replace(queryParameters: {
//         'provider': provider,
//         'redirect_uri': '$deepLinkScheme://$deepLinkHost', // tipple://auth
//         'state': state,
//         'code_challenge': codeChallenge,
//         'code_challenge_method': 'S256',
//       });

//       debugPrint('[OAuth] Starting login at: $startUrl');

//       // Launch system browser and wait for callback
//       final result = await FlutterWebAuth2.authenticate(
//         url: startUrl.toString(),
//         callbackUrlScheme: deepLinkScheme, // tipple
//       );

//       debugPrint('[OAuth] Returned callback: $result');
//       final callbackUri = Uri.parse(result);

//       // Optional: provider included finalize_url (Bubble sets session)
//       final finalizeUrlParam = callbackUri.queryParameters['finalize_url'];
//       if (finalizeUrlParam != null && finalizeUrlParam.isNotEmpty) {
//         debugPrint('[OAuth] Loading finalize_url...');
//         await _controller.loadRequest(Uri.parse(finalizeUrlParam));

//         // Wait for Bubble to finish session
//         await Future.delayed(const Duration(seconds: 3));

//         // ✅ Redirect to your Bubble home screen
//         final homeUrl = Uri.parse('$bubbleBase/home_screen_bartender');
//         debugPrint('[OAuth] Redirecting to bartender home: $homeUrl');
//         await _controller.loadRequest(homeUrl);
//         return;
//       }

//       // Verify state
//       final returnedState = callbackUri.queryParameters['state'];
//       if (returnedState == null || returnedState != _pendingState) {
//         debugPrint('[OAuth] State mismatch (expected $_pendingState, got $returnedState)');
//         return;
//       }

//       // Provider returned code -> finalize in Bubble
//       final code = callbackUri.queryParameters['code'];
//       if (code != null && code.isNotEmpty) {
//         final finalizeUrl = Uri.parse('$bubbleBase/oauth/callback').replace(queryParameters: {
//           'code': code,
//           'state': returnedState,
//         });

//         debugPrint('[OAuth] Loading Bubble finalize URL: $finalizeUrl');
//         await _controller.loadRequest(finalizeUrl);

//         // Wait for Bubble session to complete
//         await Future.delayed(const Duration(seconds: 3));

//         // ✅ Redirect to bartender home screen
//         final homeUrl = Uri.parse('$bubbleBase/home_screen_bartender');
//         debugPrint('[OAuth] Redirecting user to bartender home: $homeUrl');
//         await _controller.loadRequest(homeUrl);
//         return;
//       }

//       // If nothing returned, just reload
//       await _controller.reload();
//     } catch (err, st) {
//       debugPrint('[OAuth] Error: $err\n$st');
//       try {
//         await _controller.reload();
//       } catch (_) {}
//     } finally {
//       _pendingState = null;
//       _pendingCodeVerifier = null;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: WebViewWidget(controller: _controller),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BubbleLauncher extends StatelessWidget {
  const BubbleLauncher({super.key});

  static const bubbleUrl = 'https://web.tippledrinks.com';

  Future<void> _openSite() async {
    final uri = Uri.parse(bubbleUrl);
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.inAppBrowserView, // CCT on Android, SFSafariVC on iOS
      webViewConfiguration: const WebViewConfiguration(),
    );
    if (!ok) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: _openSite,
          child: const Text('Open App'),
        ),
      ),
    );
  }
}