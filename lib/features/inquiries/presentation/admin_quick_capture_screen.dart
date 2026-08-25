import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_button.dart';
import '../../attachments/application/attachment_upload_controller.dart';
import '../../attachments/data/models/attachment.dart';
import '../../attachments/data/models/picked_attachment_file.dart';
import '../../attachments/presentation/pick_document_type.dart';
import '../../attachments/presentation/widgets/attachment_upload_status.dart';
import '../application/inquiry_assign_controller.dart';
import '../application/inquiry_create_controller.dart';
import '../data/models/application_user_summary.dart';
import '../data/models/create_inquiry_request.dart';
import 'widgets/application_user_picker_sheet.dart';

/// ADMIN's lightweight inquiry capture (CLAUDE.md Phase 13B/13C) — taking
/// a call, ADMIN captures only what's needed right now: a required
/// recording, optional photos/documents, and a required employee
/// assignment. No customer/property/type/priority/remarks here — those
/// are the assigned EMPLOYEE's job (`EditInquiryScreen`, unchanged).
///
/// Files are picked and held locally first (via
/// `AttachmentUploadController.pick`) so the recording-required
/// validation can run *before* any network call — the inquiry (and thus
/// its id, which every attachment upload needs) doesn't exist yet. Only
/// on submit does the real sequence run: create → upload recording →
/// upload optional photos/documents → assign. If a required step
/// (recording, assignment) fails after the inquiry exists, that's
/// reported plainly and the user is sent to the inquiry detail screen to
/// retry — the inquiry itself is never discarded or re-created.
class AdminQuickCaptureScreen extends ConsumerStatefulWidget {
  const AdminQuickCaptureScreen({super.key});

  @override
  ConsumerState<AdminQuickCaptureScreen> createState() => _AdminQuickCaptureScreenState();
}

class _AdminQuickCaptureScreenState extends ConsumerState<AdminQuickCaptureScreen> {
  PickedAttachmentFile? _recording;
  final List<PickedAttachmentFile> _photos = [];
  final List<({PickedAttachmentFile file, DocumentType documentType})> _documents = [];
  ApplicationUserSummary? _employee;
  bool _validationTouched = false;
  bool _isSubmitting = false;
  String? _submitError;

