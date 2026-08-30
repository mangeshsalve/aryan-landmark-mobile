import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../customers/data/models/customer.dart';
import '../../properties/data/models/property.dart';
import '../application/inquiry_create_controller.dart';
import '../application/inquiry_create_state.dart';
import '../data/models/create_inquiry_request.dart';
import '../data/models/inquiry.dart';
import 'widgets/customer_picker_sheet.dart';
import 'widgets/property_picker_sheet.dart';

/// The full inquiry-creation form — customer, property, type, priority,
/// external reference, remarks. Reached from `CreateInquiryScreen` for an
/// EMPLOYEE session (ADMIN instead gets the lightweight capture screen —
/// CLAUDE.md Phase 13B). Client-side still requires customer + property
/// here, unchanged from before Phase 13B: this form's own behavior wasn't
/// asked to change, only ADMIN's entry point was.
class EmployeeCreateInquiryScreen extends ConsumerStatefulWidget {
  const EmployeeCreateInquiryScreen({super.key});

  @override
  ConsumerState<EmployeeCreateInquiryScreen> createState() => _EmployeeCreateInquiryScreenState();
}

class _EmployeeCreateInquiryScreenState extends ConsumerState<EmployeeCreateInquiryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _externalReference = TextEditingController();
  final _remarks = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _locality = TextEditingController();
  Customer? _customer;
  Property? _property;
  InquiryType? _type;
  InquiryPriority? _priority;
  bool _selectionTouched = false;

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

  Future<void> _pickCustomer() async {
    final selected = await showCustomerPickerSheet(context);
    if (selected != null) setState(() => _customer = selected);
  }

  Future<void> _pickProperty() async {
    final selected = await showPropertyPickerSheet(context);
    if (selected != null) setState(() => _property = selected);
  }

  Future<void> _submit() async {
    final state = ref.read(inquiryCreateControllerProvider);
    if (state.status == InquiryCreateStatus.submitting) return;
    setState(() => _selectionTouched = true);
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || _customer == null || _property == null) return;

    final isBuyer = _type == InquiryType.buyer;
    final request = CreateInquiryRequest(
      customerId: _customer!.id,
      propertyId: _property!.id,
      type: _type,
      priority: _priority,
      externalReference: _externalReference.text.trim().isEmpty ? null : _externalReference.text.trim(),
      remarks: _remarks.text.trim().isEmpty ? null : _remarks.text.trim(),
      // Location is only meaningful to send for a BUYER — for a SELLER
      // (always has a property here, see the form's own doc comment) the
      // backend derives it from the linked property and would ignore
      // this anyway.
      city: isBuyer && _city.text.trim().isNotEmpty ? _city.text.trim() : null,
      state: isBuyer && _state.text.trim().isNotEmpty ? _state.text.trim() : null,
      pincode: isBuyer && _pincode.text.trim().isNotEmpty ? _pincode.text.trim() : null,
      locality: isBuyer && _locality.text.trim().isNotEmpty ? _locality.text.trim() : null,
    );

    final success = await ref.read(inquiryCreateControllerProvider.notifier).submit(request);
    if (!mounted || !success) return;

    final created = ref.read(inquiryCreateControllerProvider).createdInquiry;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inquiry created')));
    if (created != null) {
      context.pushReplacement(RoutePaths.inquiryDetail(created.id), extra: created);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inquiryCreateControllerProvider);
    final isSubmitting = state.status == InquiryCreateStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Inquiry')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SelectionTile(
                    label: 'Customer',
                    value: _customer?.name,
                    icon: Icons.person_outline,
                    onTap: isSubmitting ? null : _pickCustomer,
                    isError: _selectionTouched && _customer == null,
                  ),
                  const SizedBox(height: 16),
                  _SelectionTile(
                    label: 'Property',
                    value: _property?.propertyCode,
                    icon: Icons.home_work_outlined,
                    onTap: isSubmitting ? null : _pickProperty,
                    isError: _selectionTouched && _property == null,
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
                  // BUYER-only location preference — a SELLER's location
                  // is always derived from the linked property, so there's
                  // nothing useful to type here in that case.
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
                  AppTextField(
                    label: 'External Reference',
                    controller: _externalReference,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(label: 'Remarks', controller: _remarks, enabled: !isSubmitting, textInputAction: TextInputAction.done),
                  if (state.status == InquiryCreateStatus.error && state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(state.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  AppButton(label: 'Create Inquiry', isLoading: isSubmitting, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  const _SelectionTile({required this.label, required this.value, required this.icon, required this.onTap, required this.isError});

  final String label;
  final String? value;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: isError ? '$label is required' : null,
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(value ?? 'Tap to select'),
          ],
        ),
      ),
    );
  }
}
