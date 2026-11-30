import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../config/app_font.dart';

class TapCheckoutWebViewScreen extends StatefulWidget {
  const TapCheckoutWebViewScreen({
    super.key,
    required this.redirectUrl,
  });

  final String redirectUrl;

  @override
  State<TapCheckoutWebViewScreen> createState() =>
      _TapCheckoutWebViewScreenState();
}

class _TapCheckoutWebViewScreenState extends State<TapCheckoutWebViewScreen> {
  late final WebViewController _controller;
  int _loadingProgress = 0;
  bool _hasReturned = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() => _loadingProgress = progress);
            }
          },
          onNavigationRequest: (request) {
            final interceptedId = _extractPaymentId(request.url);
            if (interceptedId != null) {
              _finishWithPaymentId(interceptedId);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (url) {
            final interceptedId = _extractPaymentId(url);
            if (interceptedId != null) {
              _finishWithPaymentId(interceptedId);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.redirectUrl));
  }

  String? _extractPaymentId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    // Intercept return redirect to baho.com.sa/fees?paymentId=... (or any callback with paymentId)
    final paymentId = uri.queryParameters['paymentId'];
    if (paymentId != null && paymentId.isNotEmpty) {
      return paymentId;
    }
    return null;
  }

  void _finishWithPaymentId(String? paymentId) {
    if (_hasReturned || !mounted) return;
    _hasReturned = true;
    Get.back(result: paymentId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => _finishWithPaymentId(null),
        ),
        title: Text(
          'Pay Site Fees'.tr,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          if (_loadingProgress < 100)
            LinearProgressIndicator(
              value: _loadingProgress / 100,
              minHeight: 3,
              color: AppColor.primary,
              backgroundColor: AppColor.primary.withValues(alpha: 0.15),
            ),
          Expanded(
            child: WebViewWidget(controller: _controller),
          ),
        ],
      ),
    );
  }
}
