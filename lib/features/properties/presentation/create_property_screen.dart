import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_button.dart';
import '../application/property_create_controller.dart';
import '../application/property_create_state.dart';
import '../data/models/property.dart';
import 'widgets/property_form_controllers.dart';
import 'widgets/property_form_fields.dart';

/// `propertyType` and `category` are the only required fields per the
/// current `CreatePropertyRequest` schema.
class CreatePropertyScreen extends ConsumerStatefulWidget {
  const CreatePropertyScreen({super.key});

  @override
  ConsumerState<CreatePropertyScreen> createState() => _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends ConsumerState<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controllers = PropertyFormControllers();
  PropertyCategory? _category;
  String? _areaUnit;

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final state = ref.read(propertyCreateControllerProvider);
    if (state.status == PropertyCreateStatus.submitting) return;
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || _category == null) {
      setState(() {}); // surface the category validator if it wasn't shown yet
      return;
    }

    final request = _controllers.toCreateRequest(_category!, areaUnit: _areaUnit);
    final success = await ref.read(propertyCreateControllerProvider.notifier).submit(request);
    if (!mounted || !success) return;

    // Returns the backend-created Property to the caller (e.g. the
    // Inquiry picker's quick-create action) via the pop result — never
    // fabricated locally (CLAUDE.md Phase 13 Part 4/7).
    final created = ref.read(propertyCreateControllerProvider).createdProperty;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Property created')));
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propertyCreateControllerProvider);
    final isSubmitting = state.status == PropertyCreateStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Property')),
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
                  PropertyFormFields(
                    controllers: _controllers,
                    category: _category,
                    onCategoryChanged: (value) => setState(() => _category = value),
                    areaUnit: _areaUnit,
                    onAreaUnitChanged: (value) => setState(() => _areaUnit = value),
                    enabled: !isSubmitting,
                  ),
                  if (state.status == PropertyCreateStatus.error && state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(state.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  AppButton(label: 'Create Property', isLoading: isSubmitting, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
