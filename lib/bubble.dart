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
// //         child: Stack(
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
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:tipple_drinks/controller/controller.dart';
// import 'package:webview_flutter/webview_flutter.dart';

// class BubbleWebViewPage extends StatelessWidget {
//   final AuthController auth = Get.put(AuthController());

//   BubbleWebViewPage({super.key}) {
//     // Initialize the controller with your Bubble URL
//     auth.initWebViewController(initialUrl: 'https://web.tippledrinks.com/');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: Obx(() {
//           return Stack(
//             children: [
//               WebViewWidget(controller: auth.webViewController),
//               if (auth.isLoading.value) const Center(child: CircularProgressIndicator()),
//             ],
//           );
//         }),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import 'package:webview_flutter/webview_flutter.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({Key? key}) : super(key: key);

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => isLoading = true),
          onPageFinished: (_) => setState(() => isLoading = false),
          onWebResourceError: (err) {
            debugPrint("WebView error: $err");
          },
        ),
      )
      ..loadRequest(
        Uri.parse("https://web.tippledrinks.com/authentication_screen"), 
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Authentication")),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