  Future<void> _pickRecording() async {
    final result = await ref.read(attachmentUploadControllerProvider.notifier).pick(AttachmentType.recording);
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }
    if (result.file != null) setState(() => _recording = result.file);
  }

  Future<void> _addPhoto() async {
    final result = await ref.read(attachmentUploadControllerProvider.notifier).pick(AttachmentType.photo);
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }
    if (result.file != null) setState(() => _photos.add(result.file!));
  }

  Future<void> _addDocument() async {
    final documentType = await pickDocumentType(context);
    if (documentType == null || !mounted) return;

    final result = await ref.read(attachmentUploadControllerProvider.notifier).pick(AttachmentType.document);
    if (!mounted) return;
    if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error!)));
      return;
    }
    if (result.file != null) setState(() => _documents.add((file: result.file!, documentType: documentType)));
  }

  Future<void> _pickEmployee() async {
    final selected = await showApplicationUserPickerSheet(context);
    if (selected != null) setState(() => _employee = selected);
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _validationTouched = true);
    if (_recording == null || _employee == null) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final uploadNotifier = ref.read(attachmentUploadControllerProvider.notifier);

    // 1. Create the lightweight inquiry — no fields required at all.
    final createOk = await ref.read(inquiryCreateControllerProvider.notifier).submit(const CreateInquiryRequest());
    if (!mounted) return;
    if (!createOk) {
      setState(() {
        _isSubmitting = false;
        _submitError = ref.read(inquiryCreateControllerProvider).errorMessage ?? 'Could not create the inquiry.';
      });
      return;
    }
    final created = ref.read(inquiryCreateControllerProvider).createdInquiry!;

    // 2. Upload the required recording. If this fails, the inquiry still
    // exists — send the user to its detail screen to retry rather than
    // pretending the workflow succeeded.
    final recordingOk = await uploadNotifier.uploadPicked(
      _recording!,
      attachmentType: AttachmentType.recording,
      inquiryId: created.id,
    );
    if (!mounted) return;
    if (!recordingOk) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inquiry created, but the required recording could not be uploaded. Open the inquiry to retry.')),
      );
      context.pushReplacement(RoutePaths.inquiryDetail(created.id), extra: created);
      return;
    }

    // 3. Optional photos/documents — best effort, failures don't block
    // the required steps or lose the inquiry.
    var failedOptionalUploads = 0;
    for (final photo in _photos) {
      final ok = await uploadNotifier.uploadPicked(photo, attachmentType: AttachmentType.photo, inquiryId: created.id);
      if (!ok) failedOptionalUploads++;
    }
    for (final doc in _documents) {
      final ok = await uploadNotifier.uploadPicked(
        doc.file,
        attachmentType: AttachmentType.document,
        inquiryId: created.id,
        documentType: doc.documentType,
      );
      if (!ok) failedOptionalUploads++;
    }

    // 4. Required employee assignment.
    final assignOk = await ref.read(inquiryAssignControllerProvider.notifier).submit(created.id, assignedToUserId: _employee!.id);
    if (!mounted) return;

    setState(() => _isSubmitting = false);

    final messages = <String>[];
    if (assignOk) {
      messages.add('Inquiry created and assigned.');
    } else {
      final assignError = ref.read(inquiryAssignControllerProvider).errorMessage ?? 'Could not assign the employee.';
      messages.add('Inquiry created, but assignment failed: $assignError Retry from the inquiry.');
    }
    if (failedOptionalUploads > 0) {
      messages.add('$failedOptionalUploads optional file(s) failed to upload — retry from the inquiry.');
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messages.join(' '))));
    context.pushReplacement(RoutePaths.inquiryDetail(created.id), extra: created);
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(attachmentUploadControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Inquiry')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Capture the call details now — the assigned employee will complete the rest.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Text('Call Recording *', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                if (_recording != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.mic_none_outlined),
                      title: Text(_recording!.fileName),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isSubmitting ? null : () => setState(() => _recording = null),
                      ),
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : _pickRecording,
                    icon: const Icon(Icons.mic_outlined),
                    label: const Text('Select Recording'),
                  ),
                if (_validationTouched && _recording == null) ...[
                  const SizedBox(height: 4),
                  Text('Call recording is required.', style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 24),
                Text('Photos (optional)', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final photo in _photos)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.image_outlined),
                      title: Text(photo.fileName),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isSubmitting ? null : () => setState(() => _photos.remove(photo)),
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: _isSubmitting ? null : _addPhoto,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add Photo'),
                ),
                const SizedBox(height: 24),
                Text('Documents (optional)', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final doc in _documents)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: Text(doc.file.fileName),
                      subtitle: Text(doc.documentType.label),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _isSubmitting ? null : () => setState(() => _documents.remove(doc)),
                      ),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: _isSubmitting ? null : _addDocument,
                  icon: const Icon(Icons.note_add_outlined),
                  label: const Text('Add Document'),
                ),
                const SizedBox(height: 24),
                Text('Assign Employee *', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _isSubmitting ? null : _pickEmployee,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      errorText: _validationTouched && _employee == null ? 'An employee must be assigned' : null,
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person_add_alt, size: 18, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 8),
                        Text(_employee?.name ?? 'Tap to select'),
                      ],
                    ),
                  ),
                ),
                AttachmentUploadStatusView(state: uploadState),
                if (_submitError != null) ...[
                  const SizedBox(height: 8),
                  Text(_submitError!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 24),
                AppButton(label: 'Create Inquiry', isLoading: _isSubmitting, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
