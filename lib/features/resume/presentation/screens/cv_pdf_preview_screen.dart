import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/platform/screen_security.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/pdf_pages.dart';
import '../../../applications/domain/utils/attachment_kind.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/analytics/activity_tracker.dart';

/// Fetches the CV as a PDF. The server makes it the way the application PDF is made, so the
/// preview is what an employer receives.
typedef CvPdfLoader = Future<Uint8List> Function(String? template);

/// Whether the CV may leave the app (false for a locked assistant draft).
typedef CvDownloadCheck = Future<bool> Function();

Future<Uint8List> loadCvPreviewPdf(String? template) async {
  // The app's client: it signs the request and names the selected profile (candidate_id).
  final response = await sl<ApiClient>().dio.get<List<int>>(
        '/my-resume/preview.pdf',
        queryParameters: {if (template != null) 'template': template},
        options: Options(
          responseType: ResponseType.bytes,
          // The first preview after an edit is rendered on the spot.
          receiveTimeout: const Duration(seconds: 120),
        ),
      );
  return Uint8List.fromList(response.data ?? const []);
}

Future<bool> cvCanLeaveApp() async {
  final response = await sl<ApiClient>().get('/my-resume');
  final pdf = response is Map ? response['resume_pdf'] : null;
  return pdf is Map && pdf['can_download'] == true;
}

/// The CV page by page, as sheets of paper: scroll to the next page, pinch to zoom.
class CvPdfPreviewScreen extends StatefulWidget {
  /// A template to preview other than the one saved on the profile.
  final String? template;

  /// The bar's title (default: "Your CV").
  final String? title;

  /// When set, a Save button stores the PDF on the phone under this name.
  final String? saveFileName;

  /// For tests; the server by default.
  final CvPdfLoader loader;
  final CvDownloadCheck canLeaveApp;
  final Widget Function(BuildContext context, Uint8List bytes)? pdfBuilder;

  /// Wording for a document other than the CV (a cover letter): while it loads, and once saved.
  final String? loadingText;
  final String? savedText;

  const CvPdfPreviewScreen({
    super.key,
    this.template,
    this.title,
    this.saveFileName,
    this.loader = loadCvPreviewPdf,
    this.canLeaveApp = cvCanLeaveApp,
    this.pdfBuilder,
    this.loadingText,
    this.savedText,
  });

  @override
  State<CvPdfPreviewScreen> createState() => _CvPdfPreviewScreenState();
}

class _CvPdfPreviewScreenState extends State<CvPdfPreviewScreen> {
  Uint8List? _bytes;
  bool _failed = false;
  bool _screenHeld = false;

  @override
  void initState() {
    super.initState();
    // A locked assistant draft must not be copied by screenshot: protected until the server says
    // this CV can leave the app, as on the CV screen.
    ScreenSecurity.hold();
    _screenHeld = true;
    _releaseIfAllowed();
    _load();
  }

  Future<void> _releaseIfAllowed() async {
    try {
      if (await widget.canLeaveApp()) _releaseScreen();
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
    _releaseScreen();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _bytes = null;
      _failed = false;
    });
    try {
      final bytes = await widget.loader(widget.template);
      if (!mounted) return;
      final usable = AttachmentKind.looksLikePdf(bytes);
      setState(() {
        _bytes = usable ? bytes : null;
        _failed = !usable;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _share() async {
    final bytes = _bytes;
    final name = widget.saveFileName;
    if (bytes == null || name == null) return;
    ActivityTracker.instance.track('pdf_shared', props: {'doc': name.startsWith('Cover_Letter') ? 'cover_letter' : 'cv'});
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, name: name, mimeType: 'application/pdf')],
      fileNameOverrides: [name],
    ));
  }

  Future<void> _save() async {
    final bytes = _bytes;
    final name = widget.saveFileName;
    if (bytes == null || name == null) return;
    ActivityTracker.instance.track('pdf_saved', props: {'doc': name.startsWith('Cover_Letter') ? 'cover_letter' : 'cv'});
    final messenger = ScaffoldMessenger.of(context);
    final savedText = widget.savedText ?? context.l10n.cvSavedToPhone;
    final saved = await FilePicker.platform.saveFile(
      dialogTitle: context.l10n.download,
      fileName: name,
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      bytes: bytes,
    );
    if (saved != null) messenger.showSnackBar(SnackBar(content: Text(savedText)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l10n.yourCv),
        actions: [
          if (widget.saveFileName != null && _bytes != null) ...[
            // Share: straight into an email or a chat (to attach for a job applied for elsewhere).
            IconButton(tooltip: l10n.share, icon: const Icon(Icons.share_outlined), onPressed: _share),
            IconButton(tooltip: l10n.download, icon: const Icon(Icons.download_rounded), onPressed: _save),
          ],
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final bytes = _bytes;
    if (_failed) {
      return EmptyState(
        icon: Icons.description_outlined,
        title: l10n.somethingWentWrong,
        message: l10n.checkConnection,
        actionLabel: l10n.tryAgain,
        onAction: _load,
      );
    }
    if (bytes == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoader(),
            const SizedBox(height: 16),
            Text(widget.loadingText ?? l10n.preparingPdf, textAlign: TextAlign.center),
          ],
        ),
      );
    }
    return widget.pdfBuilder?.call(context, bytes) ??
        PdfPages(bytes: bytes, onBroken: () => setState(() => _failed = true));
  }
}
