import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../attachments/application/attachment_upload_controller.dart';
import '../../attachments/data/attachment_repository.dart';
import '../../attachments/data/models/attachment.dart';
import '../../attachments/presentation/pick_document_type.dart';
import '../../attachments/presentation/widgets/attachment_list_tile.dart';
import '../../attachments/presentation/widgets/attachment_upload_status.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/models/app_user.dart';
import '../../follow_ups/application/follow_up_update_controller.dart';
import '../../follow_ups/application/follow_up_update_state.dart';
import '../../follow_ups/application/inquiry_follow_ups_controller.dart';
import '../../follow_ups/application/inquiry_follow_ups_state.dart';
import '../../follow_ups/data/models/follow_up.dart';
import '../../follow_ups/data/models/update_follow_up_request.dart';
import '../../follow_ups/presentation/widgets/follow_up_list_tile.dart';
import '../application/inquiry_assign_controller.dart';
import '../application/inquiry_assign_state.dart';
import '../application/inquiry_delete_controller.dart';
import '../application/inquiry_delete_state.dart';
import '../application/inquiry_detail_controller.dart';
import '../application/inquiry_detail_state.dart';
import '../application/inquiry_export_controller.dart';
import '../application/inquiry_export_state.dart';
import '../application/inquiry_permissions.dart';
import '../application/inquiry_public_toggle_controller.dart';
import '../application/inquiry_public_toggle_state.dart';
import '../application/inquiry_submit_controller.dart';
import '../application/inquiry_submit_state.dart';
import '../data/models/assignment.dart';
import '../data/models/inquiry.dart';
import 'widgets/application_user_picker_sheet.dart';

/// Fetches the inquiry via `GET /inquiries/{id}` using the route's
/// [inquiryId] — the authoritative source. [initialInquiry], when passed
/// via `extra` from the list, is only an optimistic preview shown while
/// the real fetch is in flight (mirrors `PropertyDetailScreen`, CLAUDE.md
/// Phase 6 section 12).
class InquiryDetailScreen extends ConsumerStatefulWidget {
  const InquiryDetailScreen({super.key, required this.inquiryId, this.initialInquiry});

  final String inquiryId;
  final Inquiry? initialInquiry;

  @override
  ConsumerState<InquiryDetailScreen> createState() => _InquiryDetailScreenState();
}

