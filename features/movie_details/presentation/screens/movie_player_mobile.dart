import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart'; // استيراد مكتبة الموبايل
import 'package:movies/core/constants/app_colors.dart';

class MoviePlayerMobile extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final Map<String, String> servers;
  final String selectedServer;
  final Function(String) onServerChanged;

  const MoviePlayerMobile({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.servers,
    required this.selectedServer,
    required this.onServerChanged,
  });

  @override
  State<MoviePlayerMobile> createState() => _MoviePlayerMobileState();
}

class _MoviePlayerMobileState extends State<MoviePlayerMobile> {
  // ✅ حرف C كبير في مكتبة الموبايل
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.backgroundBlack)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            print('WebView Error: ${error.description}');
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(_getServerUrl()));
  }

  String _getServerUrl() {
    return widget.servers[widget.selectedServer]!
        .replaceAll('{id}', widget.movieId.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.85),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.primaryGold),
                  const SizedBox(height: 16),
                  Text('Loading Movie...', style: TextStyle(color: AppColors.white, fontSize: 16)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}