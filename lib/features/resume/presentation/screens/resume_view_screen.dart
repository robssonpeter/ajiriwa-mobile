import '../../../../core/error/exceptions.dart';
import '../../domain/utils/cv_colors.dart';
import '../../../../core/platform/screen_security.dart';
import '../../../cv_assistant/presentation/cv_locked_dialog.dart';
import '../../../payments/presentation/upgrade_access.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/l10n/locale_controller.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../domain/utils/template_thumbnail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'cv_pdf_preview_screen.dart';
import '../../data/cv_pdf_download.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/network/api_client.dart';
import '../bloc/bloc.dart';
import '../../../../core/widgets/app_loader.dart';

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
  // Two web views, so a new template is drawn out of sight behind the CV on screen and swapped in
  // only once its layout is final: the person never sees a half-drawn page or a blank one.
  late final List<WebViewController> _controllers;

  /// The web view on screen.
  int _front = 0;

  /// The web view loading (the same as [_front] until a page has been shown).
  int _loading = 0;

  /// A page has been shown at least once: later loads go to the hidden web view.
  bool _hasShownPage = false;

  WebViewController get _webViewController => _controllers[_loading];

  /// Each web view's opacity: the new CV fades in over the old one instead of popping in.
  final List<double> _opacity = [1, 1];
  Duration _fadeDuration = Duration.zero;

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
  /// Download in progress: the button shows a spinner.
  bool _downloading = false;

  /// The CV is a locked assistant draft (null until the server has said). Drives the preview bar.
  bool? _cvLocked;

  /// The CV is being redrawn in another template: dim it instead of the full skeleton.
  bool _switchingTemplate = false;

  /// Safety net: if the page never reports that its layout is final, show it anyway after a while.
  Timer? _revealTimer;

  /// The page has finished laying itself out (fonts, images, A4 sheets): safe to show.
  void _revealCv() {
    _revealTimer?.cancel();
    if (!mounted || !_isLoading) return;
    final swapping = _hasShownPage && _loading != _front;
    setState(() {
      _isLoading = false;
      _front = _loading;
      _hasShownPage = true;
      if (swapping) {
        // On top, but transparent for one frame...
        _fadeDuration = Duration.zero;
        _opacity[_front] = 0;
      }
    });
    if (swapping) {
      // ...then it fades in over the old CV, still there underneath
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _fadeDuration = const Duration(milliseconds: 320);
          _opacity[_front] = 1;
        });
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // A CV that is still a locked assistant draft must not be copied by screenshot either, so the
    // screen is protected until the server says this CV can be downloaded.
    ScreenSecurity.hold();
    _screenHeld = true;
    _releaseIfUnlocked();

    _controllers = [_createController(0), _createController(1)];

    // Fetch resume data to get templates
    context.read<ResumeBloc>().add(const GetResumeData());

    // Load the resume URL
    _loadResumeUrl();
  }

  /// One of the two web views. Its events only count while it is the one loading.
  WebViewController _createController(int index) {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..enableZoom(true)
      // The page tells us when its layout is final; until then the CV stays covered.
      ..addJavaScriptChannel('AjReady', onMessageReceived: (_) {
        if (index == _loading) _revealCv();
      })
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (index != _loading) return;
            _revealTimer?.cancel();
            if (mounted) {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (String url) {
            if (index != _loading) return;
            // Not revealed yet: the page is still being laid out as A4 sheets (fonts and images
            // arrive late), and showing it now flashed the plain layout before the final one.
            // _markPageBreaks reports back through AjReady; the timer is only a safety net.
            _revealTimer?.cancel();
            _revealTimer = Timer(const Duration(milliseconds: 4500), _revealCv);

            // CRITICAL: DO NOT inject CSS - backend handles everything
            _markPageBreaks();
          },
          onWebResourceError: (WebResourceError error) {
            if (index != _loading) return;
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
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setTextZoom(100);
    }
    return controller;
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

  Future<void> _loadResumeUrl({String? templateKey, int retryCount = 0, bool checkConnectivity = true}) async {
    // The CV on screen stays there; the new one is drawn in the other web view.
    if (_hasShownPage && !_hasError) _loading = 1 - _front;
    setState(() {
      // The tick moves to the tapped template straight away, before anything is fetched
      if (templateKey != null) _currentTemplateKey = templateKey;
      _switchingTemplate = !checkConnectivity;
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Check internet connectivity first
      // Not when switching template: the CV just loaded, and the lookup slowed every switch down.
      final hasConnectivity = !checkConnectivity || await _checkConnectivity();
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

  /// Downloads the CV's PDF inside the app (signed in) and offers to save it on the phone. Opening
  /// the link in the browser landed on the website's sign-in page.
  Future<void> _downloadResume() async {
    if (_isLoading || _downloading) return;
    setState(() => _downloading = true);
    try {
      final api = sl<ApiClient>();
      final info = await api.get('/my-resume');
      final pdf = info is Map ? info['resume_pdf'] : null;
      if (!mounted) return;
      if (pdf is! Map) {
        _showErrorSnackBar(context.l10n.couldNotCheckStatus);
        return;
      }
      // A CV the assistant wrote stays locked until a plan is bought.
      if (pdf['can_download'] == false) {
        showCvLockedDialog(context);
        return;
      }
      final url = pdf['download_url']?.toString();
      if (url == null || url.isEmpty) {
        _showErrorSnackBar(context.l10n.couldNotStartDownload);
        return;
      }

      final file = await fetchCvPdf(api, url);
      if (!mounted) return;
      if (file == null) {
        _showErrorSnackBar(context.l10n.pdfTakingLong);
        return;
      }
      final saved = await FilePicker.platform.saveFile(
        dialogTitle: context.l10n.download,
        fileName: file.name,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: file.bytes,
      );
      if (saved != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.cvSavedToPhone), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      debugPrint('CV download failed: $e');
      if (mounted) _showErrorSnackBar(context.l10n.couldNotStartDownload);
    } finally {
      if (mounted) setState(() => _downloading = false);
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
              icon: Badge(
                isLabelVisible: _cvLocked == true,
                backgroundColor: Theme.of(context).colorScheme.inverseSurface,
                label: Icon(Icons.lock, size: 10, color: Theme.of(context).colorScheme.onInverseSurface),
                child: const Icon(Icons.picture_as_pdf_outlined),
              ),
              tooltip: context.l10n.preview,
              // A locked CV: the PDF is what unlocking gives, so say so instead
              onPressed: _cvLocked == true ? () => showCvLockedDialog(context) : () => Navigator.of(context).push(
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
            if (widget.designMode) _buildTemplateStrip(),
            if (widget.designMode) _buildPreviewBar(),
            Expanded(
              child: widget.designMode
                  // The CV as a page on the screen's background
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: ClipRRect(borderRadius: BorderRadius.circular(10), child: _buildBody()),
                    )
                  : _buildBody(),
            ),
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
        // The one on screen on top, the other underneath (keys keep each web view alive as they
        // change places)
        // Both are always laid out at full size, so the hidden one draws the page at the real width
        for (final i in [1 - _front, _front])
          KeyedSubtree(
            key: ValueKey('cv-webview-$i'),
            child: AnimatedOpacity(
              opacity: _opacity[i],
              duration: _fadeDuration,
              curve: Curves.easeOut,
              child: WebViewWidget(controller: _controllers[i]),
            ),
          ),

        // The skeleton over it fades away once the CV has drawn.
        // Another template on its way: the old CV fades behind a plain cover, and the new one is only
        // revealed once its layout is final (a 40% dim let the half-drawn page show through).
        IgnorePointer(
          child: AnimatedOpacity(
            // Only before any CV has been shown: afterwards the old CV stays until the new one is ready
            opacity: _isLoading && _switchingTemplate && !_hasShownPage ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              alignment: Alignment.center,
              child: const AppLoader.inline(),
            ),
          ),
        ),
        IgnorePointer(
          ignoring: !(_isLoading && !_switchingTemplate),
          child: AnimatedOpacity(
            opacity: _isLoading && !_switchingTemplate ? 1 : 0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            // Stops the shimmer once it is hidden.
            child: TickerMode(
              enabled: _isLoading && !_switchingTemplate,
              child: Container(
                color: Theme.of(context).colorScheme.surface,
                child: _buildResumeSkeleton(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: widget.designMode ? const EdgeInsets.fromLTRB(16, 12, 16, 12) : const EdgeInsets.all(16.0),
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
            ? _buildDesignActions()
            : Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _downloading ? null : _downloadResume,
                      icon: _downloading
                          ? const AppLoader.inline()
                          : const Icon(Icons.download),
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

      // Lay the page out exactly as the PDF is printed: the template's print-only rules (Executive
      // prints at 11pt, not 16px) and its PDF-mode rules, then the fit-to-screen scale back on top.
      if (!document.getElementById('aj-print-layout')) {
        var printCss = [];
        var collectPrint = function(rules, inPrint) {
          for (var i = 0; i < rules.length; i++) {
            var r = rules[i];
            if (r.type === CSSRule.MEDIA_RULE) {
              collectPrint(r.cssRules, inPrint || r.media.mediaText.indexOf('print') >= 0);
            } else if (inPrint && r.cssText) {
              printCss.push(r.cssText);
            }
          }
        };
        for (var ps = 0; ps < document.styleSheets.length; ps++) {
          try { collectPrint(document.styleSheets[ps].cssRules, false); } catch (e) {}
        }
        document.body.classList.add('pdf-mode');
        var printStyle = document.createElement('style');
        printStyle.id = 'aj-print-layout';
        printStyle.textContent = printCss.join(' ') +
          // More specific than the templates' .pdf-mode rules, which turn the scale off.
          ' html body.pdf-mode .cv-stage{width:100%!important;max-width:100vw!important;margin:0!important;padding:0!important;' +
          'display:flex!important;justify-content:center!important;overflow-x:hidden!important}' +
          ' html body.pdf-mode .cv-stage .cv-document{flex:0 0 auto!important;width:794px!important;max-width:none!important;' +
          'transform:scale(' + (window.innerWidth / 794) + ')!important;transform-origin:top center!important}';
        document.head.appendChild(printStyle);
      }

      var box = doc.getBoundingClientRect();
      var scale = (box.width / doc.offsetWidth) || 1;
      var y = function(v) { return (v - box.top) / scale; };
      var x = function(v) { return (v - box.left) / scale; };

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
      // Table rows are never split either (Material's skills): the whole row, padding included, moves.
      doc.querySelectorAll('*').forEach(function(e) {
        var st = getComputedStyle(e);
        if (avoids(st) || st.display === 'table-row') kept.push(e);
      });
      var spans = [];
      var addSpan = function(r) {
        if (r.height > 0) spans.push({ t: y(r.top), b: y(r.bottom), l: x(r.left), r: x(r.right) });
      };
      kept.forEach(function(e) { addSpan(e.getBoundingClientRect()); });
      var walker = document.createTreeWalker(doc, NodeFilter.SHOW_TEXT);
      var range = document.createRange();
      while (walker.nextNode()) {
        var t = walker.currentNode;
        if (!t.textContent.trim()) continue;
        range.selectNodeContents(t);
        var rects = range.getClientRects();
        for (var j = 0; j < rects.length; j++) addSpan(rects[j]);
      }

      // The page end at or above [end] that cuts none of [list] (a block taller than a page cannot
      // move and is split, as in the PDF).
      var breakAt = function(start, end, list) {
        var cut = end;
        for (var pass = 0; pass < 20; pass++) {
          var moved = false;
          list.forEach(function(sp) {
            if (sp.t > start + 1 && sp.t < cut && sp.b > cut + 0.5 && sp.b - sp.t < pageHeight) {
              cut = sp.t;
              moved = true;
            }
          });
          if (!moved) break;
        }
        return cut <= start + 1 ? end : cut;
      };

      var height = doc.scrollHeight;
      if (height <= pageHeight + 40) return; // one page: shown as drawn

      // Columns side by side (a sidebar next to the main text): when printing, each column breaks
      // on its own, so one column moving a block to the next page does not move the other.
      var row = null;
      doc.querySelectorAll('*').forEach(function(e) {
        var st = getComputedStyle(e);
        var isRow = (st.display.indexOf('flex') >= 0 && st.flexDirection.indexOf('row') === 0) ||
          st.display.indexOf('grid') >= 0 || st.display === 'table-row';
        if (!isRow) return;
        var kids = Array.prototype.filter.call(e.children, function(k) {
          var r = k.getBoundingClientRect();
          return r.width > 0 && r.height > 0;
        });
        if (kids.length < 2) return;
        for (var i = 1; i < kids.length; i++) {
          if (kids[i].getBoundingClientRect().left <= kids[i - 1].getBoundingClientRect().left + 5) return;
        }
        var r = e.getBoundingClientRect();
        var h = r.height / scale;
        if (h > pageHeight && (!row || h > row.h)) row = { el: e, h: h, kids: kids, top: y(r.top), bottom: y(r.bottom) };
      });
      // Only when the columns are the page: content above them must fit page 1, none below them.
      if (row && (row.top > pageHeight - 200 || row.bottom < height - 30)) row = null;

      var sheets = [];
      if (row) {
        var cols = row.kids.map(function(k) {
          var r = k.getBoundingClientRect();
          var st = getComputedStyle(k);
          var c = { l: x(r.left), r: x(r.right), color: st.backgroundColor, image: st.backgroundImage, pages: [] };
          var inside = spans.filter(function(sp) { return sp.l >= c.l - 1 && sp.r <= c.r + 1 && sp.t >= row.top - 1; });
          var end = inside.reduce(function(m, sp) { return Math.max(m, sp.b); }, row.top);
          var start = row.top;
          while (c.pages.length < 50) {
            var limit = c.pages.length === 0 ? pageHeight : start + pageHeight;
            if (end <= limit) { c.pages.push([start, end]); break; }
            var cut = breakAt(start, limit, inside);
            c.pages.push([start, cut]);
            start = cut;
          }
          return c;
        });
        var total = cols.reduce(function(m, c) { return Math.max(m, c.pages.length); }, 1);
        if (total < 2) return;
        for (var k = 0; k < total; k++) {
          var parts = [];
          if (k === 0 && row.top > 0) parts.push({ l: 0, w: 794, from: 0, to: row.top, at: 0 });
          var reach = 0;
          cols.forEach(function(c) {
            var p = c.pages[k];
            if (p) reach = Math.max(reach, (k === 0 ? p[0] : 0) + (p[1] - p[0]));
          });
          var fills = [];
          cols.forEach(function(c) {
            var top = k === 0 ? row.top : 0;
            // A column's colour runs to the page bottom, and on the last page to where the columns end.
            var bottom = k < total - 1 ? pageHeight : Math.max(reach, top);
            fills.push({ l: c.l, w: c.r - c.l, t: top, h: bottom - top, color: c.color, image: c.image });
            var p = c.pages[k];
            if (p) parts.push({ l: c.l, w: c.r - c.l, from: p[0], to: p[1], at: k === 0 ? p[0] : 0 });
          });
          sheets.push({ parts: parts, fills: fills });
        }
      } else {
        // One break across the whole page.
        var bounds = [0];
        var begin = 0;
        while (begin + pageHeight < height - 40 && bounds.length < 50) {
          var cutAll = breakAt(begin, begin + pageHeight, spans);
          bounds.push(cutAll);
          begin = cutAll;
        }
        bounds.push(height);
        // Coloured blocks that run on past a page end keep their colour to the sheet bottom.
        var painted = [];
        doc.querySelectorAll('*').forEach(function(e) {
          var st = getComputedStyle(e);
          var image = st.backgroundImage;
          var color = st.backgroundColor;
          if (!((image && image !== 'none') || (color && color !== 'transparent' && color !== 'rgba(0, 0, 0, 0)'))) return;
          var r = e.getBoundingClientRect();
          if (r.height <= 0 || r.width <= 0) return;
          var depth = 0;
          for (var a = e; a && a !== doc; a = a.parentElement) depth++;
          painted.push({ top: y(r.top), bottom: y(r.bottom), l: x(r.left), w: r.width / scale, color: color, image: image, depth: depth });
        });
        painted.sort(function(a, b) { return a.depth - b.depth; });
        for (var i = 0; i + 1 < bounds.length; i++) {
          var from = bounds[i];
          var to = bounds[i + 1];
          var fillsHere = [];
          if (i + 2 < bounds.length) {
            painted.forEach(function(f) {
              if (f.top < to - 0.5 && f.bottom > to + 0.5) {
                fillsHere.push({ l: f.l, w: f.w, t: to - from, h: pageHeight - (to - from), color: f.color, image: f.image });
              }
            });
          }
          sheets.push({ parts: [{ l: 0, w: 794, from: from, to: to, at: 0 }], fills: fillsHere });
        }
      }

      // One A4 sheet per PDF page on a dark desk, each showing exactly its part of the CV.
      var desk = '#2b2e30';
      document.documentElement.style.background = desk;
      document.body.style.background = desk;
      if (stage) stage.style.background = desk;
      var source = window.ajSource;
      doc.innerHTML = '';
      doc.style.background = 'transparent';
      sheets.forEach(function(sheetPlan, n) {
        if (n > 0) {
          var gap = document.createElement('div');
          gap.textContent = label.replace('{n}', n + 1);
          gap.style.cssText = 'height:56px;line-height:56px;text-align:center;color:#c9cdd1;' +
            'font:600 22px/56px sans-serif;background:' + desk;
          doc.appendChild(gap);
        }
        var sheet = document.createElement('div');
        sheet.style.cssText = 'position:relative;width:794px;height:' + pageHeight + 'px;background:#fff;overflow:hidden';
        sheetPlan.fills.forEach(function(f) {
          var fill = document.createElement('div');
          fill.style.cssText = 'position:absolute;left:' + f.l + 'px;width:' + f.w + 'px;top:' + f.t + 'px;height:' + Math.max(0, f.h) + 'px';
          fill.style.backgroundColor = f.color;
          if (f.image && f.image !== 'none') fill.style.backgroundImage = f.image;
          sheet.appendChild(fill);
        });
        sheetPlan.parts.forEach(function(p) {
          var view = document.createElement('div');
          view.style.cssText = 'position:absolute;overflow:hidden;left:' + p.l + 'px;width:' + p.w + 'px;top:' + p.at +
            'px;height:' + (p.to - p.from) + 'px';
          var content = document.createElement('div');
          content.innerHTML = source;
          content.style.cssText = 'position:absolute;width:794px;left:' + (-p.l) + 'px;top:' + (-p.from) + 'px';
          view.appendChild(content);
          sheet.appendChild(view);
        });
        doc.appendChild(sheet);
      });
      // The scale leaves the unscaled height scrollable below the last page: trim it.
      if (stage) {
        stage.style.height = Math.ceil(doc.offsetHeight * scale + 16) + 'px';
        stage.style.overflow = 'hidden';
      }
    })($label, $a4PageHeight);''';
    // One pass, once the page has settled: fonts and images loaded and two frames drawn. It used to
    // run at 300ms and again at 1500ms, redrawing the CV in front of the person each time. Whatever
    // happens (even an error) the page then reports back so the CV is shown.
    final settled = '''(async function() {
      try {
        var wait = function(ms) { return new Promise(function(r) { setTimeout(r, ms); }); };
        var pending = Array.prototype.slice.call(document.images).map(function(img) {
          return img.complete ? 0 : new Promise(function(r) {
            img.addEventListener('load', r);
            img.addEventListener('error', r);
          });
        });
        if (document.fonts && document.fonts.ready) pending.push(document.fonts.ready);
        await Promise.race([Promise.all(pending), wait(2500)]);
        await wait(120);
        await new Promise(function(r) { requestAnimationFrame(function() { requestAnimationFrame(r); }); });
        $script
        await new Promise(function(r) { requestAnimationFrame(function() { requestAnimationFrame(r); }); });
      } catch (e) {}
      AjReady.postMessage('ready');
    })();''';
    _webViewController.runJavaScript(settled).catchError((_) {
      _revealCv();
    });
  }

  /// Design mode: every template in a row above the CV. Tapping one redraws the person's own CV in
  /// it right away, so they see the finished CV in each design before deciding (a CV the assistant
  /// wrote stays locked meanwhile: no screenshots on Android, a watermark from the server).
  Widget _buildTemplateStrip() {
    final scheme = Theme.of(context).colorScheme;
    final templates = _stripTemplates;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              context.l10n.cvaDesignTapHint,
              maxLines: 2,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 128,
            child: templates.isEmpty
                ? const Center(child: AppLoader.inline())
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: templates.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _templateTile(templates[i]),
                  ),
          ),
        ],
      ),
    );
  }

  /// Paid templates are bought on the website: a store build (Google Play, App Store) must not send
  /// people there to buy, so it only offers the ones they can use.
  List<Map<String, dynamic>> get _stripTemplates {
    final mode = sl<AppConfig>().paymentMode;
    final canBuyOnWeb = mode == PaymentMode.inApp || mode == PaymentMode.web;
    return [
      for (final t in _templates)
        if (canBuyOnWeb || (t['owned'] as bool? ?? true) || t['key'] == _currentTemplateKey) t,
    ];
  }

  Widget _templateTile(Map<String, dynamic> template) {
    final scheme = Theme.of(context).colorScheme;
    final selected = template['key'] == _currentTemplateKey;
    final thumb = template['thumbnail']?.toString() ?? '';
    final owned = template['owned'] as bool? ?? true;
    final loadingThis = selected && _isLoading && _switchingTemplate;
    return Semantics(
      button: true,
      selected: selected,
      label: template['name']?.toString(),
      // The name is also written under the thumbnail: read it once
      excludeSemantics: true,
      child: GestureDetector(
        onTap: selected ? null : () => _chooseTemplate(template),
        child: SizedBox(
          width: 78,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 78,
                height: 100,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2.5 : 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(selected ? 7.5 : 9),
                  child: Stack(fit: StackFit.expand, children: [
                    thumb.isNotEmpty
                        ? Image.network(thumb,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, __, ___) => _buildThumbPlaceholder(scheme.primary))
                        : _buildThumbPlaceholder(scheme.primary),
                    if (!owned)
                      Positioned(
                        top: 5,
                        left: 5,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(color: Color(0xDD111827), shape: BoxShape.circle),
                          child: const Icon(Icons.lock, color: Colors.white, size: 12),
                        ),
                      ),
                    if (loadingThis)
                      Container(
                        color: scheme.surface.withValues(alpha: 0.6),
                        child: const Center(
                          child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
                        ),
                      )
                    else if (selected)
                      Positioned(
                        bottom: 5,
                        right: 5,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                          child: Icon(Icons.check, color: scheme.onPrimary, size: 14),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                template['name']?.toString() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _selectedIsPaid => !(_currentTemplate?['owned'] as bool? ?? true);

  /// Between the designs and the CV: says plainly that this is a preview, and how to get the real
  /// thing. A paid design says it can only be looked at. No pop-ups, no timers.
  Widget _buildPreviewBar() {
    final paid = _selectedIsPaid;
    if (!paid && _cvLocked != true) return const SizedBox.shrink();
    final l10n = context.l10n;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final canUnlock = !paid && cvUnlockRoute() != CvUnlockRoute.none;
    final title = paid ? l10n.cvaPremiumTitle(_currentTemplate?['name']?.toString() ?? '') : l10n.cvaPreviewTitle;
    final line = paid ? l10n.cvaPremiumLine : l10n.cvaPreviewLine;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF15241E) : const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: dark ? const Color(0xFF24453A) : const Color(0xFFA7F3D0)),
        ),
        child: Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: scheme.primary.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(Icons.lock, size: 16, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: dark ? const Color(0xFFF3F4F6) : const Color(0xFF064E3B))),
              const SizedBox(height: 2),
              Text(line, style: TextStyle(fontSize: 13, color: dark ? const Color(0xFFA7B0AC) : const Color(0xFF065F46))),
            ]),
          ),
          if (canUnlock)
            TextButton(
              onPressed: () => openCvUnlock(context),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.cvaUnlock, style: const TextStyle(fontWeight: FontWeight.w800)),
            )
          else
            const SizedBox(width: 8),
        ]),
      ),
    );
  }

  /// Colour (with the colour in use) and the main button, side by side.
  Widget _buildDesignActions() {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final current = _colors.isNotEmpty ? colorFromHex(_colors.first) : null;
    final paid = _selectedIsPaid;
    // White on the brand green is too faint (2.5:1): dark text on it in dark mode, a deeper green
    // under white text in light mode.
    final mainBg = dark ? const Color(0xFF10B981) : const Color(0xFF047857);
    final mainFg = dark ? const Color(0xFF022C22) : Colors.white;
    return Row(children: [
      SizedBox(
        height: 48,
        child: OutlinedButton(
          onPressed: _showColorSheet,
          // The app's buttons are full width by default; these two share a row
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            side: BorderSide(color: scheme.outline),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: current ?? scheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.outline, width: 2),
              ),
            ),
            const SizedBox(width: 8),
            Text(l10n.cvColour, style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: SizedBox(
          height: 48,
          child: FilledButton.icon(
            onPressed: paid ? () => openWebUpgrade(context) : _finishDesign,
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: mainBg,
                foregroundColor: mainFg,
                shape: const StadiumBorder()),
            icon: paid ? const Icon(Icons.lock, size: 18) : const SizedBox.shrink(),
            label: Text(paid ? l10n.cvaUnlockThisDesign : l10n.cvaUseThisDesign,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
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
  ///
  /// The tick moves and the CV starts redrawing at once (it used to wait for the save first); the save
  /// follows once the person stops tapping, so flicking through templates saves only the last one.
  Future<void> _chooseTemplate(Map<String, dynamic> template) async {
    final key = template['key'] as String;
    final owned = template['owned'] as bool? ?? true;
    _pendingSave?.cancel();
    _pendingSave = null;
    _pendingSaveKey = null;
    if (owned) {
      _pendingSaveKey = key;
      _pendingSave = Timer(const Duration(milliseconds: 700), _flushTemplateSave);
    }
    await _loadResumeUrl(templateKey: key, checkConnectivity: false);
  }

  Timer? _pendingSave;
  String? _pendingSaveKey;

  /// Saves the template chosen last, if that save has not gone out yet.
  Future<void> _flushTemplateSave() async {
    _pendingSave?.cancel();
    _pendingSave = null;
    final key = _pendingSaveKey;
    _pendingSaveKey = null;
    if (key != null) await _saveTheme(templateKey: key);
  }

  /// Done: save what is still waiting, then go back. Opened from a link (nothing underneath to go
  /// back to) it went to an empty screen; it goes to the CV instead.
  Future<void> _finishDesign() async {
    await _flushTemplateSave();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRouter.resumeViewPath);
    }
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
    return Skeleton(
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
                    // The theme in use comes first, so it is visible (selected) when the chooser opens.
                    final ordered = [
                      ..._templates.where((t) => t['key'] == _currentTemplateKey),
                      ..._templates.where((t) => t['key'] != _currentTemplateKey),
                    ];
                    final template = ordered[index];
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
      if (pdf is Map && mounted) setState(() => _cvLocked = pdf['can_download'] == false);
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
    // Leaving with a template still waiting to be saved (back button): save it anyway.
    if (_pendingSave != null) _flushTemplateSave();
    _revealTimer?.cancel();
    _releaseScreen();
    super.dispose();
  }
}