class _InquiryDetailScreenState extends ConsumerState<InquiryDetailScreen> {
  String? _deletingAttachmentId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId);
      ref.read(attachmentUploadControllerProvider.notifier).reset();
      ref.read(inquiryFollowUpsControllerProvider.notifier).load(widget.inquiryId);
    });
  }

  Future<void> _markFollowUpComplete(FollowUp followUp) async {
    final success = await ref.read(followUpUpdateControllerProvider.notifier).submit(
          widget.inquiryId,
          followUp.id,
          const UpdateFollowUpRequest(status: FollowUpStatus.completed),
        );
    if (!mounted) return;
    if (!success) {
      final message = ref.read(followUpUpdateControllerProvider).errorMessage ?? 'Could not update this follow-up.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _addRecording() async {
    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.recording,
          inquiryId: widget.inquiryId,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    await ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recording uploaded')));
  }

  /// Quick actions so ADMIN can attach the property's plot photos/
  /// documents without leaving the inquiry (CLAUDE.md Phase 10 Part G) —
  /// these reuse the exact same upload controller/repository as
  /// `PropertyDetailScreen`'s own Add Photo/Add Document actions, just
  /// invoked with the linked property's id. Nothing displayed on this
  /// screen depends on property attachments, so no reload is needed here
  /// — the property's own detail screen (one tap away below) shows them.
  Future<void> _addPropertyPhoto(String propertyId) async {
    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.photo,
          propertyId: propertyId,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo uploaded')));
  }

  Future<void> _addPropertyDocument(String propertyId) async {
    final documentType = await pickDocumentType(context);
    if (documentType == null || !mounted) return;

    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.document,
          propertyId: propertyId,
          documentType: documentType,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded')));
  }

  /// Inquiry-scoped equivalents, used only while no property is linked
  /// yet (a lightweight ADMIN-captured inquiry — CLAUDE.md Phase 13B Part
  /// 4/8/9). Once a property is linked, its own Add Photo/Document
  /// actions (above) are used instead — see the property/no-property
  /// branch in `_buildBody`.
  Future<void> _addInquiryPhoto() async {
    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.photo,
          inquiryId: widget.inquiryId,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    await ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo uploaded')));
  }

  Future<void> _addInquiryDocument() async {
    final documentType = await pickDocumentType(context);
    if (documentType == null || !mounted) return;

    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.document,
          inquiryId: widget.inquiryId,
          documentType: documentType,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    await ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded')));
  }

  Future<void> _deleteAttachment(Attachment attachment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete attachment?'),
        content: Text('Delete "${attachment.fileName}"? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingAttachmentId = attachment.id);
    try {
      await ref.read(attachmentRepositoryProvider).delete(attachment.id);
      await ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId);
    } on AppException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not delete this attachment.')));
    } finally {
      if (mounted) setState(() => _deletingAttachmentId = null);
    }
  }

  Future<void> _submit() async {
    final success = await ref.read(inquirySubmitControllerProvider.notifier).submit(widget.inquiryId);
    if (!mounted || !success) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inquiry submitted')));
  }

  Future<void> _assign() async {
    final user = await showApplicationUserPickerSheet(context);
    if (user == null || !mounted) return;

    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign to ${user.name}?'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Reason (optional)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Assign')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await ref.read(inquiryAssignControllerProvider.notifier).submit(
          widget.inquiryId,
          assignedToUserId: user.id,
          reason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
        );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Assigned to ${user.name}')));
    } else {
      final message = ref.read(inquiryAssignControllerProvider).errorMessage ?? 'Could not assign this inquiry.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _togglePublic(bool value) async {
    final success = await ref.read(inquiryPublicToggleControllerProvider.notifier).submit(widget.inquiryId, value);
    if (!mounted || success) return;
    final message = ref.read(inquiryPublicToggleControllerProvider).errorMessage ?? 'Could not update visibility.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _delete(Inquiry inquiry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Inquiry?'),
        content: Text(
          'Delete "${inquiry.inquiryNumber}"? This will also remove its attachments, follow-ups, and '
          'assignment history. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await ref.read(inquiryDeleteControllerProvider.notifier).delete(widget.inquiryId);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inquiry deleted')));
      context.go(RoutePaths.inquiries);
    } else {
      final message = ref.read(inquiryDeleteControllerProvider).errorMessage ?? 'Could not delete this inquiry.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _exportPdf(Inquiry inquiry) async {
    final followUps = ref.read(inquiryFollowUpsControllerProvider).followUps;
    final success = await ref.read(inquiryExportControllerProvider.notifier).export(
          inquiry: inquiry,
          followUps: followUps,
        );
    if (!mounted || success) return;
    final message = ref.read(inquiryExportControllerProvider).errorMessage ?? 'Could not generate the PDF.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inquiryDetailControllerProvider);
    final displayInquiry = state.inquiry ?? widget.initialInquiry;
    final exportState = ref.watch(inquiryExportControllerProvider);
    final isExporting = exportState.status == InquiryExportStatus.generating;
    final deleteState = ref.watch(inquiryDeleteControllerProvider);
    final isDeleting = deleteState.status == InquiryDeleteStatus.deleting;
    final currentUser = ref.watch(authControllerProvider).user;
    // Recomputed on every rebuild from whatever is currently loaded — never
    // cached — so a reassignment reload immediately changes who sees Edit
    // (CLAUDE.md Phase 18B Part 3).
    final canEdit = displayInquiry != null && canEditInquiry(displayInquiry, currentUser);
    final isAdmin = currentUser?.isAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(displayInquiry?.inquiryNumber ?? 'Inquiry'),
        actions: [
          if (displayInquiry != null)
            isExporting
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : IconButton(
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    tooltip: 'Export PDF',
                    onPressed: () => _exportPdf(displayInquiry),
                  ),
          if (displayInquiry != null && canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: () => context.push('${RoutePaths.inquiryDetail(widget.inquiryId)}/edit'),
            ),
          if (displayInquiry != null && isAdmin)
            isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : IconButton(
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                    tooltip: 'Delete',
                    onPressed: () => _delete(displayInquiry),
                  ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, state, displayInquiry, canEdit)),
    );
  }

  Widget _buildBody(BuildContext context, InquiryDetailState state, Inquiry? displayInquiry, bool canEdit) {
    if (state.status == InquiryDetailStatus.notFound) {
      return const ErrorView(message: 'This inquiry no longer exists or could not be found.');
    }
    if (state.status == InquiryDetailStatus.error && displayInquiry == null) {
      return ErrorView(
        message: state.errorMessage ?? 'Something went wrong.',
        onRetry: () => ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId),
      );
    }
    if (displayInquiry == null) {
      return const LoadingView();
    }

    final currentUser = ref.watch(authControllerProvider).user;
    final isReadOnlyEmployee = !canEdit && currentUser?.role == AppUserRole.employee;
    final submitState = ref.watch(inquirySubmitControllerProvider);
    final assignState = ref.watch(inquiryAssignControllerProvider);
    final publicToggleState = ref.watch(inquiryPublicToggleControllerProvider);
    final uploadState = ref.watch(attachmentUploadControllerProvider);
    final followUpsState = ref.watch(inquiryFollowUpsControllerProvider);
    final followUpUpdateState = ref.watch(followUpUpdateControllerProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isReadOnlyEmployee) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'You can view this inquiry, but only the assigned employee or an admin can edit it.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text('Customer', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            if (displayInquiry.customer != null) ...[
              Text(displayInquiry.customer!.name, style: theme.textTheme.titleMedium),
              if (displayInquiry.customer!.mobile != null) Text(displayInquiry.customer!.mobile!),
            ] else
              Text(
                'No customer linked yet — the assigned employee will add one.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            const SizedBox(height: 16),
            if (displayInquiry.property != null) ...[
              InkWell(
                onTap: () => context.push(RoutePaths.propertyDetail(displayInquiry.property!.id), extra: displayInquiry.property),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Property', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                            const SizedBox(height: 4),
                            Text(displayInquiry.property!.propertyCode, style: theme.textTheme.titleMedium),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploadState.isBusy ? null : () => _addPropertyPhoto(displayInquiry.property!.id),
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Add Photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploadState.isBusy ? null : () => _addPropertyDocument(displayInquiry.property!.id),
                      icon: const Icon(Icons.note_add_outlined),
                      label: const Text('Add Document'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Text('Property', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(
                'No property linked yet — the assigned employee will add one.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploadState.isBusy ? null : _addInquiryPhoto,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Add Photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: uploadState.isBusy ? null : _addInquiryDocument,
                      icon: const Icon(Icons.note_add_outlined),
                      label: const Text('Add Document'),
                    ),
                  ),
                ],
              ),
            ],
            if (displayInquiry.photos.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Photos', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              ...displayInquiry.photos.map(
                (attachment) => AttachmentListTile(
                  attachment: attachment,
                  onDelete: _deletingAttachmentId == attachment.id ? null : () => _deleteAttachment(attachment),
                ),
              ),
            ],
            if (displayInquiry.documents.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Documents', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              ...displayInquiry.documents.map(
                (attachment) => AttachmentListTile(
                  attachment: attachment,
                  onDelete: _deletingAttachmentId == attachment.id ? null : () => _deleteAttachment(attachment),
                ),
              ),
            ],
            const Divider(),
            LabeledValue(label: 'Type', value: displayInquiry.type?.label ?? '—'),
            // Unified location fields — shown for both BUYER and SELLER
            // now (previously BUYER-only "Preferred City/Pincode"). For a
            // SELLER inquiry these are kept in sync with the linked
            // property by the backend, not directly editable here.
            if (displayInquiry.type != null) ...[
              LabeledValue(label: 'City', value: displayInquiry.city ?? '—'),
              LabeledValue(label: 'State', value: displayInquiry.state ?? '—'),
              LabeledValue(label: 'Pincode', value: displayInquiry.pincode ?? '—'),
              LabeledValue(label: 'Locality', value: displayInquiry.locality ?? '—'),
            ],
            if (displayInquiry.type == InquiryType.buyer)
              LabeledValue(
                label: 'Max Budget',
                value: displayInquiry.maxBudget != null ? '${displayInquiry.maxBudget}' : '—',
              ),
            LabeledValue(label: 'Priority', value: displayInquiry.priority?.label ?? 'Unknown'),
            LabeledValue(label: 'Status', value: displayInquiry.status?.label ?? 'Unknown'),
            LabeledValue(label: 'External Reference', value: displayInquiry.externalReference ?? '—'),
            LabeledValue(label: 'Remarks', value: displayInquiry.remarks ?? '—'),
            LabeledValue(label: 'Handled By', value: displayInquiry.handledBy?.name ?? 'Not assigned'),
            LabeledValue(label: 'Assigned To', value: displayInquiry.assignedTo?.name ?? 'Not assigned'),
            LabeledValue(
              label: 'Submitted',
              value: displayInquiry.isSubmitted ? formatShortDate(displayInquiry.submittedAt!) : 'Not submitted',
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Publicly Listed'),
              value: displayInquiry.isPublic,
              onChanged: publicToggleState.status == InquiryPublicToggleStatus.submitting ? null : _togglePublic,
            ),
            const SizedBox(height: 16),
            Text('Recordings', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (displayInquiry.recordings.isEmpty)
              Text('No recordings attached.', style: theme.textTheme.bodyMedium)
            else
              ...displayInquiry.recordings.map(
                (attachment) => AttachmentListTile(
                  attachment: attachment,
                  onDelete: _deletingAttachmentId == attachment.id ? null : () => _deleteAttachment(attachment),
                ),
              ),
            AttachmentUploadStatusView(state: uploadState),
            OutlinedButton.icon(
              onPressed: uploadState.isBusy ? null : _addRecording,
              icon: const Icon(Icons.mic_outlined),
              label: const Text('Add Recording'),
            ),
            const SizedBox(height: 16),
            if (!displayInquiry.isSubmitted) ...[
              AppButton(
                label: 'Submit Inquiry',
                isLoading: submitState.status == InquirySubmitStatus.submitting,
                onPressed: _submit,
              ),
              if (submitState.status == InquirySubmitStatus.error && submitState.errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(submitState.errorMessage!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: assignState.status == InquiryAssignStatus.submitting ? null : _assign,
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Assign'),
            ),
            // Matching is bidirectional (CLAUDE.md Phase 19B) — available
            // for either BUYER or SELLER, at any status (NEW/IN_PROGRESS/
            // COMPLETED all work per the backend). A lightweight inquiry
            // with no type yet (type == null) has nothing to match
            // against, so the action is hidden rather than shown and left
            // to fail server-side.
            if (displayInquiry.type != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.push(
                  RoutePaths.inquiryMatches(widget.inquiryId),
                  extra: displayInquiry.type,
                ),
                icon: const Icon(Icons.search),
                label: Text(
                  displayInquiry.type == InquiryType.seller ? 'Find Matching Buyers' : 'Find Matching Properties',
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Follow-ups', style: theme.textTheme.titleMedium),
                TextButton.icon(
                  onPressed: () => context.push(RoutePaths.createInquiryFollowUp(widget.inquiryId)),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Follow-up'),
                ),
              ],
            ),
            _buildFollowUps(context, followUpsState, followUpUpdateState),
            const SizedBox(height: 24),
            Text('Assignment History', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (state.assignmentHistory.isEmpty)
              Text('No assignment history yet.', style: theme.textTheme.bodyMedium)
            else
              ...state.assignmentHistory.map(_AssignmentTile.new),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUps(
    BuildContext context,
    InquiryFollowUpsState followUpsState,
    FollowUpUpdateState followUpUpdateState,
  ) {
    final theme = Theme.of(context);
    switch (followUpsState.status) {
      case InquiryFollowUpsStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Center(child: CircularProgressIndicator()),
        );
      case InquiryFollowUpsStatus.error:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  followUpsState.errorMessage ?? 'Could not load follow-ups.',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(inquiryFollowUpsControllerProvider.notifier).load(widget.inquiryId),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      case InquiryFollowUpsStatus.empty:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text('No follow-ups scheduled for this inquiry.', style: theme.textTheme.bodyMedium),
        );
      case InquiryFollowUpsStatus.data:
        return Column(
          children: [
            for (final followUp in followUpsState.followUps)
              FollowUpListTile(
                followUp: followUp,
                isMarkingComplete: followUpUpdateState.status == FollowUpUpdateStatus.submitting &&
                    followUpUpdateState.targetFollowUpId == followUp.id,
                onTap: () => context.push(
                  RoutePaths.editInquiryFollowUp(widget.inquiryId, followUp.id),
                  extra: followUp,
                ),
                onMarkComplete: () => _markFollowUpComplete(followUp),
              ),
          ],
        );
    }
  }

}

String formatShortDate(DateTime dt) {
  final local = dt.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}

class _AssignmentTile extends StatelessWidget {
  const _AssignmentTile(this.assignment);

  final Assignment assignment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabeledValue(label: 'Assigned From', value: assignment.assignedFrom?.name ?? 'Not assigned'),
          LabeledValue(label: 'Assigned To', value: assignment.assignedTo.name),
          if (assignment.reason != null && assignment.reason!.isNotEmpty) Text(assignment.reason!),
          Text(
            formatShortDate(assignment.assignedAt),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
