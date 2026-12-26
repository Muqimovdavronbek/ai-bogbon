import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../domain/models/analysis_result.dart';
import '../theme/app_theme.dart';
import 'big_action_button.dart';

class VideoPlayerSheet extends StatefulWidget {
  const VideoPlayerSheet({super.key, required this.lesson});

  final VideoLesson lesson;

  static Future<void> show(BuildContext context, VideoLesson lesson) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => VideoPlayerSheet(lesson: lesson),
    );
  }

  @override
  State<VideoPlayerSheet> createState() => _VideoPlayerSheetState();
}

class _VideoPlayerSheetState extends State<VideoPlayerSheet> {
  WebViewController? _controller;
  bool _useRussian = false;
  bool _isLoading = true;
  bool _webViewSupported = false;

  String get _currentUrl => _useRussian
      ? widget.lesson.youtubeSearchRuUrl
      : widget.lesson.youtubeSearchUrl;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    final isMobilePlatform =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!isMobilePlatform) {
      _webViewSupported = false;
      _isLoading = false;
      return;
    }

    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) setState(() => _isLoading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
            onWebResourceError: (_) {
              if (mounted) setState(() => _isLoading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(_currentUrl));
      _controller = controller;
      _webViewSupported = true;
    } catch (_) {
      _webViewSupported = false;
      _isLoading = false;
    }
  }

  void _switchLanguage(bool russian) {
    setState(() {
      _useRussian = russian;
      _isLoading = _webViewSupported;
    });
    _controller?.loadRequest(Uri.parse(_currentUrl));
  }

  Future<void> _openExternally() async {
    final uri = Uri.parse(_currentUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Internet aloqasini tekshiring yoki pastdagi qo'llanmani oflayn o'qing.",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sheetHeight = MediaQuery.of(context).size.height * 0.88;
    return SafeArea(
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          children: [
            // Top bar with huge Close button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Color(0xFFDC2626),
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.lesson.sarlavha,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Yopish',
                    constraints: const BoxConstraints(
                      minWidth: 60,
                      minHeight: 60,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    iconSize: 34,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            // Highlighted "Videoda nimaga qarang" callout
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.voiceGoldSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.voiceGold, width: 2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.visibility_rounded,
                    color: AppColors.voiceGold,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          fontSize: 18,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Videoda nimaga qarang: ',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: widget.lesson.videodaNimagaQarang),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Uzbek / Russian video search switcher
            if (widget.lesson.youtubeQidiruvRu.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        selected: !_useRussian,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 64),
                          child: ElevatedButton(
                            onPressed: () => _switchLanguage(false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !_useRussian
                                  ? AppColors.primaryGreen
                                  : Colors.white,
                              foregroundColor: !_useRussian
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.primaryGreen,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              !_useRussian
                                  ? "✓ O'zbekcha videolar"
                                  : "O'zbekcha videolar",
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        selected: _useRussian,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 64),
                          child: ElevatedButton(
                            onPressed: () => _switchLanguage(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _useRussian
                                  ? AppColors.primaryGreen
                                  : Colors.white,
                              foregroundColor: _useRussian
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.primaryGreen,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              _useRussian
                                  ? '✓ Ruscha videolar'
                                  : 'Ruscha videolar',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 6),

            // In-app WebView player (mobile) or clear interactive launch panel
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.surfaceTint,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder, width: 2),
                ),
                child: _webViewSupported && _controller != null
                    ? Stack(
                        children: [
                          WebViewWidget(controller: _controller!),
                          if (_isLoading)
                            const Center(
                              child: CircularProgressIndicator(strokeWidth: 5),
                            ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.ondemand_video_rounded,
                              size: 72,
                              color: Color(0xFFDC2626),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Qidiruv so\'zi: "${_useRussian ? widget.lesson.youtubeQidiruvRu : widget.lesson.youtubeQidiruvUz}"',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Tavsiya etilgan davomiylik: ${widget.lesson.davomiylikTavsiyasi}",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            BigActionButton(
                              label: 'YouTube da ochish',
                              icon: Icons.play_arrow_rounded,
                              backgroundColor: const Color(0xFFDC2626),
                              onPressed: _openExternally,
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: BigActionButton(
                label: 'Yopish',
                icon: Icons.arrow_back_rounded,
                backgroundColor: AppColors.primaryGreen,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
