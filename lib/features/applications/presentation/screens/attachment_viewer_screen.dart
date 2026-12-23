import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../domain/utils/attachment_kind.dart';

/// Downloads a file; [onProgress] gets 0..1 when the size is known.
typedef AttachmentLoader = Future<Uint8List> Function(String url, void Function(double? progress) onProgress);

/// Files bigger than this are not pulled into memory to be shown; they open in another app.
const int maxViewableBytes = 25 * 1024 * 1024;

/// The real download. It carries no sign-in token: attachment links are public file links, and the
/// app's token must never go to whatever host a link happens to name.
Future<Uint8List> downloadAttachment(String url, void Function(double? progress) onProgress) async {
  final cancel = CancelToken();
  final response = await Dio().get<List<int>>(
    url,
    cancelToken: cancel,
    options: Options(
      responseType: ResponseType.bytes,
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 20),
      followRedirects: true,
    ),
    onReceiveProgress: (received, total) {
      if (received > maxViewableBytes) cancel.cancel('too large');
      onProgress(total > 0 ? received / total : null);
    },
  );
  return Uint8List.fromList(response.data ?? const []);
}

/// Shows a candidate's PDF or image attachment inside the app, with pinch-zoom, instead of handing
/// the link to the browser. If it cannot be shown, the person can still open it in another app.
class AttachmentViewerScreen extends StatefulWidget {
  final String url;
  final String title;
  final AttachmentKind kind;

  /// For tests; the real download by default.
  final AttachmentLoader loader;

  /// For tests; the real PDF renderer by default.
  final Widget Function(BuildContext context, Uint8List bytes)? pdfBuilder;

  const AttachmentViewerScreen({
    super.key,
    required this.url,
    required this.title,
    required this.kind,
    this.loader = downloadAttachment,
    this.pdfBuilder,
  });

  @override
  State<AttachmentViewerScreen> createState() => _AttachmentViewerScreenState();
}

class _AttachmentViewerScreenState extends State<AttachmentViewerScreen> {
  Uint8List? _bytes;
  bool _failed = false;
  double? _progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _bytes = null;
      _failed = false;
      _progress = null;
    });
    try {
      final bytes = await widget.loader(widget.url, (p) {
        if (mounted) setState(() => _progress = p);
      });
      if (!mounted) return;
      final usable = bytes.isNotEmpty &&
          bytes.length <= maxViewableBytes &&
          (widget.kind != AttachmentKind.pdf || AttachmentKind.looksLikePdf(bytes));
      setState(() {
        _bytes = usable ? bytes : null;
        _failed = !usable;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _openElsewhere() async {
    final uri = Uri.tryParse(widget.url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.openInAnotherApp,
            icon: const Icon(Icons.open_in_new),
            onPressed: _openElsewhere,
          ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l10n = context.l10n;

    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.insert_drive_file_outlined, size: 48),
              const SizedBox(height: 16),
              Text(l10n.attachmentLoadFailed, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              FilledButton(onPressed: _load, child: Text(l10n.retry)),
              const SizedBox(height: 8),
              TextButton(onPressed: _openElsewhere, child: Text(l10n.openInAnotherApp)),
            ],
          ),
        ),
      );
    }

    final bytes = _bytes;
    if (bytes == null) {
      return Center(child: CircularProgressIndicator(value: _progress));
    }

    if (widget.kind == AttachmentKind.pdf) {
      return widget.pdfBuilder?.call(context, bytes) ?? _PdfPages(bytes: bytes, onBroken: () => setState(() => _failed = true));
    }

    return InteractiveViewer(
      minScale: 1,
      maxScale: 5,
      child: Center(
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) {
            // Bytes that are not a picture
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _failed = true);
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _PdfPages extends StatefulWidget {
  final Uint8List bytes;
  final VoidCallback onBroken;

  const _PdfPages({required this.bytes, required this.onBroken});

  @override
  State<_PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends State<_PdfPages> {
  late final PdfControllerPinch _controller = PdfControllerPinch(document: PdfDocument.openData(widget.bytes));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PdfViewPinch(
          controller: _controller,
          onDocumentError: (_) => widget.onBroken(),
          scrollDirection: Axis.vertical,
        ),
        Positioned(
          bottom: 16,
          right: 16,
          child: PdfPageNumber(
            controller: _controller,
            builder: (context, state, page, pages) => pages == null || pages < 2
                ? const SizedBox.shrink()
                : DecoratedBox(
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      child: Text('$page / $pages', style: const TextStyle(color: Colors.white, fontSize: 13)),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
