import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/models/app_user.dart';
import '../application/property_detail_controller.dart';
import '../application/property_detail_state.dart';
import '../application/property_update_controller.dart';
import '../application/property_update_state.dart';
import '../data/models/property.dart';
import '../data/models/update_property_request.dart';
import 'widgets/property_form_controllers.dart';
import 'widgets/property_form_fields.dart';

/// Edits an existing property via `PATCH /properties/{propertyId}`.
/// `isPublic` is ADMIN-only per the contract — an EMPLOYEE session never
/// sends that field, so its toggle isn't shown to EMPLOYEE at all
/// (CLAUDE.md Phase 5 section 24: reflect documented backend restrictions,
/// but Flutter visibility remains UX only, not the security boundary).
class EditPropertyScreen extends ConsumerStatefulWidget {
  const EditPropertyScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  ConsumerState<EditPropertyScreen> createState() => _EditPropertyScreenState();
}

class _EditPropertyScreenState extends ConsumerState<EditPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = PropertyFormControllers();
  PropertyCategory? _category;
  String? _areaUnit;
  PropertyStatus? _status;
  bool _isPublic = false;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(propertyDetailControllerProvider).property;
    if (current?.id != widget.propertyId) {
      Future.microtask(() => ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId));
    } else {
      _prefill(current!);
    }
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  void _prefill(Property property) {
    _controllers.fillFrom(property);
    _category = property.category;
    _areaUnit = property.areaUnit;
    _status = property.status;
    _isPublic = property.isPublic;
    _prefilled = true;
  }

  Future<void> _submit() async {
    final updateState = ref.read(propertyUpdateControllerProvider);
    if (updateState.status == PropertyUpdateStatus.submitting) return;
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || _category == null) {
      setState(() {});
      return;
    }

    final isAdmin = ref.read(authControllerProvider).user?.role == AppUserRole.admin;
    final request = UpdatePropertyRequest(
      base: _controllers.toCreateRequest(_category!, areaUnit: _areaUnit),
      status: _status,
      isPublic: isAdmin ? _isPublic : null,
    );

    final success = await ref.read(propertyUpdateControllerProvider.notifier).submit(widget.propertyId, request);
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property updated')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(propertyDetailControllerProvider);
    final updateState = ref.watch(propertyUpdateControllerProvider);
    final isAdmin = ref.watch(authControllerProvider).user?.role == AppUserRole.admin;
    final isSubmitting = updateState.status == PropertyUpdateStatus.submitting;

    if (!_prefilled && detailState.property != null && detailState.property!.id == widget.propertyId) {
      _prefill(detailState.property!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Property')),
      body: SafeArea(child: _buildBody(context, detailState, isAdmin, isSubmitting)),
    );
  }

  Widget _buildBody(BuildContext context, PropertyDetailState detailState, bool isAdmin, bool isSubmitting) {
    if (!_prefilled) {
      if (detailState.status == PropertyDetailStatus.notFound) {
        return const ErrorView(message: 'This property no longer exists or could not be found.');
      }
      if (detailState.status == PropertyDetailStatus.error) {
        return ErrorView(
          message: detailState.errorMessage ?? 'Something went wrong.',
          onRetry: () => ref.read(propertyDetailControllerProvider.notifier).load(widget.propertyId),
        );
      }
      return const LoadingView();
    }

    final updateState = ref.watch(propertyUpdateControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PropertyFormFields(
                controllers: _controllers,
                category: _category,
                onCategoryChanged: (value) => setState(() => _category = value),
                areaUnit: _areaUnit,
                onAreaUnitChanged: (value) => setState(() => _areaUnit = value),
                enabled: !isSubmitting,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PropertyStatus>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                items: [for (final s in PropertyStatus.values) DropdownMenuItem(value: s, child: Text(s.label))],
                onChanged: isSubmitting ? null : (value) => setState(() => _status = value),
              ),
              if (isAdmin) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Publicly Listed'),
                  subtitle: const Text('Visible on the public property list when Available'),
                  value: _isPublic,
                  onChanged: isSubmitting ? null : (value) => setState(() => _isPublic = value),
                ),
              ],
              if (updateState.status == PropertyUpdateStatus.error && updateState.errorMessage != null) ...[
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
