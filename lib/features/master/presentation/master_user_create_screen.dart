import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/data/models/app_user.dart';
import '../application/master_user_create_controller.dart';
import '../application/master_user_create_state.dart';
import '../data/models/create_application_user_request.dart';

/// Creates an ADMIN or EMPLOYEE via `POST /master/users` (CLAUDE.md Phase
/// 15B Part 6). `role` never offers MASTER — [AppUserRole] itself has no
/// such value, so it cannot be selected even by accident.
class MasterUserCreateScreen extends ConsumerStatefulWidget {
  const MasterUserCreateScreen({super.key});

  @override
  ConsumerState<MasterUserCreateScreen> createState() => _MasterUserCreateScreenState();
}

class _MasterUserCreateScreenState extends ConsumerState<MasterUserCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _userId = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  final _email = TextEditingController();
  final _alternateMobile = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  AppUserRole? _role;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _name.dispose();
    _userId.dispose();
    _mobile.dispose();
    _password.dispose();
    _email.dispose();
    _alternateMobile.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailPattern.hasMatch(value.trim()) ? null : 'Enter a valid email address';
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  Future<void> _submit() async {
    final state = ref.read(masterUserCreateControllerProvider);
    if (state.status == MasterUserCreateStatus.submitting) return;
    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || _role == null) {
      setState(() {});
      return;
    }

    final request = CreateApplicationUserRequest(
      name: _name.text.trim(),
      mobile: _mobile.text.trim(),
      password: _password.text,
      role: _role!,
      userId: _userId.text.trim().isEmpty ? null : _userId.text.trim(),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      alternateMobile: _alternateMobile.text.trim().isEmpty ? null : _alternateMobile.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      city: _city.text.trim().isEmpty ? null : _city.text.trim(),
      state: _state.text.trim().isEmpty ? null : _state.text.trim(),
      pincode: _pincode.text.trim().isEmpty ? null : _pincode.text.trim(),
    );

    final success = await ref.read(masterUserCreateControllerProvider.notifier).submit(request);
    if (!mounted || !success) return;

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User created')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(masterUserCreateControllerProvider);
    final isSubmitting = state.status == MasterUserCreateStatus.submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Add User')),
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
                    validator: (value) => Validators.required(value, fieldName: 'Mobile'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Password',
                    controller: _password,
                    enabled: !isSubmitting,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    validator: _validatePassword,
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                      onPressed: isSubmitting ? null : () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<AppUserRole>(
                    initialValue: _role,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Role', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: AppUserRole.admin, child: Text('Admin')),
                      DropdownMenuItem(value: AppUserRole.employee, child: Text('Employee')),
                    ],
                    onChanged: isSubmitting ? null : (value) => setState(() => _role = value),
                    validator: (value) => value == null ? 'Role is required' : null,
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'User ID (login username, optional)',
                    controller: _userId,
                    enabled: !isSubmitting,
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
                    label: 'Alternate Mobile',
                    controller: _alternateMobile,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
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
                  if (state.status == MasterUserCreateStatus.error && state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(state.errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  AppButton(label: 'Create User', isLoading: isSubmitting, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
