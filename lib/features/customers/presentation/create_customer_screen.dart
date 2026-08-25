import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../application/customer_create_controller.dart';
import '../application/customer_create_state.dart';
import '../data/models/create_customer_request.dart';

/// `name` is the only required field per the current
/// `CreateCustomerRequest` schema — everything else is optional.
class CreateCustomerScreen extends ConsumerStatefulWidget {
  const CreateCustomerScreen({super.key});

  @override
  ConsumerState<CreateCustomerScreen> createState() => _CreateCustomerScreenState();
}

class _CreateCustomerScreenState extends ConsumerState<CreateCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _alternateMobile = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _mobile.dispose();
    _alternateMobile.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final state = ref.read(customerCreateControllerProvider);
    if (state.status == CustomerCreateStatus.submitting) return;
    if (!_formKey.currentState!.validate()) return;

    final request = CreateCustomerRequest(
      name: _name.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      mobile: _mobile.text.trim().isEmpty ? null : _mobile.text.trim(),
      alternateMobile: _alternateMobile.text.trim().isEmpty ? null : _alternateMobile.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      city: _city.text.trim().isEmpty ? null : _city.text.trim(),
      state: _state.text.trim().isEmpty ? null : _state.text.trim(),
      pincode: _pincode.text.trim().isEmpty ? null : _pincode.text.trim(),
    );

    final success = await ref.read(customerCreateControllerProvider.notifier).submit(request);
    if (!mounted || !success) return;

    // Returns the backend-created Customer to the caller (e.g. the
    // Inquiry picker's quick-create action) via the pop result — never
    // fabricated locally (CLAUDE.md Phase 13 Part 4/7).
    final created = ref.read(customerCreateControllerProvider).createdCustomer;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer created')));
    Navigator.of(context).pop(created);
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(value.trim()) ? null : 'Enter a valid email address';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customerCreateControllerProvider);
    final isSubmitting = state.status == CustomerCreateStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Customer')),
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
                  AppTextField(
                    label: 'Name',
                    controller: _name,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                    validator: (value) => Validators.required(value, fieldName: 'Name'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Mobile',
                    controller: _mobile,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Alternate Mobile',
                    controller: _alternateMobile,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _validateEmail,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Address',
                    controller: _address,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'City',
                    controller: _city,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'State',
                    controller: _state,
                    enabled: !isSubmitting,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Pincode',
                    controller: _pincode,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  if (state.status == CustomerCreateStatus.error && state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AppButton(label: 'Create Customer', isLoading: isSubmitting, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
