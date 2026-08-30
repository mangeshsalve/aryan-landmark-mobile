import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../attachments/presentation/widgets/recordings_player_section.dart';
import '../../auth/application/auth_controller.dart';
import '../../properties/data/models/property.dart';
import '../application/inquiry_detail_controller.dart';
import '../application/inquiry_detail_state.dart';
import '../application/inquiry_permissions.dart';
import '../application/inquiry_update_controller.dart';
import '../application/inquiry_update_state.dart';
import '../data/models/inquiry.dart';
import '../data/models/update_inquiry_request.dart';
import 'widgets/customer_picker_sheet.dart';
import 'widgets/property_picker_sheet.dart';

/// Edits core inquiry fields via `PATCH /inquiries/{id}`.
/// `assignedToUserId` is deliberately not editable here — reassignment
/// goes through the dedicated `POST /inquiries/{id}/assign` flow on the
/// detail screen, which also records assignment history (CLAUDE.md
/// Phase 6 section 17).
class EditInquiryScreen extends ConsumerStatefulWidget {
  const EditInquiryScreen({super.key, required this.inquiryId});

  final String inquiryId;

  @override
  ConsumerState<EditInquiryScreen> createState() => _EditInquiryScreenState();
}

class _EditInquiryScreenState extends ConsumerState<EditInquiryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _externalReference = TextEditingController();
  final _remarks = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _locality = TextEditingController();
  String? _customerId;
  String? _customerDisplay;
  Property? _property;
  InquiryType? _type;
  InquiryPriority? _priority;
  InquiryStatus? _status;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(inquiryDetailControllerProvider).inquiry;
    if (current?.id != widget.inquiryId) {
      Future.microtask(() => ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId));
    } else {
      _prefill(current!);
    }
  }

  @override
  void dispose() {
    _externalReference.dispose();
    _remarks.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    _locality.dispose();
    super.dispose();
  }

  void _prefill(Inquiry inquiry) {
    _customerId = inquiry.customerId;
    _customerDisplay = inquiry.customer?.name ?? inquiry.customerId;
    _property = inquiry.property;
    _type = inquiry.type;
    _externalReference.text = inquiry.externalReference ?? '';
    _remarks.text = inquiry.remarks ?? '';
    _city.text = inquiry.city ?? '';
    _state.text = inquiry.state ?? '';
    _pincode.text = inquiry.pincode ?? '';
    _locality.text = inquiry.locality ?? '';
    _priority = inquiry.priority;
    _status = inquiry.status;
    _prefilled = true;
  }

  Future<void> _pickCustomer() async {
    final selected = await showCustomerPickerSheet(context);
    if (selected != null) {
      setState(() {
        _customerId = selected.id;
        _customerDisplay = selected.name;
      });
    }
  }

  Future<void> _pickProperty() async {
    final selected = await showPropertyPickerSheet(context);
    if (selected != null) setState(() => _property = selected);
  }

  Future<void> _submit() async {
    final updateState = ref.read(inquiryUpdateControllerProvider);
    if (updateState.status == InquiryUpdateStatus.submitting) return;
    if (!_formKey.currentState!.validate()) return;

    final isBuyer = _type == InquiryType.buyer;
    final request = UpdateInquiryRequest(
      customerId: _customerId,
      propertyId: _property?.id,
      type: _type,
      priority: _priority,
      status: _status,
      externalReference: _externalReference.text.trim().isEmpty ? null : _externalReference.text.trim(),
      remarks: _remarks.text.trim().isEmpty ? null : _remarks.text.trim(),
      // Only meaningful to send for a BUYER — for a SELLER with a linked
      // property the backend ignores these anyway (re-synced from the
      // property instead), so there's nothing to gain from sending them.
      city: isBuyer && _city.text.trim().isNotEmpty ? _city.text.trim() : null,
      state: isBuyer && _state.text.trim().isNotEmpty ? _state.text.trim() : null,
      pincode: isBuyer && _pincode.text.trim().isNotEmpty ? _pincode.text.trim() : null,
      locality: isBuyer && _locality.text.trim().isNotEmpty ? _locality.text.trim() : null,
    );

    final success = await ref.read(inquiryUpdateControllerProvider.notifier).submit(widget.inquiryId, request);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inquiry updated')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(inquiryDetailControllerProvider);
    final updateState = ref.watch(inquiryUpdateControllerProvider);
    final isSubmitting = updateState.status == InquiryUpdateStatus.submitting;

    if (!_prefilled && detailState.inquiry != null && detailState.inquiry!.id == widget.inquiryId) {
      _prefill(detailState.inquiry!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Inquiry')),
      body: SafeArea(child: _buildBody(context, detailState, isSubmitting)),
    );
  }

  Widget _buildBody(BuildContext context, InquiryDetailState detailState, bool isSubmitting) {
    if (!_prefilled) {
      if (detailState.status == InquiryDetailStatus.notFound) {
        return const ErrorView(message: 'This inquiry no longer exists or could not be found.');
      }
      if (detailState.status == InquiryDetailStatus.error) {
        return ErrorView(
          message: detailState.errorMessage ?? 'Something went wrong.',
          onRetry: () => ref.read(inquiryDetailControllerProvider.notifier).load(widget.inquiryId),
        );
      }
      return const LoadingView();
    }

    // Safety net alongside the Inquiry Detail screen hiding the Edit
    // button: entering this route another way (e.g. a stale back-stack
    // entry after reassignment) must not let an unauthorized EMPLOYEE
    // reach the form. The backend still enforces this on submit
    // regardless (CLAUDE.md Phase 18B Part 3/4).
    final currentUser = ref.watch(authControllerProvider).user;
    final inquiry = detailState.inquiry;
    if (inquiry != null && !canEditInquiry(inquiry, currentUser)) {
      return const ErrorView(
        message: 'You no longer have permission to edit this inquiry. It may have been reassigned to someone else.',
      );
    }

    final updateState = ref.watch(inquiryUpdateControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Complete the remaining inquiry details captured by whoever created this inquiry.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              RecordingsPlayerSection(recordings: detailState.inquiry?.recordings ?? const []),
              InkWell(
                onTap: isSubmitting ? null : _pickCustomer,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Customer', border: OutlineInputBorder()),
                  child: Text(_customerDisplay ?? 'Tap to select'),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: isSubmitting ? null : _pickProperty,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Property', border: OutlineInputBorder()),
                  child: Text(_property?.propertyCode ?? 'Tap to select'),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<InquiryType?>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Not set')),
                  for (final t in InquiryType.values) DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: isSubmitting ? null : (value) => setState(() => _type = value),
              ),
              // BUYER-only location preference — a SELLER's location is
              // always derived from the linked property (see
              // CreateInquiryRequest/UpdateInquiryRequest doc comments).
              if (_type == InquiryType.buyer) ...[
                const SizedBox(height: 16),
                AppTextField(label: 'City', controller: _city, enabled: !isSubmitting, textInputAction: TextInputAction.next),
                const SizedBox(height: 16),
                AppTextField(label: 'State', controller: _state, enabled: !isSubmitting, textInputAction: TextInputAction.next),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Pincode',
                  controller: _pincode,
                  enabled: !isSubmitting,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                AppTextField(label: 'Locality / Area', controller: _locality, enabled: !isSubmitting, textInputAction: TextInputAction.next),
              ],
              const SizedBox(height: 16),
              DropdownButtonFormField<InquiryPriority?>(
                initialValue: _priority,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Priority', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Not set')),
                  for (final p in InquiryPriority.values) DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: isSubmitting ? null : (value) => setState(() => _priority = value),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<InquiryStatus?>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Not set')),
                  for (final s in InquiryStatus.values) DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: isSubmitting ? null : (value) => setState(() => _status = value),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'External Reference',
                controller: _externalReference,
                enabled: !isSubmitting,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              AppTextField(label: 'Remarks', controller: _remarks, enabled: !isSubmitting, textInputAction: TextInputAction.done),
              if (updateState.status == InquiryUpdateStatus.error && updateState.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(updateState.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              AppButton(label: 'Save Changes', isLoading: isSubmitting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
