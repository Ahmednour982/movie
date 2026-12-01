import 'package:flutter/material.dart';
import 'package:webview_windows/webview_windows.dart'; // استيراد مكتبة الويندوز
import 'package:movies/core/constants/app_colors.dart';

class MoviePlayerDesktop extends StatefulWidget {
  final int movieId;
  final String movieTitle;
  final Map<String, String> servers;
  final String selectedServer;
  final Function(String) onServerChanged;

  const MoviePlayerDesktop({
    super.key,
    required this.movieId,
    required this.movieTitle,
    required this.servers,
    required this.selectedServer,
    required this.onServerChanged,
  });

  @override
  State<MoviePlayerDesktop> createState() => _MoviePlayerDesktopState();
}

class _MoviePlayerDesktopState extends State<MoviePlayerDesktop> {
  // ✅ حرف c صغير في مكتبة الويندوز
  final WebviewController _controller = WebviewController();
  bool _isLoading = true;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  @override
  void didUpdateWidget(covariant MoviePlayerDesktop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedServer != oldWidget.selectedServer ||
        widget.movieId != oldWidget.movieId) {
      _loadMovie();
    }
  }

  Future<void> _initWebView() async {
    try {
      await _controller.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isLoading = false;
        });
      }
      _loadMovie();
    } catch (e) {
      print('WebView Desktop init error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getServerUrl() {
    return widget.servers[widget.selectedServer]!
        .replaceAll('{id}', widget.movieId.toString());
  }

  void _loadMovie() {
    if (mounted) setState(() => _isLoading = true);
    _controller.loadUrl(_getServerUrl());

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundBlack,
      child: Stack(
        children: [
          if (_isInitialized)
            Webview(_controller)
          else
            const Center(child: CircularProgressIndicator(color: AppColors.primaryGold)),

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
      ),
    );
  }
}