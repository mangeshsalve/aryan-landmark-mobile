import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../attachments/application/attachment_upload_controller.dart';
import '../../attachments/data/models/attachment.dart';
import '../../attachments/presentation/pick_document_type.dart';
import '../../attachments/presentation/widgets/attachment_list_tile.dart';
import '../../attachments/presentation/widgets/attachment_upload_status.dart';
import '../../auth/application/auth_controller.dart';
import '../application/property_delete_controller.dart';
import '../application/property_delete_state.dart';
import '../application/property_detail_controller.dart';
import '../application/property_detail_state.dart';
import '../data/models/property.dart';

/// Fetches the property via `GET /properties/{propertyId}` using the
/// route's [propertyId] — the authoritative source. [initialProperty],
/// when passed via `extra` from the list, is only an optimistic preview
/// shown while the real fetch is in flight (mirrors `CustomerDetailScreen`,
/// CLAUDE.md Phase 5 section 8).
class PropertyDetailScreen extends ConsumerStatefulWidget {
  const PropertyDetailScreen({super.key, required this.propertyId, this.initialProperty});

  final String propertyId;
  final Property? initialProperty;

  @override
  ConsumerState<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId);
      ref.read(attachmentUploadControllerProvider.notifier).reset();
    });
  }

  Future<void> _addPhoto() async {
    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.photo,
          propertyId: widget.propertyId,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    await ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo uploaded')));
  }

  Future<void> _addDocument() async {
    final documentType = await pickDocumentType(context);
    if (documentType == null || !mounted) return;

    final success = await ref.read(attachmentUploadControllerProvider.notifier).pickAndUpload(
          attachmentType: AttachmentType.document,
          propertyId: widget.propertyId,
          documentType: documentType,
        );
    if (!mounted || !success) return;
    ref.read(attachmentUploadControllerProvider.notifier).reset();
    await ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded')));
  }

  Future<void> _delete(Property property) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Property?'),
        content: Text(
          'Delete "${property.propertyCode}"? Any inquiries linked to this property will no longer show it. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final success = await ref.read(propertyDeleteControllerProvider.notifier).delete(property.id);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property deleted')));
      context.go(RoutePaths.properties);
    } else {
      final message = ref.read(propertyDeleteControllerProvider).errorMessage ?? 'Could not delete this property.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyDetailControllerProvider);
    final displayProperty = state.property ?? widget.initialProperty;
    final isAdmin = ref.watch(authControllerProvider).user?.isAdmin ?? false;
    final deleteState = ref.watch(propertyDeleteControllerProvider);
    final isDeleting = deleteState.status == PropertyDeleteStatus.deleting;

    return Scaffold(
      appBar: AppBar(
        title: Text(displayProperty?.propertyCode ?? 'Property'),
        actions: [
          if (displayProperty != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: () => context.push('${RoutePaths.propertyDetail(widget.propertyId)}/edit'),
            ),
          if (displayProperty != null && isAdmin)
            isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : IconButton(
                    icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                    tooltip: 'Delete',
                    onPressed: () => _delete(displayProperty),
                  ),
        ],
      ),
      body: SafeArea(child: _buildBody(context, state, displayProperty)),
    );
  }

  Widget _buildBody(BuildContext context, PropertyDetailState state, Property? displayProperty) {
    if (state.status == PropertyDetailStatus.notFound) {
      return const ErrorView(message: 'This property no longer exists or could not be found.');
    }

    if (state.status == PropertyDetailStatus.error && displayProperty == null) {
      return ErrorView(
        message: state.errorMessage ?? 'Something went wrong.',
        onRetry: () => ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId),
      );
    }

    if (displayProperty == null) {
      return const LoadingView();
    }

    final uploadState = ref.watch(attachmentUploadControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (displayProperty.photoUrls.isNotEmpty) ...[
              SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: displayProperty.photoUrls.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      displayProperty.photoUrls[index],
                      width: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 220,
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            AttachmentUploadStatusView(state: uploadState),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: uploadState.isBusy ? null : _addPhoto,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Add Photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: uploadState.isBusy ? null : _addDocument,
                    icon: const Icon(Icons.note_add_outlined),
                    label: const Text('Add Document'),
                  ),
                ),
              ],
            ),
            if (displayProperty.documents.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Documents', style: Theme.of(context).textTheme.titleMedium),
              ...displayProperty.documents.map((doc) => AttachmentListTile(attachment: doc)),
            ],
            const SizedBox(height: 16),
            LabeledValue(label: 'Property Code', value: displayProperty.propertyCode),
            LabeledValue(label: 'Property Type', value: displayProperty.propertyType),
            LabeledValue(label: 'Category', value: displayProperty.category?.label ?? 'Unknown'),
            LabeledValue(label: 'Status', value: displayProperty.status?.label ?? 'Unknown'),
            LabeledValue(
              label: 'Area',
              value: displayProperty.area != null
                  ? '${displayProperty.area} ${displayProperty.areaUnit ?? ''}'.trim()
                  : '—',
            ),
            LabeledValue(
              label: 'Price',
              // India-only application — price is always INR, so no unit
              // suffix is shown (client requirement). `priceUnit` may
              // still arrive on older records; it's parsed but no longer
              // displayed here.
              value: displayProperty.price != null ? '₹${displayProperty.price}' : '—',
            ),
            LabeledValue(label: 'Gat No. Details', value: displayProperty.gatNoDetails ?? '—'),
            LabeledValue(label: 'Address', value: displayProperty.address ?? '—'),
            LabeledValue(label: 'Locality', value: displayProperty.locality ?? '—'),
            LabeledValue(label: 'City', value: displayProperty.city ?? '—'),
            LabeledValue(label: 'State', value: displayProperty.state ?? '—'),
            LabeledValue(label: 'Pincode', value: displayProperty.pincode ?? '—'),
            LabeledValue(label: 'Description', value: displayProperty.description ?? '—'),
            LabeledValue(label: 'Publicly Listed', value: displayProperty.isPublic ? 'Yes' : 'No'),
          ],
        ),
      ),
    );
  }
}
