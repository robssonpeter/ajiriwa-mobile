import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../resume/data/documents_api.dart';

/// Adds a document (a certificate, a licence...) without leaving the application: pick the file, name
/// it, upload. It is saved to the CV like the ones added in Certifications, so it is there for
/// the next application too. Returns the new document, or null if they backed out.
Future<UploadedDocument?> showAddDocumentSheet(BuildContext context) {
  return showModalBottomSheet<UploadedDocument>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _AddDocumentSheet(),
  );
}

class _AddDocumentSheet extends StatefulWidget {
  const _AddDocumentSheet();

  @override
  State<_AddDocumentSheet> createState() => _AddDocumentSheetState();
}

class _AddDocumentSheetState extends State<_AddDocumentSheet> {
  final _name = TextEditingController();
  PlatformFile? _file;
  double? _progress; // non-null while uploading
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: DocumentsApi.extensions);
    final file = result?.files.firstOrNull;
    if (file == null || file.path == null || !mounted) return;
    final size = file.size > 0 ? file.size : await File(file.path!).length();
    if (!mounted) return;
    if (size > DocumentsApi.maxBytes) {
      setState(() => _error = context.l10n.docTooBig);
      return;
    }
    setState(() {
      _file = file;
      _error = null;
      // "Degree_certificate-2024.pdf" → "Degree certificate 2024", ready to keep or change
      if (_name.text.trim().isEmpty) {
        final dot = file.name.lastIndexOf('.');
        _name.text = (dot > 0 ? file.name.substring(0, dot) : file.name).replaceAll(RegExp(r'[_\-]+'), ' ').trim();
      }
    });
  }

  Future<void> _upload() async {
    final file = _file;
    final name = _name.text.trim();
    if (file == null || name.isEmpty) return;
    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      final doc = await sl<DocumentsApi>().upload(
        filePath: file.path!,
        fileName: file.name,
        name: name,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (mounted) Navigator.pop(context, doc);
    } catch (_) {
      if (mounted) {
        setState(() {
          _progress = null;
          _error = context.l10n.docUploadFailed;
        });
      }
    }
  }

  String _size(int bytes) =>
      bytes >= 1024 * 1024 ? '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final uploading = _progress != null;
    final file = _file;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.docAddTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(l10n.docAddIntro, style: TextStyle(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            // The file: a big target when none is chosen, its name and size once it is.
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: uploading ? null : _pick,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: file == null ? scheme.outline : scheme.primary, width: 1.5),
                  color: file == null ? null : scheme.primary.withValues(alpha: 0.06),
                ),
                child: Row(children: [
                  Icon(file == null ? Icons.upload_file_rounded : Icons.description_rounded,
                      color: scheme.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(file?.name ?? l10n.docChoose,
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(file == null ? l10n.docTypes : '${_size(file.size)} · ${l10n.changeFile}',
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              enabled: !uploading,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.docName, hintText: l10n.docNameHint),
              onChanged: (_) => setState(() {}),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
            const SizedBox(height: 16),
            if (uploading) ...[
              LinearProgressIndicator(value: _progress! > 0 ? _progress : null),
              const SizedBox(height: 8),
              Text(l10n.docUploading((_progress! * 100).round()), textAlign: TextAlign.center),
            ] else
              ElevatedButton.icon(
                onPressed: file != null && _name.text.trim().isNotEmpty ? _upload : null,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(l10n.docUpload),
              ),
          ],
        ),
      ),
    );
  }
}
