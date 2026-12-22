import '../../../../core/l10n/locale_controller.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/widgets/step_progress.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';

class CvUploadScreen extends StatefulWidget {
  final int candidateId;
  const CvUploadScreen({super.key, required this.candidateId});

  @override
  State<CvUploadScreen> createState() => _CvUploadScreenState();
}

class _CvUploadScreenState extends State<CvUploadScreen> {
  File? _pickedFile;
  String? _fileName;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile = File(result.files.single.path!);
        _fileName = result.files.single.name;
      });
    }
  }

  void _upload() {
    if (_pickedFile == null) return;
    context.read<OnboardingBloc>().add(
          UploadCvEvent(file: _pickedFile!, candidateId: widget.candidateId),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state is CvUploaded) {
          // Immediately kick off parsing
          context.read<OnboardingBloc>().add(ParseCvEvent(
                fileUrl: state.fileUrl,
                candidateId: state.candidateId,
                mediaId: state.mediaId,
              ));
        } else if (state is CvParsed) {
          context.pushReplacement(
            AppRouter.onboardingSuccessPath,
            extra: {'profileCompletion': state.profileCompletion},
          );
        } else if (state is OnboardingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.uploadYourCv),
          leading: BackButton(onPressed: () => context.pop()),
        ),
        body: BlocBuilder<OnboardingBloc, OnboardingState>(
          builder: (context, state) {
            final isBusy = state is CvUploading || state is CvUploaded || state is CvParsing;

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgress(current: 1),
                  const SizedBox(height: 28),
                  Text(context.l10n.uploadYourCv, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.readItFills,
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Drop zone / file picker
                  GestureDetector(
                    onTap: isBusy ? null : _pickFile,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 180,
                      decoration: BoxDecoration(
                        color: _pickedFile != null
                            ? Theme.of(context).colorScheme.primary.withAlpha(15)
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _pickedFile != null
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          width: 2,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      child: _pickedFile != null
                          ? _buildFilePreview()
                          : _buildDropZone(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.supportedFormats,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),

                  // Upload button
                  FilledButton.icon(
                    onPressed: (_pickedFile != null && !isBusy) ? _upload : null,
                    icon: isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.cloud_upload_rounded),
                    label: Text(isBusy ? _busyLabel(state) : context.l10n.uploadMyCv),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: isBusy
                        ? null
                        : () {
                            AppRouter.onboardingSkipped = true;
                            context.go(AppRouter.dashboardPath);
                          },
                    child: const Text("I'll do this later"),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _busyLabel(OnboardingState state) {
    if (state is CvUploading) return context.l10n.uploading;
    if (state is CvUploaded || state is CvParsing) return context.l10n.readingCv;
    return context.l10n.processingEllipsis;
  }

  Widget _buildDropZone() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.upload_file_rounded, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(height: 12),
        Text(context.l10n.tapToChooseCv, style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('PDF, DOC or DOCX',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
      ],
    );
  }

  Widget _buildFilePreview() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.description_rounded,
            size: 48, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            _fileName ?? '',
            style: const TextStyle(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: _pickFile,
          icon: const Icon(Icons.swap_horiz, size: 16),
          label: Text(context.l10n.changeFile),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          ),
        ),
      ],
    );
  }
}
