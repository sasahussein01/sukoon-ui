// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// المتصفح الداخلي — شاشة webview_flutter بشريط جزيرة سكون العائم:
// قفل HTTPS، اسم المضيف، تقدّم التحميل، رجوع/تحديث/إغلاق.
// In-app browser — a webview_flutter screen with a floating Sukoon
// island bar: HTTPS lock, host, load progress, back/reload/close.
// `enableWebView: false` renders a calm offline placeholder (tests,
// previews, unsupported platforms) instead of a platform view.

import 'package:sukoon_ui/sukoon_ui.dart';
import 'package:webview_flutter/webview_flutter.dart' as web;

import '../common/guarded.dart';
import 'device.dart';

/// تطبيع ما يكتبه المستخدم إلى URL صالح بنقاء: نطاق بلا مخطط يصبح
/// https، ونص حرّ يصبح بحثًا. يعيد null لمدخل فارغ.
/// Pure URL normalization: bare domains gain https, free text becomes
/// a search. Null for empty input. Unit-testable.
Uri? sukoonNormalizeUrl(String input) {
  final String text = input.trim();
  if (text.isEmpty) return null;
  final Uri? parsed = Uri.tryParse(text);
  if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
    return parsed;
  }
  final bool looksLikeDomain =
      !text.contains(' ') && text.contains('.') && !text.startsWith('.');
  if (looksLikeDomain) {
    return Uri.parse('https://$text');
  }
  return Uri.https('duckduckgo.com', '/', <String, String>{'q': text});
}

/// هل الرابط آمن (HTTPS)؟
bool sukoonIsSecureUrl(Uri? url) => url?.scheme == 'https';

/// شاشة متصفح سكون الداخلية.
/// The Sukoon in-app browser screen.
class SukoonBrowserScreen extends StatefulWidget {
  const SukoonBrowserScreen({
    super.key,
    required this.initialUrl,
    this.titleAr,
    this.enableWebView = true,
    this.javaScriptEnabled = true,
    this.onClose,
  });

  final String initialUrl;
  final String? titleAr;

  /// عطّله للاختبارات/المعاينة/المنصات غير المدعومة.
  final bool enableWebView;
  final bool javaScriptEnabled;
  final VoidCallback? onClose;

  @override
  State<SukoonBrowserScreen> createState() => _SukoonBrowserScreenState();
}

class _SukoonBrowserScreenState extends State<SukoonBrowserScreen> {
  web.WebViewController? _controller;
  Uri? _currentUrl;
  String? _pageTitle;
  int _progress = 0;
  bool _canGoBack = false;
  bool _failed = false;
  final TextEditingController _address = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentUrl = sukoonNormalizeUrl(widget.initialUrl);
    _address.text = _currentUrl?.toString() ?? widget.initialUrl;
    if (widget.enableWebView && _currentUrl != null) {
      _initWebView(_currentUrl!);
    }
  }

  void _initWebView(Uri url) {
    try {
      final web.WebViewController controller = web.WebViewController()
        ..setJavaScriptMode(
          widget.javaScriptEnabled
              ? web.JavaScriptMode.unrestricted
              : web.JavaScriptMode.disabled,
        )
        ..setNavigationDelegate(
          web.NavigationDelegate(
            onProgress: (int progress) {
              if (mounted) setState(() => _progress = progress);
            },
            onPageStarted: (String started) {
              if (mounted) {
                setState(() {
                  _currentUrl = Uri.tryParse(started) ?? _currentUrl;
                  _address.text = started;
                  _failed = false;
                });
              }
            },
            onPageFinished: (String finished) async {
              final String? title = await _controller?.getTitle();
              final bool canGoBack = await _controller?.canGoBack() ?? false;
              if (mounted) {
                setState(() {
                  _progress = 100;
                  _pageTitle = title;
                  _canGoBack = canGoBack;
                });
              }
            },
            onWebResourceError: (web.WebResourceError error) {
              if (mounted && error.isForMainFrame != false) {
                setState(() => _failed = true);
              }
            },
          ),
        )
        ..loadRequest(url);
      _controller = controller;
    } catch (_) {
      // منصة بلا WebView: نعرض البديل الهادئ بدل الانهيار.
      _controller = null;
      _failed = true;
    }
  }

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _go(String input) {
    final Uri? url = sukoonNormalizeUrl(input);
    if (url == null) return;
    setState(() {
      _currentUrl = url;
      _address.text = url.toString();
      _failed = false;
    });
    _controller?.loadRequest(url);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool secure = sukoonIsSecureUrl(_currentUrl);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              // شريط جزيرة سكون العائم.
              Container(
                margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  border: Border.all(color: scheme.outlineVariant),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: scheme.shadow.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: 'إغلاق',
                      icon: const Icon(Icons.close_rounded),
                      onPressed:
                          widget.onClose ??
                          () => Navigator.of(context).maybePop(),
                    ),
                    IconButton(
                      tooltip: 'رجوع',
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: _canGoBack
                          ? () => _controller?.goBack()
                          : null,
                    ),
                    Icon(
                      secure ? Icons.lock_rounded : Icons.lock_open_rounded,
                      size: 16,
                      color: secure ? scheme.primary : scheme.error,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _address,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.go,
                        onSubmitted: _go,
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'ابحث أو اكتب عنوانًا…',
                          hintStyle: theme.textTheme.bodyMedium,
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'تحديث',
                      icon: const Icon(Icons.refresh_rounded),
                      onPressed: () => _controller?.reload(),
                    ),
                    IconButton(
                      tooltip: 'فتح خارجيًا',
                      icon: const Icon(Icons.open_in_new_rounded),
                      onPressed: _currentUrl == null
                          ? null
                          : () => SukoonLinks.open(_currentUrl.toString()),
                    ),
                  ],
                ),
              ),
              if (_progress > 0 && _progress < 100)
                LinearProgressIndicator(value: _progress / 100),
              if (widget.titleAr != null || _pageTitle != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      widget.titleAr ?? _pageTitle!,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              Expanded(child: _body(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_controller != null && !_failed) {
      return web.WebViewWidget(controller: _controller!);
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              _failed ? Icons.cloud_off_rounded : Icons.language_rounded,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              _failed
                  ? 'تعذّر تحميل الصفحة الآن'
                  : 'معاينة المتصفح (بدون WebView)',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _currentUrl?.toString() ?? widget.initialUrl,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            const SukoonPlusStatusChip(status: SukoonPlusStatus.mockReady),
          ],
        ),
      ),
    );
  }
}

/// فتح رابط داخل متصفح سكون (أو خارجيًا إن تعذّر).
/// Opens a URL in the Sukoon browser sheet.
Future<void> sukoonOpenBrowser(
  BuildContext context,
  String url, {
  String? titleAr,
}) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (BuildContext context) =>
          SukoonBrowserScreen(initialUrl: url, titleAr: titleAr),
    ),
  );
}
