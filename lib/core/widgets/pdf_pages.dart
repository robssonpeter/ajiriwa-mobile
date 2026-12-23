import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

/// A PDF shown as its pages, one under the other, with pinch-zoom and a "2 / 3" page counter.
/// [onBroken] is called when the bytes cannot be read as a PDF.
class PdfPages extends StatefulWidget {
  final Uint8List bytes;
  final VoidCallback onBroken;

  /// Behind the pages; a grey desk makes white pages read as sheets of paper.
  final BoxDecoration? background;

  const PdfPages({super.key, required this.bytes, required this.onBroken, this.background});

  @override
  State<PdfPages> createState() => _PdfPagesState();
}

class _PdfPagesState extends State<PdfPages> {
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
          backgroundDecoration: widget.background ?? const BoxDecoration(color: Color.fromARGB(255, 238, 238, 238)),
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
