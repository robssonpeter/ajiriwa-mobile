import '../../../../core/error/exceptions.dart';
import '../../domain/utils/cv_colors.dart';
import '../../../../core/platform/screen_security.dart';
import '../../../cv_assistant/presentation/cv_locked_dialog.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../domain/utils/template_thumbnail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:url_launcher/url_launcher.dart';
import 'cv_pdf_preview_screen.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../bloc/bloc.dart';

/// Resume view screen using WebView - displays the user's resume
class ResumeViewScreen extends StatefulWidget {
  /// Shown right after the CV assistant saved a CV: asks the person to pick a design and a colour,
  /// and ends with a Done button (which closes the screen with `true`) instead of Download.
  final bool designMode;

  const ResumeViewScreen({Key? key, this.designMode = false}) : super(key: key);

  @override
  State<ResumeViewScreen> createState() => _ResumeViewScreenState();
}

class _ResumeViewScreenState extends State<ResumeViewScreen> {
  // Single WebView controller (no pagination needed)
  late final WebViewController _webViewController;

  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  int _retryCount = 0;
  static const int _maxRetries = 3;

  // Available CV templates
  List<Map<String, dynamic>> _templates = [];

  // Colours the CV is drawn with now, and which template they belong to
  List<String> _colors = [];

  // Currently selected template
  String _currentTemplateKey = 'material'; // Default template

  // Whether this screen is holding the screenshot protection
  bool _screenHeld = false;

  // Polling for download
  Timer? _downloadPollingTimer;
  int _downloadTries = 0;
  static const int _maxDownloadTries = 12;

  @override
  void initState() {
    super.initState();

    // A CV that is still a locked assistant draft must not be copied by screenshot either, so the
    // screen is protected until the server says this CV can be downloaded.
    ScreenSecurity.hold();
    _screenHeld = true;
    _releaseIfUnlocked();

    // Initialize single WebView controller
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..enableZoom(true)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }

            // CRITICAL: DO NOT inject CSS - backend handles everything
            _markPageBreaks();
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView error: ${error.description}');
            if (mounted) {
              setState(() {
                _hasError = true;
                _errorMessage = 'Error: ${error.description}';
                _isLoading = false;
              });
            }

            if (_retryCount < _maxRetries) {
              _retryCount++;
              _loadResumeUrl();
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      );

    // The CV is a printed page: Android's web view would scale its text by the phone's font-size
    // setting (0.85 on Peter's phone), so lines wrapped differently from the PDF and pages broke
    // in other places. Keep it at the page's own size, as the PDF is.
    final platform = _webViewController.platform;
    if (platform is AndroidWebViewController) {
      platform.setTextZoom(100);
    }

    // Fetch resume data to get templates
    context.read<ResumeBloc>().add(const GetResumeData());

