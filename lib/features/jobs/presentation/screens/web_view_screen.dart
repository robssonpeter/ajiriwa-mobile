import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/utils/external_visit.dart';
import '../bloc/bloc.dart';

/// A web page shown inside the app: an employer's application site, or a link from a job advert.
///
/// Back goes back through the pages visited and only leaves the screen from the first page; the
/// close button leaves at once. When the screen was opened to apply for a job, leaving asks
/// whether the person applied (with a way to stay and keep browsing).
class WebViewScreen extends StatefulWidget {
  /// The URL to display
  final String url;

  /// The title to display until the page gives its own
  final String title;

  /// Job ID for the job being applied to
  final int? jobId;

  /// Application ID from the intent recording
  final int? applicationId;

  /// Called when the screen closes, with what was visited. Nothing is sent anywhere unless the
  /// caller does so.
  final void Function(ExternalVisit visit)? onClosed;

  /// Constructor
  const WebViewScreen({
    Key? key,
    required this.url,
    required this.title,
    this.jobId,
    this.applicationId,
    this.onClosed,
  }) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  final ExternalVisit _visit = ExternalVisit();

  int _progress = 0;
  bool _hasError = false;
  String _errorMessage = '';
  bool _canGoBack = false;
  bool _canGoForward = false;
  String _currentUrl = '';
  String? _pageTitle;
  int? _applicationId;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.url;
    _applicationId = widget.applicationId;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            // Mail, phone, maps and the like open in the app made for them.
            if (!opensInApp(request.url)) {
              launchUrl(Uri.parse(request.url), mode: LaunchMode.externalApplication);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onPageStarted: (url) {
            appLogger.d('WebView onPageStarted: $url');
            if (!mounted) return;
            setState(() {
              _hasError = false;
              _errorMessage = '';
              _currentUrl = url;
            });
            _visit.navigatedTo(url);
          },
          onPageFinished: (url) async {
            if (!mounted) return;
            final title = await _controller.getTitle();
            final back = await _controller.canGoBack();
            final forward = await _controller.canGoForward();
            if (!mounted) return;
            setState(() {
              _progress = 100;
              _currentUrl = url;
              _pageTitle = (title == null || title.trim().isEmpty) ? null : title.trim();
              _canGoBack = back;
              _canGoForward = forward;
            });
          },
          onWebResourceError: (error) {
            // Only a failure of the page itself matters; a broken image or tracker does not.
            if (error.isForMainFrame == false || !mounted) return;
            setState(() {
              _hasError = true;
              _errorMessage = error.description;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // If we don't have an applicationId yet, wait for the intent to be recorded.
    if (_applicationId == null && widget.jobId != null) {
      context.read<ApplyBloc>().stream.listen((state) {
        if (state is ApplyExternalIntentRecordedState && state.response.applicationId != null && mounted) {
          setState(() => _applicationId = state.response.applicationId);
        }
      });
    }
  }

  bool get _asksWhetherApplied => widget.jobId != null && _applicationId != null;

  /// Back through the pages first; leave from the first page.
  Future<void> _onBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    await _close();
  }

  /// Leave the screen now (asking first whether the person applied, if that is what this was).
  Future<void> _close() async {
    if (_asksWhetherApplied) {
      final answer = await _askIfApplied();
      if (answer == null || !mounted) return; // keep browsing
      if (answer) {
        context.read<ApplyBloc>().add(ApplyExternalMarkedAsApplied(_applicationId!));
      }
    }
    widget.onClosed?.call(_visit);
    if (mounted) Navigator.of(context).pop();
  }

  String get _host {
    final uri = Uri.tryParse(_currentUrl);
    return uri?.host ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: context.l10n.closeTooltip,
            onPressed: _close,
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_pageTitle ?? widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16)),
              if (_host.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      _currentUrl.startsWith('https') ? Icons.lock_outline : Icons.lock_open_outlined,
                      size: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          bottom: _progress < 100 && !_hasError
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(2),
                  child: LinearProgressIndicator(value: _progress / 100, minHeight: 2),
                )
              : null,
        ),
        body: _hasError ? _errorView(context) : WebViewWidget(controller: _controller),
        bottomNavigationBar: BottomAppBar(
          height: 56,
          padding: EdgeInsets.zero,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: context.l10n.goBackTooltip,
                onPressed: _canGoBack ? _controller.goBack : null,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                tooltip: context.l10n.goForwardTooltip,
                onPressed: _canGoForward ? _controller.goForward : null,
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: context.l10n.reloadTooltip,
                onPressed: _controller.reload,
              ),
              IconButton(
                icon: const Icon(Icons.open_in_browser),
                tooltip: context.l10n.openInBrowser,
                onPressed: () => launchUrl(Uri.parse(_currentUrl), mode: LaunchMode.externalApplication),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              context.l10n.failedToLoadPage,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(_errorMessage, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _errorMessage = '';
                });
                _controller.reload();
              },
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  /// Yes, No, or null to stay on the page.
  Future<bool?> _askIfApplied() {
    return showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.didYouApply),
        content: Text(ctx.l10n.didYouCompleteExternal),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(null), child: Text(ctx.l10n.keepBrowsing)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.l10n.noIDidnt)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.l10n.yesIApplied)),
        ],
      ),
    );
  }
}
