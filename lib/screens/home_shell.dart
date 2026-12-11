import 'dart:async';
import 'dart:collection';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../services/session_service.dart';
import '../widgets/offline_view.dart';
import '../widgets/services_sheet.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.initialUrl,
  });

  final String initialUrl;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  InAppWebViewController? _webController;
  PullToRefreshController? _pullToRefreshController;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _splashSafetyTimer;

  double _progress = 0;
  bool _showSplash = true;
  bool _isOffline = false;
  bool _hasLoadError = false;
  String? _errorDetail;
  WebUri? _currentUri;
  DateTime? _lastBackPressed;

  static const String _appLayoutFixJs = r'''
(function () {
  var STYLE_ID = 'hb-app-layout-fix';
  var CSS_TEXT = [
    '::-webkit-scrollbar, html::-webkit-scrollbar, body::-webkit-scrollbar {',
    '  width: 0px !important;',
    '  height: 0px !important;',
    '  display: none !important;',
    '  background: transparent !important;',
    '}',
    'html, body {',
    '  max-width: 100% !important;',
    '  overflow-x: hidden !important;',
    '  overscroll-behavior-x: none !important;',
    '  -webkit-overflow-scrolling: touch !important;',
    '}',
    '@media (max-width: 991.98px) {',
    '  .hero-one__slider, .hero-one__slider .swiper-slide, .container.large-container {',
    '    max-width: 100% !important;',
    '    box-sizing: border-box !important;',
    '  }',
    '  .hero-one__slide {',
    '    flex-direction: column !important;',
    '    align-items: center !important;',
    '    text-align: center !important;',
    '    max-width: 100% !important;',
    '    overflow-x: hidden !important;',
    '  }',
    '  .hero-one__slide .hero-content {',
    '    width: 100% !important;',
    '    max-width: 100% !important;',
    '    margin-left: 0 !important;',
    '    padding: 18px 10px 24px !important;',
    '    box-sizing: border-box !important;',
    '  }',
    '  .hero-one__slide .hero-title {',
    '    font-size: clamp(24px, 7.2vw, 38px) !important;',
    '    line-height: 1.24 !important;',
    '    letter-spacing: -0.01em !important;',
    '    word-spacing: 0.03em !important;',
    '    max-width: 100% !important;',
    '    overflow-wrap: break-word !important;',
    '  }',
    '  .hero-one__slide .hero-content p {',
    '    font-size: 14.5px !important;',
    '    line-height: 1.6 !important;',
    '    max-width: 100% !important;',
    '    padding: 0 4px !important;',
    '    box-sizing: border-box !important;',
    '  }',
    '  .hero-one__slide .hero-thumb {',
    '    max-width: 100% !important;',
    '    overflow: hidden !important;',
    '  }',
    '  .hero-one__slide .hero-thumb .shape-3 {',
    '    left: 8px !important;',
    '    max-width: 38% !important;',
    '  }',
    '  .hero-one__slide .hero-thumb .shape-4 {',
    '    right: 8px !important;',
    '    max-width: 36% !important;',
    '  }',
    '}',
    'div.hb-quick-contact {',
    '  position: fixed !important;',
    '  right: 14px !important;',
    '  bottom: 14px !important;',
    '  top: auto !important;',
    '  gap: 10px !important;',
    '  z-index: 9990 !important;',
    '  display: flex !important;',
    '  flex-direction: column !important;',
    '  align-items: center !important;',
    '  margin: 0 !important;',
    '  padding: 0 !important;',
    '  transform: none !important;',
    '}',
    'div.hb-quick-contact > a.hb-quick-contact__link {',
    '  width: 44px !important;',
    '  height: 44px !important;',
    '  min-width: 44px !important;',
    '  min-height: 44px !important;',
    '  padding: 0 !important;',
    '  margin: 0 !important;',
    '  border-radius: 50% !important;',
    '  display: flex !important;',
    '  align-items: center !important;',
    '  justify-content: center !important;',
    '  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.35) !important;',
    '}',
    'div.hb-quick-contact > a.hb-quick-contact__link svg {',
    '  width: 20px !important;',
    '  height: 20px !important;',
    '}',
    '#baba-ai .hbai-launch, .hbai-launch {',
    '  position: fixed !important;',
    '  right: 10px !important;',
    '  bottom: 142px !important;',
    '  top: auto !important;',
    '  width: 52px !important;',
    '  height: 52px !important;',
    '  z-index: 9995 !important;',
    '  margin: 0 !important;',
    '  padding: 0 !important;',
    '}',
    '#baba-ai .hbai-launch .hbai-avatar, .hbai-launch .hbai-avatar {',
    '  --s: 52px !important;',
    '  width: 52px !important;',
    '  height: 52px !important;',
    '}',
    '#baba-ai .hbai-launch .hbai-ai-chip, .hbai-launch .hbai-ai-chip {',
    '  left: -4px !important;',
    '  top: -4px !important;',
    '  font-size: 8.5px !important;',
    '  padding: 2px 5px !important;',
    '  line-height: 1.2 !important;',
    '}',
    '#baba-ai .hbai-hello, .hbai-hello {',
    '  right: 72px !important;',
    '  bottom: 146px !important;',
    '  max-width: calc(100vw - 90px) !important;',
    '  z-index: 9995 !important;',
    '}',
    '#baba-ai.is-open .hbai-panel, .hbai.is-open .hbai-panel {',
    '  position: fixed !important;',
    '  inset: 0 !important;',
    '  width: 100% !important;',
    '  height: 100% !important;',
    '  max-height: 100% !important;',
    '  border-radius: 0 !important;',
    '  z-index: 10005 !important;',
    '}',
    'body.hbai-lock .hb-quick-contact,',
    'body.hbai-lock .progress-wrap {',
    '  opacity: 0 !important;',
    '  pointer-events: none !important;',
    '}',
    '.progress-wrap {',
    '  left: 14px !important;',
    '  right: auto !important;',
    '  bottom: 14px !important;',
    '  z-index: 9985 !important;',
    '}'
  ].join('\n');

  function positionFloatingButtons() {
    var qc = document.querySelector('.hb-quick-contact');
    if (qc) {
      qc.style.setProperty('position', 'fixed', 'important');
      qc.style.setProperty('right', '14px', 'important');
      qc.style.setProperty('bottom', '14px', 'important');
      qc.style.setProperty('top', 'auto', 'important');
      qc.style.setProperty('gap', '10px', 'important');
      qc.style.setProperty('margin', '0', 'important');
      qc.style.setProperty('padding', '0', 'important');
    }
    var aiBtn = document.querySelector('.hbai-launch');
    if (aiBtn) {
      var bottomPx = 142;
      if (qc) {
        var rect = qc.getBoundingClientRect();
        if (rect && rect.height > 0 && rect.top > 0) {
          bottomPx = Math.max(132, Math.round(window.innerHeight - rect.top + 16));
        }
      }
      aiBtn.style.setProperty('position', 'fixed', 'important');
      aiBtn.style.setProperty('right', '10px', 'important');
      aiBtn.style.setProperty('bottom', bottomPx + 'px', 'important');
      aiBtn.style.setProperty('top', 'auto', 'important');
      var hello = document.querySelector('.hbai-hello');
      if (hello) {
        hello.style.setProperty('bottom', (bottomPx + 4) + 'px', 'important');
        hello.style.setProperty('right', '72px', 'important');
      }
    }
  }

  function ensureStyleLast() {
    var head = document.head || document.documentElement;
    if (!head) return;
    var el = document.getElementById(STYLE_ID);
    if (!el) {
      el = document.createElement('style');
      el.id = STYLE_ID;
      el.type = 'text/css';
      el.textContent = CSS_TEXT;
      head.appendChild(el);
    } else if (head.lastElementChild !== el) {
      head.appendChild(el);
    }
    positionFloatingButtons();
  }

  ensureStyleLast();
  if (!window.__hbLayoutObserver) {
    if (document.head) {
      window.__hbLayoutObserver = new MutationObserver(ensureStyleLast);
      window.__hbLayoutObserver.observe(document.head, { childList: true });
    }
    if (document.body) {
      window.__hbBodyObserver = new MutationObserver(positionFloatingButtons);
      window.__hbBodyObserver.observe(document.body, { childList: true });
    }
    window.addEventListener('resize', positionFloatingButtons);
    [250, 700, 1500, 3000, 5000].forEach(function (ms) {
      setTimeout(function () {
        ensureStyleLast();
        if (ms === 350 || ms === 250) {
          try { window.dispatchEvent(new Event('resize')); } catch (_) {}
        }
      }, ms);
    });
  }
})();
''';

  final InAppWebViewSettings _webViewSettings = InAppWebViewSettings(
    javaScriptEnabled: true,
    javaScriptCanOpenWindowsAutomatically: true,
    supportMultipleWindows: true,
    domStorageEnabled: true,
    databaseEnabled: true,
    thirdPartyCookiesEnabled: true,
    sharedCookiesEnabled: true,
    incognito: false,
    cacheEnabled: true,
    cacheMode: CacheMode.LOAD_DEFAULT,
    allowsInlineMediaPlayback: true,
    mediaPlaybackRequiresUserGesture: false,
    allowsBackForwardNavigationGestures: true,
    useShouldOverrideUrlLoading: true,
    useHybridComposition: true,
    offscreenPreRaster: true,
    useWideViewPort: true,
    loadWithOverviewMode: false,
    textZoom: 100,
    supportZoom: false,
    builtInZoomControls: false,
    displayZoomControls: false,
    verticalScrollBarEnabled: false,
    horizontalScrollBarEnabled: false,
    scrollBarStyle: ScrollBarStyle.SCROLLBARS_INSIDE_OVERLAY,
    transparentBackground: true,
    overScrollMode: OverScrollMode.IF_CONTENT_SCROLLS,
    allowFileAccessFromFileURLs: false,
    allowUniversalAccessFromFileURLs: false,
    userAgent:
        'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36 HostingBabaApp/1.0',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentUri = WebUri(widget.initialUrl);

    if (!kIsWeb) {
      _pullToRefreshController = PullToRefreshController(
        settings: PullToRefreshSettings(
          color: AppConfig.primaryRed,
          backgroundColor: AppConfig.cardDark,
        ),
        onRefresh: () async {
          await _reloadCurrentPage();
        },
      );
    }

    _initConnectivity();

    // Ensure splash fades out even on very slow networks so user sees progress/error UI.
    _splashSafetyTimer = Timer(const Duration(milliseconds: 3500), () {
      if (mounted && _showSplash) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySub?.cancel();
    _splashSafetyTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      SessionService.instance.persistSession(currentUrl: _currentUri);
    }
  }

  Future<void> _initConnectivity() async {
    try {
      final initial = await Connectivity().checkConnectivity();
      _handleConnectivityUpdate(initial, triggerReload: false);
    } catch (_) {}

    _connectivitySub = Connectivity().onConnectivityChanged.listen((results) {
      _handleConnectivityUpdate(results, triggerReload: true);
    });
  }

  void _handleConnectivityUpdate(
    List<ConnectivityResult> results, {
    required bool triggerReload,
  }) {
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (!mounted) return;

    final wasOffline = _isOffline;
    setState(() => _isOffline = offline);

    if (triggerReload && wasOffline && !offline && _hasLoadError) {
      _reloadCurrentPage();
    }
  }

  Future<void> _reloadCurrentPage() async {
    if (!mounted) return;
    setState(() {
      _hasLoadError = false;
      _errorDetail = null;
    });

    final controller = _webController;
    if (controller == null) return;

    try {
      final current = await controller.getUrl();
      if (current == null || current.toString() == 'about:blank') {
        await controller.loadUrl(
          urlRequest: URLRequest(url: WebUri(widget.initialUrl)),
        );
      } else {
        await controller.reload();
      }
    } catch (_) {
      _pullToRefreshController?.endRefreshing();
    }
  }

  Future<void> _navigateToUrl(String url) async {
    setState(() {
      _hasLoadError = false;
      _errorDetail = null;
    });
    await _webController?.loadUrl(
      urlRequest: URLRequest(url: WebUri(url)),
    );
  }

  bool _shouldLaunchExternally(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return true;
    }
    final host = uri.host.toLowerCase();
    return AppConfig.externalSocialHosts.any(
      (ext) => host == ext || host.endsWith('.$ext'),
    );
  }

  Future<void> _launchExternalUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No compatible app found to open this link.'),
            backgroundColor: AppConfig.cardDark,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open external link.'),
            backgroundColor: AppConfig.cardDark,
          ),
        );
      }
    }
  }

  int _selectedTabIndex() {
    final path = (_currentUri?.path ?? '/').toLowerCase();
    if (path.contains('projects') || path.contains('portfolio')) return 2;
    if (path.contains('blog')) return 3;
    if (path.contains('contact')) return 4;
    if (path.contains('service') ||
        path.contains('marketing') ||
        path.contains('seo') ||
        path.contains('design') ||
        path.contains('development') ||
        path.contains('advertising') ||
        path.contains('whatsapp')) {
      return 1;
    }
    return 0;
  }

  void _onBottomTabTap(int index) {
    switch (index) {
      case 0:
        _navigateToUrl(AppConfig.baseUrl);
        break;
      case 1:
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ServicesSheet(
            onSelectUrl: _navigateToUrl,
            onLaunchExternal: _launchExternalUrl,
          ),
        );
        break;
      case 2:
        _navigateToUrl(AppConfig.resolveUrl('projects'));
        break;
      case 3:
        _navigateToUrl(AppConfig.resolveUrl('blogs'));
        break;
      case 4:
        _navigateToUrl(AppConfig.resolveUrl('contact'));
        break;
    }
  }

  Future<void> _handleBackNavigation() async {
    final controller = _webController;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 2),
            content: Text('Press back again to exit Hosting Baba'),
            backgroundColor: AppConfig.cardDark,
          ),
        );
      }
      return;
    }

    await SessionService.instance.persistSession(currentUrl: _currentUri);
    await SystemNavigator.pop();
  }

  void _openPopupWindow(int windowId) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppConfig.backgroundDark,
          insetPadding: const EdgeInsets.all(12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppConfig.borderDark),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.78,
              child: Column(
                children: [
                  Container(
                    height: 46,
                    color: AppConfig.cardDark,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Text(
                          AppConfig.appName,
                          style: TextStyle(
                            color: AppConfig.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppConfig.textMuted,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: InAppWebView(
                      windowId: windowId,
                      initialSettings: _webViewSettings,
                      onCloseWindow: (_) {
                        if (Navigator.of(dialogContext).canPop()) {
                          Navigator.of(dialogContext).pop();
                        }
                      },
                      onLoadStop: (controller, url) async {
                        await SessionService.instance.persistSession(
                          currentUrl: url,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _applyLayoutFix(InAppWebViewController controller) async {
    try {
      await controller.evaluateJavascript(source: _appLayoutFixJs);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final activeTab = _selectedTabIndex();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          await _handleBackNavigation();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: AppConfig.backgroundDark,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppConfig.backgroundDark,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppConfig.backgroundDark,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    if (_isOffline)
                      Container(
                        width: double.infinity,
                        color: AppConfig.primaryRed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Offline mode — waiting to sync',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_progress > 0 && _progress < 1.0 && !_hasLoadError)
                      LinearProgressIndicator(
                        value: _progress,
                        minHeight: 2.5,
                        backgroundColor: AppConfig.backgroundDark,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppConfig.primaryRed,
                        ),
                      ),
                    Expanded(
                      child: _hasLoadError
                          ? OfflineView(
                              isOffline: _isOffline,
                              errorDetail: _errorDetail,
                              onRetry: _reloadCurrentPage,
                            )
                          : InAppWebView(
                              initialUrlRequest: URLRequest(
                                url: WebUri(widget.initialUrl),
                              ),
                              initialSettings: _webViewSettings,
                              initialUserScripts:
                                  UnmodifiableListView<UserScript>([
                                UserScript(
                                  source: _appLayoutFixJs,
                                  injectionTime:
                                      UserScriptInjectionTime.AT_DOCUMENT_END,
                                ),
                              ]),
                              pullToRefreshController: _pullToRefreshController,
                              onWebViewCreated: (controller) {
                                _webController = controller;
                              },
                              onLoadStart: (controller, url) {
                                if (!mounted) return;
                                setState(() {
                                  _currentUri = url;
                                  _hasLoadError = false;
                                  _errorDetail = null;
                                });
                              },
                              onPageCommitVisible: (controller, url) {
                                _applyLayoutFix(controller);
                                if (mounted && _showSplash) {
                                  setState(() => _showSplash = false);
                                }
                              },
                              onProgressChanged: (controller, progress) {
                                if (!mounted) return;
                                setState(() {
                                  _progress = progress / 100.0;
                                  if (progress >= 55 && _showSplash) {
                                    _showSplash = false;
                                  }
                                });
                                if (progress == 100) {
                                  _pullToRefreshController?.endRefreshing();
                                }
                              },
                              onLoadStop: (controller, url) async {
                                _pullToRefreshController?.endRefreshing();
                                await _applyLayoutFix(controller);
                                if (mounted) {
                                  setState(() {
                                    _currentUri = url;
                                    _progress = 1.0;
                                    _showSplash = false;
                                  });
                                }
                                await SessionService.instance.persistSession(
                                  currentUrl: url,
                                );
                              },
                              onReceivedError: (controller, request, error) {
                                _pullToRefreshController?.endRefreshing();
                                if (request.isForMainFrame ?? true) {
                                  if (!mounted) return;
                                  setState(() {
                                    _showSplash = false;
                                    _hasLoadError = true;
                                    _errorDetail = error.description;
                                  });
                                }
                              },
                              onReceivedHttpError:
                                  (controller, request, errorResponse) {
                                _pullToRefreshController?.endRefreshing();
                                final code = errorResponse.statusCode ?? 0;
                                if ((request.isForMainFrame ?? true) &&
                                    code >= 500) {
                                  if (!mounted) return;
                                  setState(() {
                                    _showSplash = false;
                                    _hasLoadError = true;
                                    _errorDetail =
                                        'Server returned status $code. Please try again.';
                                  });
                                }
                              },
                              shouldOverrideUrlLoading:
                                  (controller, navigationAction) async {
                                final uri = navigationAction.request.url;
                                if (uri == null) {
                                  return NavigationActionPolicy.ALLOW;
                                }
                                if (_shouldLaunchExternally(uri)) {
                                  await _launchExternalUrl(uri.toString());
                                  return NavigationActionPolicy.CANCEL;
                                }
                                return NavigationActionPolicy.ALLOW;
                              },
                              onCreateWindow:
                                  (controller, createWindowAction) async {
                                final uri = createWindowAction.request.url;
                                if (uri != null &&
                                    _shouldLaunchExternally(uri)) {
                                  await _launchExternalUrl(uri.toString());
                                  return false;
                                }
                                _openPopupWindow(createWindowAction.windowId);
                                return true;
                              },
                              onPermissionRequest:
                                  (controller, permissionRequest) async {
                                return PermissionResponse(
                                  resources: permissionRequest.resources,
                                  action: PermissionResponseAction.GRANT,
                                );
                              },
                            ),
                    ),
                  ],
                ),

                // Smooth branded launch overlay preventing initial flash
                IgnorePointer(
                  ignoring: !_showSplash,
                  child: AnimatedOpacity(
                    opacity: _showSplash ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: Container(
                      color: AppConfig.backgroundDark,
                      width: double.infinity,
                      height: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 240,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppConfig.primaryRed,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppConfig.primaryRed.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 28,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_banner.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Digital Growth & Web Solutions',
                            style: TextStyle(
                              color: AppConfig.textMuted,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 26),
                          SizedBox(
                            width: 140,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: const LinearProgressIndicator(
                                minHeight: 3,
                                backgroundColor: AppConfig.cardDark,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppConfig.primaryRed,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppConfig.backgroundDark,
              border: Border(
                top: BorderSide(color: AppConfig.borderDark, width: 1),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: activeTab,
              onTap: _onBottomTabTap,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppConfig.backgroundDark,
              selectedItemColor: AppConfig.primaryRed,
              unselectedItemColor: AppConfig.textMuted,
              selectedFontSize: 11.5,
              unselectedFontSize: 11,
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined),
                  activeIcon: Icon(Icons.grid_view_rounded),
                  label: 'Services',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.work_outline_rounded),
                  activeIcon: Icon(Icons.work_rounded),
                  label: 'Projects',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.article_outlined),
                  activeIcon: Icon(Icons.article_rounded),
                  label: 'Blogs',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.support_agent_outlined),
                  activeIcon: Icon(Icons.support_agent_rounded),
                  label: 'Contact',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