    // Load the resume URL
    _loadResumeUrl();
  }

  /// Check if the device has internet connectivity
  Future<bool> _checkConnectivity() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  Future<void> _loadResumeUrl({String? templateKey, int retryCount = 0}) async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Check internet connectivity first
      final hasConnectivity = await _checkConnectivity();
      if (!hasConnectivity) {
        setState(() {
          _hasError = true;
          _errorMessage = context.l10n.noInternetCheck;
          _isLoading = false;
        });
        return;
      }

      // Get the authentication token
      final apiClient = sl<ApiClient>();
      final token = await apiClient.getToken();

      if (token == null) {
        setState(() {
          _hasError = true;
          _errorMessage = context.l10n.authTokenMissing;
          _isLoading = false;
        });
        return;
      }

      // Set up headers with authentication token
      final headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'text/html',
      };

      // Only name a template when the person has just chosen one. Otherwise the server draws the
      // template saved on the profile; naming 'material' here (the default before the profile's own
      // template had loaded) showed Material whatever was saved.
      final template = templateKey;

      // Update the current template key if a new one is provided
      if (templateKey != null) {
        setState(() {
          _currentTemplateKey = templateKey;
        });
      }

      // CRITICAL: Disable pagination for mobile app
      // The WebView does not go through the app's client, which names the selected profile on every
      // request; without it the server drew the first profile whichever one was selected.
      final candidateId = await apiClient.secureStorage.read(key: ApiClient.candidateIdKey);

      final uri = Uri.parse('${ApiClient.baseUrl}/my-resume/render').replace(
        queryParameters: {
          if (candidateId != null) 'candidate_id': candidateId,
          if (template != null) 'template': template,
          'paginate': '0', // Disable pagination for mobile
          'mobile_app': '1', // Flag to indicate mobile app request
          // 100 = the template's own fit-to-width. 200 doubled it on top of that: only fluid templates
          // (Material) coped, the fixed-page ones were cropped.
          'scale': '100',
        },
      );

      await _webViewController.loadRequest(
        uri,
        headers: headers,
      );
    } catch (e) {
      // Implement retry logic with exponential backoff
      if (retryCount < _maxRetries) {
        final delaySeconds = math.min(
          math.pow(2, retryCount).toInt(),
          10,
        );

        final delay = Duration(seconds: delaySeconds);
        debugPrint('Retrying after $delay (attempt ${retryCount + 1}/$_maxRetries)');

        await Future.delayed(delay);
        return _loadResumeUrl(templateKey: templateKey, retryCount: retryCount + 1);
      }

      // Show specific error messages
      setState(() {
        _hasError = true;

        if (e is SocketException) {
          _errorMessage = context.l10n.resumeNetworkError;
        } else if (e is TimeoutException) {
          _errorMessage = context.l10n.resumeTimeout;
        } else if (e.toString().contains('401')) {
          _errorMessage = context.l10n.sessionExpired;
          sl<ApiClient>().deleteToken();
        } else if (e.toString().contains('403')) {
          _errorMessage = context.l10n.accessDenied;
        } else if (e.toString().contains('404')) {
          _errorMessage = context.l10n.resumeNotFound;
        } else if (e.toString().contains('500')) {
          _errorMessage = context.l10n.serverError;
        } else {
          _errorMessage = 'Error loading resume: ${e.toString()}';
        }

        _isLoading = false;
      });
      debugPrint('Error loading resume URL: $e');
    }
  }

  /// Download the resume as a PDF
  Future<void> _downloadResume() async {
    if (_isLoading) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 2.0,
            ),
            SizedBox(width: 16),
            Text(context.l10n.checkingResumeStatus),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      final hasConnectivity = await _checkConnectivity();
      if (!hasConnectivity) {
        _showErrorSnackBar(context.l10n.noInternetCheck);
        return;
      }

      final apiClient = sl<ApiClient>();
      final token = await apiClient.getToken();

      if (token == null) {
        _showErrorSnackBar(context.l10n.authTokenMissing);
        return;
      }

      // 1. Check if PDF exists via /api/v1/my-resume
      final response = await apiClient.get('/my-resume');

      if (response != null && response['resume_pdf'] != null) {
        final resumePdf = response['resume_pdf'];
        final bool exists = resumePdf['exists'] ?? false;
        final String? downloadUrl = resumePdf['download_url'];

        // A CV the assistant wrote stays locked until a plan is bought.
        if (resumePdf['can_download'] == false) {
          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            showCvLockedDialog(context);
          }
          return;
        }

        if (exists && downloadUrl != null) {
          // PDF is ready, trigger download
          _triggerDownload(downloadUrl, token);
        } else {
          // PDF is not ready, start polling
          _startDownloadPolling(token);
        }
      } else {
        _showErrorSnackBar(context.l10n.couldNotCheckStatus);
      }
    } catch (e) {
      _showErrorSnackBar('Error: ${e.toString()}');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _startDownloadPolling(String token) {
    _downloadTries = 0;
    _downloadPollingTimer?.cancel();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 2.0,
            ),
            SizedBox(width: 16),
            Text(context.l10n.preparingPdf),
          ],
        ),
        duration: Duration(minutes: 1),
      ),
    );

    _downloadPollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      _downloadTries++;
      if (_downloadTries >= _maxDownloadTries) {
        _stopPolling();
        _showErrorSnackBar(context.l10n.pdfTakingLong);
        return;
      }

      try {
        final apiClient = sl<ApiClient>();
        final response = await apiClient.get('/my-resume');

        if (response != null && response['resume_pdf'] != null) {
          final resumePdf = response['resume_pdf'];
          final bool exists = resumePdf['exists'] ?? false;
          final String? downloadUrl = resumePdf['download_url'];

          if (exists && downloadUrl != null) {
            _stopPolling();
            _triggerDownload(downloadUrl, token);
          }
        }
      } catch (e) {
        debugPrint('Polling error: $e');
      }
    });
  }

  void _stopPolling() {
    _downloadPollingTimer?.cancel();
    _downloadPollingTimer = null;
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }
  }

  Future<void> _triggerDownload(String url, String token) async {
    try {
      final uri = Uri.parse(url);
      final downloadUrl = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          'token': token,
        },
      );

      if (await canLaunchUrl(downloadUrl)) {
        await launchUrl(downloadUrl, mode: LaunchMode.externalApplication);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.downloadStarted),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showErrorSnackBar(context.l10n.couldNotStartDownload);
      }
    } catch (e) {
      _showErrorSnackBar('Error starting download: ${e.toString()}');
    }
  }

  void _fetchResumeHtml() {
    _retryCount = 0;
    _loadResumeUrl(templateKey: _currentTemplateKey);
  }

  void _setDefaultTemplates() {
    setState(() {
      _templates = [
        {'key': 'material',   'name': 'Material',   'thumbnail': resolveTemplateThumbnail(null, 'material'),   'owned': true},
        {'key': 'stockholm',  'name': 'Stockholm',  'thumbnail': resolveTemplateThumbnail(null, 'stockholm'),  'owned': true},
        {'key': 'stylish',    'name': 'Stylish',    'thumbnail': resolveTemplateThumbnail(null, 'stylish'),    'owned': true},
        {'key': 'toronto',    'name': 'Toronto',    'thumbnail': resolveTemplateThumbnail(null, 'toronto'),    'owned': true},
        {'key': 'executive',  'name': 'Executive',  'thumbnail': resolveTemplateThumbnail(null, 'executive'),  'owned': true},
        {'key': 'modern',     'name': 'Modern',     'thumbnail': resolveTemplateThumbnail(null, 'modern'),     'owned': true},
        {'key': 'minimalist', 'name': 'Minimalist', 'thumbnail': resolveTemplateThumbnail(null, 'minimalist'), 'owned': true},
        {'key': 'elegant',    'name': 'Elegant',    'thumbnail': resolveTemplateThumbnail(null, 'elegant'),    'owned': true},
        {'key': 'nordic',     'name': 'Nordic',     'thumbnail': resolveTemplateThumbnail(null, 'nordic'),     'owned': true},
        {'key': 'atelier',    'name': 'Atelier',    'thumbnail': resolveTemplateThumbnail(null, 'atelier'),    'owned': true},
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResumeBloc, ResumeState>(
      listener: (context, state) {
        if (state is ResumeDataLoaded) {
          final theme = state.resumeData.theme;
          if (theme['template_slug'] is String) {
            _currentTemplateKey = theme['template_slug'] as String;
          }
          if (theme['colors'] is List) {
            _colors = [for (final c in theme['colors'] as List) if (c is String) c];
          }
          if (state.resumeData.template != null) {
            setState(() {
              _currentTemplateKey = state.resumeData.template['slug'] as String? ??
                  state.resumeData.template['key'] as String? ?? 'material';
            });
          }

          final templatesData = state.resumeData.templates;
          if (templatesData.isNotEmpty) {
            setState(() {
              _templates = templatesData.map<Map<String, dynamic>>((template) {
                final slug = template['slug']?.toString() ?? '';
                return {
                  'key': slug,
                  'name': template['name']?.toString() ?? slug,
                  'thumbnail': resolveTemplateThumbnail(template['thumbnail']?.toString(), slug),
                  'price': template['price'],
                  'currency': template['currency'],
                  'owned': template['owned'] as bool? ?? true,
                  'colors': template['colors'],
                };
              }).toList();
            });
          } else {
            _setDefaultTemplates();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.designMode ? context.l10n.cvaDesignTitle : context.l10n.myResume),
          actions: [
            // The CV as pages of the PDF an employer receives, in the template shown here
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: context.l10n.preview,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  // Until the profile has loaded, the key is only the 'material' default: let the
                  // server use the template saved on the profile
                  builder: (_) => CvPdfPreviewScreen(
                    template: context.read<ResumeBloc>().state is ResumeDataLoaded ? _currentTemplateKey : null,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _fetchResumeHtml,
              tooltip: context.l10n.refresh,
            ),
          ],
        ),
        body: Column(
          children: [
            if (widget.designMode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Text(
                  context.l10n.cvaDesignHint,
                  style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer, fontSize: 13),
                ),
              ),
            Expanded(child: _buildBody()),
          ],
        ),
        bottomNavigationBar: _buildBottomActions(),
      ),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.errorLoadingResume,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchResumeHtml,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.retry),
            ),
          ],
        ),
      );
    }

    // Show WebView with scrollable content
    return Stack(
      children: [
        // WebView takes full screen and scrolls naturally
        WebViewWidget(
          controller: _webViewController,
        ),

        // Loading indicator overlay
        if (_isLoading)
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: _buildResumeSkeleton(),
          ),
      ],
    );
  }

  Widget _buildBottomActions() {
    final themeButton = OutlinedButton.icon(
      onPressed: _showThemeSelectionDialog,
      icon: const Icon(Icons.dashboard_customize_outlined),
      label: Text(context.l10n.changeTheme),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
    );
    final colourButton = OutlinedButton.icon(
      onPressed: _showColorSheet,
      icon: const Icon(Icons.color_lens),
      label: Text(context.l10n.cvColour),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
    );

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: widget.designMode
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [Expanded(child: themeButton), const SizedBox(width: 12), Expanded(child: colourButton)]),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
                    child: Text(context.l10n.cvaDesignDone),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _downloadResume,
                      icon: const Icon(Icons.download),
                      label: Text(context.l10n.download),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Three buttons did not fit: theme and colour share one, which asks which
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showCustomizeSheet,
                      icon: const Icon(Icons.tune),
                      label: Text(context.l10n.customizeCv),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// A4 page height at 96 DPI. The PDF is printed with no page margins, so each PDF page holds
  /// this much of the 794px-wide page the live view shows.
  static const int a4PageHeight = 1123;

  /// Shows the CV as the PDF's pages: one A4 sheet per page on a dark background, "Page 2"... in the
  /// gap. The page ends are worked out as before and each sheet shows exactly its part of the CV.
  /// Drawn on the template's own page element (so it scales with it), only for a CV longer than one
  /// page, and again once late fonts and images have settled the height. Like the PDF, a page ends
  /// above a line of text or a keep-together block that would otherwise be cut, and the next page
  /// starts there.
  void _markPageBreaks() {
    final label = jsonEncode(context.l10n.cvPageLabel(987654).replaceAll('987654', '{n}'));
    final script = '''(function(label, pageHeight) {
      var doc = document.querySelector('.cv-document');
      if (!doc) return;
      // Start again from the page as the server drew it (this runs twice while the page settles).
      if (window.ajSource === undefined) window.ajSource = doc.innerHTML;
      else doc.innerHTML = window.ajSource;
      var stage = doc.parentElement;
      if (stage) stage.style.height = '';

      var box = doc.getBoundingClientRect();
      var scale = (box.width / doc.offsetWidth) || 1;
      var y = function(v) { return (v - box.top) / scale; };

      // What the PDF never splits: blocks marked break-inside: avoid (on screen or only in the print
      // rules) and lines of text. One crossing the page end moves whole to the next page.
      var avoids = function(st) {
        var b = st.breakInside || st.getPropertyValue('break-inside') || '';
        var p = st.pageBreakInside || st.getPropertyValue('page-break-inside') || '';
        return b.indexOf('avoid') === 0 || p === 'avoid';
      };
      var kept = [];
      var walk = function(rules) {
        for (var i = 0; i < rules.length; i++) {
          var r = rules[i];
          if (r.selectorText && r.style) {
            if (avoids(r.style)) {
              try { doc.querySelectorAll(r.selectorText).forEach(function(e) { kept.push(e); }); } catch (e) {}
            }
          } else if (r.cssRules) {
            walk(r.cssRules);
          }
        }
      };
      for (var s = 0; s < document.styleSheets.length; s++) {
        try { walk(document.styleSheets[s].cssRules); } catch (e) {}
      }
      doc.querySelectorAll('*').forEach(function(e) { if (avoids(getComputedStyle(e))) kept.push(e); });
      var spans = [];
      kept.forEach(function(e) {
        var r = e.getBoundingClientRect();
        if (r.height > 0) spans.push([y(r.top), y(r.bottom)]);
      });
      var walker = document.createTreeWalker(doc, NodeFilter.SHOW_TEXT);
      var range = document.createRange();
      while (walker.nextNode()) {
        var t = walker.currentNode;
        if (!t.textContent.trim()) continue;
        range.selectNodeContents(t);
        var rects = range.getClientRects();
        for (var j = 0; j < rects.length; j++) {
          if (rects[j].height > 0) spans.push([y(rects[j].top), y(rects[j].bottom)]);
        }
      }

      var height = doc.scrollHeight;
      var bounds = [0];
      var start = 0;
      while (start + pageHeight < height - 40 && bounds.length < 50) {
        var cut = start + pageHeight;
        // Move the end up above anything that would be split, until nothing is (a block taller than a
        // page cannot move and is split, as in the PDF).
        for (var pass = 0; pass < 20; pass++) {
          var moved = false;
          spans.forEach(function(sp) {
            if (sp[0] > start + 1 && sp[0] < cut && sp[1] > cut + 0.5 && sp[1] - sp[0] < pageHeight) {
              cut = sp[0];
              moved = true;
            }
          });
          if (!moved) break;
        }
        if (cut <= start + 1) cut = start + pageHeight;
        bounds.push(cut);
        start = cut;
      }
      if (bounds.length < 2) return; // one page: shown as drawn
      bounds.push(height);

      // One A4 sheet per PDF page, each showing exactly that page's part of the CV, on a dark desk.
      var desk = '#2b2e30';
      document.documentElement.style.background = desk;
      document.body.style.background = desk;
      if (stage) stage.style.background = desk;
      var source = window.ajSource;
      doc.innerHTML = '';
      doc.style.background = 'transparent';
      for (var i = 0; i + 1 < bounds.length; i++) {
        var top = bounds[i];
        var bottom = bounds[i + 1];
        if (i > 0) {
          var gap = document.createElement('div');
          gap.textContent = label.replace('{n}', i + 1);
          gap.style.cssText = 'height:56px;line-height:56px;text-align:center;color:#c9cdd1;' +
            'font:600 22px/56px sans-serif;background:' + desk;
          doc.appendChild(gap);
        }
        var sheet = document.createElement('div');
        sheet.style.cssText = 'position:relative;width:794px;height:' + Math.max(pageHeight, bottom - top) +
          'px;background:#fff;overflow:hidden';
        var view = document.createElement('div');
        view.style.cssText = 'position:absolute;left:0;top:0;width:794px;height:' + (bottom - top) + 'px;overflow:hidden';
        var content = document.createElement('div');
        content.innerHTML = source;
        content.style.cssText = 'position:absolute;left:0;top:' + (-top) + 'px;width:794px';
        view.appendChild(content);
        sheet.appendChild(view);
        doc.appendChild(sheet);
      }
      // The scale leaves the unscaled height scrollable below the last page: trim it.
      if (stage) {
        stage.style.height = Math.ceil(doc.offsetHeight * scale + 16) + 'px';
        stage.style.overflow = 'hidden';
      }
    })($label, $a4PageHeight);''';
    for (final delay in const [Duration(milliseconds: 300), Duration(milliseconds: 1500)]) {
      Future.delayed(delay, () {
        if (mounted) _webViewController.runJavaScript(script).catchError((_) {});
      });
    }
  }

  /// Customize: change the template or the colours.
  Future<void> _showCustomizeSheet() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.dashboard_customize_outlined),
              title: Text(context.l10n.changeTheme),
              onTap: () => Navigator.pop(sheetContext, 'theme'),
            ),
            ListTile(
              leading: const Icon(Icons.color_lens),
              title: Text(context.l10n.cvColour),
              onTap: () => Navigator.pop(sheetContext, 'colour'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'theme') _showThemeSelectionDialog();
    if (choice == 'colour') _showColorSheet();
  }

  /// Picks a template. One the person owns (or that is free) is saved as the CV's template, so the
  /// downloaded PDF matches; a paid one they do not own is only previewed.
  Future<void> _chooseTemplate(Map<String, dynamic> template) async {
    final key = template['key'] as String;
    final owned = template['owned'] as bool? ?? true;
    if (owned) {
      await _saveTheme(templateKey: key);
    }
    if (mounted) await _loadResumeUrl(templateKey: key);
  }

  /// Saves the template and/or colours on the profile; the CV is drawn from what is saved.
  Future<void> _saveTheme({String? templateKey, List<String>? colors}) async {
    try {
      final response = await sl<ApiClient>().post('/my-resume/theme', data: {
        if (templateKey != null) 'template_slug': templateKey,
        if (colors != null) 'colors': colors,
      });
      final theme = response is Map ? response['theme'] : null;
      if (theme is Map && theme['colors'] is List && mounted) {
        setState(() => _colors = [for (final c in theme['colors'] as List) if (c is String) c]);
      }
    } catch (e) {
      debugPrint('Could not save the CV theme: ${e is ServerException ? e.message : e}');
      if (mounted) _showErrorSnackBar(context.l10n.cvThemeSaveFailed);
    }
  }

  Map<String, dynamic>? get _currentTemplate {
    for (final t in _templates) {
      if (t['key'] == _currentTemplateKey) return t;
    }
    return null;
  }

  void _showColorSheet() {
    final choices = cvColorChoices(palette: (_currentTemplate?['colors'] as List?) ?? const [], current: _colors);
    final selected = _colors.isNotEmpty ? _colors.first.toLowerCase() : null;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.cvColour, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final hex in choices)
                    GestureDetector(
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await _saveTheme(colors: [hex]);
                        if (mounted) await _loadResumeUrl(templateKey: _currentTemplateKey);
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colorFromHex(hex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: hex == selected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: hex == selected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumeSkeleton() {
    return Shimmer.fromColors(
      baseColor: Theme.of(context).colorScheme.outlineVariant,
      highlightColor: Theme.of(context).colorScheme.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(width: 80, height: 80, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, shape: BoxShape.circle)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 200, height: 24, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(4))),
                      const SizedBox(height: 8),
                      Container(width: 150, height: 16, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(4))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Contact info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(3, (index) => Container(width: 100, height: 12, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(4)))),
            ),
            const SizedBox(height: 40),
            // Sections
            ...List.generate(3, (index) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 120, height: 20, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 16),
                Container(width: double.infinity, height: 80, decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(8))),
                const SizedBox(height: 32),
              ],
            )),
          ],
        ),
      ),
    );
  }

  void _showThemeSelectionDialog() {
    final primary = Theme.of(context).colorScheme.primary;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 4),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.color_lens_outlined, color: primary, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.chooseCvTheme,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      context.l10n.themesCount(_templates.length),
                      style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.55,
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _templates.length,
                  itemBuilder: (ctx2, index) {
                    final template = _templates[index];
                    final isSelected = template['key'] == _currentTemplateKey;
                    final thumbUrl = template['thumbnail']?.toString() ?? '';
                    final isOwned = template['owned'] as bool? ?? true;

                    return GestureDetector(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _chooseTemplate(template);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? primary.withOpacity(0.05) : Theme.of(ctx2).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? primary : Theme.of(context).colorScheme.outlineVariant,
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(isSelected ? 0.08 : 0.04),
                              blurRadius: isSelected ? 10 : 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Thumbnail image
                                    thumbUrl.isNotEmpty
                                        ? Image.network(
                                            thumbUrl,
                                            fit: BoxFit.cover,
                                            loadingBuilder: (ctx3, child, progress) {
                                              if (progress == null) return child;
                                              return Container(
                                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                                child: Center(
                                                  child: CircularProgressIndicator(
                                                    value: progress.expectedTotalBytes != null
                                                        ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                                        : null,
                                                    strokeWidth: 2,
                                                    color: primary,
                                                  ),
                                                ),
                                              );
                                            },
                                            errorBuilder: (_, __, ___) => _buildThumbPlaceholder(primary),
                                          )
                                        : _buildThumbPlaceholder(primary),
                                    // Lock overlay for unowned templates
                                    if (!isOwned)
                                      Container(
                                        color: Colors.black.withOpacity(0.35),
                                        child: const Center(
                                          child: Icon(Icons.lock_outline, color: Colors.white, size: 28),
                                        ),
                                      ),
                                    // Selected checkmark
                                    if (isSelected)
                                      Positioned(
                                        top: 8, right: 8,
                                        child: Container(
                                          width: 24, height: 24,
                                          decoration: BoxDecoration(
                                            color: primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.check, color: Colors.white, size: 14),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      template['name'] as String? ?? '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        color: isSelected ? primary : null,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (!isOwned)
                                    Icon(Icons.lock_outline, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThumbPlaceholder(Color primary) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 36, color: primary.withOpacity(0.3)),
          const SizedBox(height: 4),
          Text(context.l10n.preview, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  /// Lifts the protection once the server confirms the CV is unlocked. If it cannot be checked, the
  /// screen stays protected.
  Future<void> _releaseIfUnlocked() async {
    try {
      final response = await sl<ApiClient>().get('/my-resume');
      final pdf = response is Map ? response['resume_pdf'] : null;
      if (pdf is Map && pdf['can_download'] == true) _releaseScreen();
    } catch (_) {
      // stay protected
    }
  }

  void _releaseScreen() {
    if (_screenHeld) {
      _screenHeld = false;
      ScreenSecurity.release();
    }
  }

  @override
  void dispose() {
    _downloadPollingTimer?.cancel();
    _releaseScreen();
    super.dispose();
  }
}
